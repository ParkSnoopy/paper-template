"""Check rendered PDF links and layout using Poppler XML, not TeX strings.

Build the public fixtures as described in tests/README.md before running.
"""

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
    output = Path(__file__).resolve().parent / "output"


class CitationLinksTests(PdfOutputTests):
    @classmethod
    def setUpClass(cls):
        cls.document = ET.parse(cls.output / "dlmuthesis/citations.xml").getroot()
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
        cls.document = ET.parse(cls.output / "zhuangzizhexue/metadata.xml").getroot()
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


class UndergradLayoutTests(PdfOutputTests):
    @classmethod
    def setUpClass(cls):
        cls.document = ET.parse(cls.output / "undergrad/undergrad.xml").getroot()
        cls.pages = cls.document.findall("page")
        cls.page_texts = [
            "".join("".join(node.itertext()) for node in page.findall("text"))
            for page in cls.pages
        ]

    def test_cover_uses_neutral_university_placeholder(self):
        full_text = "".join(self.page_texts)
        self.assertIn("示例大学", self.page_texts[0])
        self.assertIn("本科生毕业论文", self.page_texts[0])
        self.assertNotIn("XX大学", full_text)

    def test_frontmatter_uses_roman_page_numbers(self):
        front_pages = self.page_texts[2:5]
        self.assertEqual(len(front_pages), 3)
        for expected_heading, numeral, text in zip(["摘要", "ABSTRACT", "目录"], ["I", "II", "III"], front_pages, strict=True):
            with self.subTest(numeral=numeral):
                self.assertIn(expected_heading, text.replace(" ", ""))
                self.assertIn(numeral, text)
                self.assertNotIn(f"第{numeral}页", text)

    def test_body_pages_retain_header_and_arabic_footer(self):
        body_pages = [
            page
            for page, text in zip(self.pages, self.page_texts, strict=True)
            if "第1页" in text or "第2页" in text
        ]
        self.assertEqual(len(body_pages), 2)
        for expected_num, page in zip([1, 2], body_pages, strict=True):
            text = "".join("".join(node.itertext()) for node in page.findall("text"))
            self.assertIn("格式检查示例论文", text)
            self.assertIn(f"第{expected_num}页", text)
            self.assertIn("①", text)
            self.assertNotIn("②", text)

    def test_first_paragraph_is_indented_after_headings(self):
        body_pages = [
            page
            for page, text in zip(self.pages, self.page_texts, strict=True)
            if "章首段落" in text or "节首段落" in text
        ]
        fonts = {font.attrib["id"]: int(font.attrib["size"]) for font in self.document.findall(".//fontspec")}
        checks = [
            (body_pages[0], "章首段落", "章续行文本"),
            (body_pages[1], "节首段落", "节续行文本"),
            (body_pages[1], "小节段落", "小节续行文本"),
        ]
        for page, first, following in checks:
            with self.subTest(heading=first):
                nodes = page.findall("text")
                first_node = next(node for node in nodes if "".join(node.itertext()).startswith(first))
                following_node = next(node for node in nodes if "".join(node.itertext()).startswith(following))
                indent = int(first_node.attrib["left"]) - int(following_node.attrib["left"])
                self.assertAlmostEqual(indent, 2 * fonts[first_node.attrib["font"]], delta=3)

    def test_captions_appendix_and_declarations_render(self):
        full_text = "".join(self.page_texts)
        for token in ["图1.1", "表1.1", "附录A", "附录A.1：示例附录", "示例大学学位论文原创性声明和使用授权说明", "学位论文使用生成式人工智能工具声明"]:
            with self.subTest(token=token):
                self.assertIn(token, full_text.replace(" ", ""))

    def test_review_form_left_column_and_appendix_section_align(self):
        review_nodes = self.pages[1].findall("text")
        labels = ["学生姓名", "院系", "指导教师", "毕业论文题目", "导师是否同意参加"]
        lefts = [
            int(next(node for node in review_nodes if "".join(node.itertext()).startswith(label)).attrib["left"])
            for label in labels
        ]
        for label, left in zip(labels, lefts, strict=True):
            with self.subTest(label=label):
                self.assertAlmostEqual(left, lefts[0], delta=2)

        body_nodes = next(
            page.findall("text")
            for page, text in zip(self.pages, self.page_texts, strict=True)
            if "节续行文本" in text
        )
        margin_left = int(next(node for node in body_nodes if "".join(node.itertext()).startswith("节续行文本")).attrib["left"])
        appendix_nodes = next(
            page.findall("text")
            for page, text in zip(self.pages, self.page_texts, strict=True)
            if "附录正文示例" in text
        )
        a1_top = int(next(node for node in appendix_nodes if "A.1" in "".join(node.itertext())).attrib["top"])
        appendix_sec_left = min(
            int(node.attrib["left"])
            for node in appendix_nodes
            if abs(int(node.attrib["top"]) - a1_top) <= 5
        )
        self.assertAlmostEqual(appendix_sec_left, margin_left, delta=2)


if __name__ == "__main__":
    unittest.main()