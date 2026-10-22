"""Check rendered PDF links and layout using Poppler XML, not TeX strings.

Build the public fixtures as described in tests/README.md before running.
"""

import os
from pathlib import Path
import unittest
import xml.etree.ElementTree as ET


def linked_characters(element, href=None):
    """Keep link ownership for element text and each child's tail."""
    href = element.get("href", href)
    yield from ((character, href) for character in element.text or "")
    for child in element:
        yield from linked_characters(child, href)
        yield from ((character, href) for character in child.tail or "")


class PdfOutputTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        directory = os.environ.get("PKU_TEMPLATE_CHECK_DIR")
        if not directory:
            raise unittest.SkipTest("Build PDF fixtures; see tests/README.md")
        cls.output = Path(directory)


class CitationLinksTests(PdfOutputTests):
    @classmethod
    def setUpClass(cls):
        super().setUpClass()
        cls.document = ET.parse(cls.output / "citations/citations.xml").getroot()
        cls.page = cls.document.findall("page")[0]
        cls.rows = {}
        current = None
        labels = {"SINGLE", "REPEATED", "PAGED", "APPENDIX", "UNSORTED", "COMPRESSED", "DOUBLE", "ORDINARY"}
        for node in cls.page.findall("text"):
            characters = [(text, href) for text, href in linked_characters(node) if not text.isspace()]
            content = "".join(text for text, _ in characters)
            label = next((label for label in labels if content.startswith(label)), None)
            if label:
                current = label
                cls.rows[current] = []
                characters = characters[len(label):]
            if current:
                cls.rows[current].extend(characters)

    def assert_link(self, character, page):
        self.assertIsNotNone(character[1], f"Unlinked citation character: {character[0]}")
        self.assertEqual(character[1].rsplit("#", 1)[-1], str(page))

    def test_entire_single_and_double_digit_markers_are_linked(self):
        for label, marker, page in [("SINGLE", "[1]", 2), ("REPEATED", "[1]", 2), ("DOUBLE", "[12]", 5)]:
            with self.subTest(label=label):
                characters = self.rows[label]
                self.assertEqual("".join(text for text, _ in characters), marker)
                for character in characters:
                    self.assert_link(character, page)

    def test_group_brackets_follow_sorted_endpoints(self):
        for label, marker in [("UNSORTED", "[1,3]"), ("COMPRESSED", "[1–3]")]:
            with self.subTest(label=label):
                characters = self.rows[label]
                self.assertEqual("".join(text for text, _ in characters), marker)
                for character in characters[:2]:
                    self.assert_link(character, 2)
                for character in characters[-2:]:
                    self.assert_link(character, 4)

    def test_optional_page_note_is_preserved(self):
        characters = self.rows["PAGED"]
        self.assertEqual("".join(text for text, _ in characters), "[2]12")
        for character in characters[:3]:
            self.assert_link(character, 3)

    def test_ordinary_citation_keeps_its_target(self):
        characters = self.rows["ORDINARY"]
        self.assertEqual("".join(text for text, _ in characters), "[2]")
        self.assert_link(characters[1], 3)

    def test_appendix_citation_keeps_its_section_prefix(self):
        characters = self.rows["APPENDIX"]
        self.assertEqual("".join(text for text, _ in characters), "[11]")
        for character in characters:
            self.assert_link(character, 2)

    def test_marker_remains_superscript(self):
        nodes = self.page.findall("text")
        label_index = next(index for index, node in enumerate(nodes) if "".join(node.itertext()) == "SINGLE")
        label, marker = nodes[label_index:label_index + 2]
        fonts = {font.attrib["id"]: int(font.attrib["size"]) for font in self.document.findall(".//fontspec")}
        self.assertLess(fonts[marker.attrib["font"]], fonts[label.attrib["font"]])
        self.assertLess(int(marker.attrib["top"]), int(label.attrib["top"]))


class MetadataLayoutTests(PdfOutputTests):
    @classmethod
    def setUpClass(cls):
        super().setUpClass()
        cls.document = ET.parse(cls.output / "metadata/metadata.xml").getroot()
        cls.pages = cls.document.findall("page")

    def test_empty_and_partial_metadata_omit_unused_punctuation(self):
        self.assertEqual(len(self.pages), 3)
        for page, expected in zip(self.pages, [None, "（示例院系）", "（示例学号）"], strict=True):
            with self.subTest(page=page.get("number")):
                text = "".join("".join(node.itertext()) for node in page.findall("text"))
                text = "".join(text.split())
                self.assertNotIn("（，）", text)
                self.assertNotIn("姓名", text)
                if expected is None:
                    self.assertNotIn("（", text)
                else:
                    self.assertIn(expected, text)

    def test_first_paragraph_is_indented_after_both_heading_kinds(self):
        nodes = self.pages[0].findall("text")
        fonts = {font.attrib["id"]: int(font.attrib["size"]) for font in self.document.findall(".//fontspec")}
        for first, following in [("段首文本", "续行文本"), ("不编号段首", "不编号续行")]:
            with self.subTest(heading=first):
                first_node = next(node for node in nodes if "".join(node.itertext()).startswith(first))
                following_node = next(node for node in nodes if "".join(node.itertext()).startswith(following))
                indent = int(first_node.attrib["left"]) - int(following_node.attrib["left"])
                self.assertAlmostEqual(indent, 2 * fonts[first_node.attrib["font"]], delta=2)

    def test_circled_footnotes_restart_each_page(self):
        for page in self.pages:
            with self.subTest(page=page.get("number")):
                text = "".join("".join(node.itertext()) for node in page.findall("text"))
                self.assertIn("①", text)
                self.assertNotIn("②", text)


if __name__ == "__main__":
    unittest.main()