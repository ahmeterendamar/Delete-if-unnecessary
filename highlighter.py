import re

from PySide6.QtCore import QRegularExpression
from PySide6.QtGui import QColor, QFont, QSyntaxHighlighter, QTextCharFormat


def _make_format(hex_color, bold=False, italic=False):
    fmt = QTextCharFormat()
    fmt.setForeground(QColor(hex_color))
    if bold:
        fmt.setFontWeight(QFont.Weight.Bold)
    if italic:
        fmt.setFontItalic(True)
    return fmt


class CodeHighlighter(QSyntaxHighlighter):
    def __init__(self, document):
        super().__init__(document)
        self.rules = []

        # Keywords across Python, C#, C++, C, and Rust
        keyword_format = _make_format("#C586C0")
        keywords = [
            "def", "class", "import", "from", "return", "if", "elif", "else",
            "for", "while", "in", "and", "or", "not", "None", "True", "False",
            "public", "private", "protected", "static", "void", "using", "namespace",
            "new", "int", "float", "double", "char", "bool", "string", "const",
            "std", "include", "struct", "fn", "let", "mut", "vec", "println",
        ]
        for word in keywords:
            pattern = QRegularExpression(rf"\b{word}\b")
            self.rules.append((pattern, keyword_format))

        # Numbers
        number_format = _make_format("#B5CEA8")
        self.rules.append((QRegularExpression(r"\b\d+(\.\d+)?\b"), number_format))

        # Strings (double and single quoted)
        string_format = _make_format("#CE9178")
        self.rules.append((QRegularExpression(r'"([^"\\]|\\.)*"'), string_format))
        self.rules.append((QRegularExpression(r"'([^'\\]|\\.)*'"), string_format))

        # Single-line comments (// and #)
        comment_format = _make_format("#6A9955", italic=True)
        self.rules.append((QRegularExpression(r"//[^\n]*"), comment_format))
        self.rules.append((QRegularExpression(r"#[^\n]*"), comment_format))

        # Documentation comments (/// and //!)
        doc_format = _make_format("#4EC9B0", italic=True)
        self.rules.append((QRegularExpression(r"///[^\n]*"), doc_format))
        self.rules.append((QRegularExpression(r"//!.*"), doc_format))

        # Highlight TODO / FIXME / NOTE / HACK inside comments
        todo_format = _make_format("#FF9E44", bold=True, italic=True)
        self.rules.append((QRegularExpression(r"\b(TODO|FIXME|NOTE|HACK)\b[^\n]*"), todo_format))

        # Multi-line block comment delimiters
        self.block_comment_format = _make_format("#6A9955", italic=True)
        self.block_doc_format = _make_format("#4EC9B0", italic=True)
        self.comment_start = QRegularExpression(r"/\*")
        self.comment_end = QRegularExpression(r"\*/")

    def highlightBlock(self, text):
        # Apply single-line rules
        for pattern, fmt in self.rules:
            iterator = pattern.globalMatch(text)
            while iterator.hasNext():
                match = iterator.next()
                self.setFormat(match.capturedStart(), match.capturedLength(), fmt)

        # Handle multi-line /* ... */ comments
        self.setCurrentBlockState(0)
        start_index = 0
        if self.previousBlockState() != 1:
            match = self.comment_start.match(text)
            start_index = match.capturedStart() if match.hasMatch() else -1

        while start_index >= 0:
            end_match = self.comment_end.match(text, start_index)
            end_index = end_match.capturedStart() if end_match.hasMatch() else -1

            if end_index == -1:
                self.setCurrentBlockState(1)
                comment_len = len(text) - start_index
            else:
                comment_len = end_index - start_index + end_match.capturedLength()

            snippet = text[start_index:start_index + 3]
            fmt = self.block_doc_format if snippet in ("/**", "/*!") else self.block_comment_format
            self.setFormat(start_index, comment_len, fmt)

            next_match = self.comment_start.match(text, start_index + comment_len)
            start_index = next_match.capturedStart() if next_match.hasMatch() else -1
