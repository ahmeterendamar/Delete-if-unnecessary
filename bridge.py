from PySide6.QtCore import QObject, Property, Signal, Slot
from PySide6.QtGui import QGuiApplication
from PySide6.QtQuick import QQuickTextDocument

from cleaner import clean_code
from highlighter import CodeHighlighter
from settings import load_settings, save_settings, set_startup_enabled


class Bridge(QObject):
    settingsChanged = Signal()

    def __init__(self):
        super().__init__()
        self._settings = load_settings()
        self._highlighters = []

    @Property(bool, notify=settingsChanged)
    def removeSingleLine(self):
        return self._settings["remove_single_line"]

    @removeSingleLine.setter
    def removeSingleLine(self, value):
        if self._settings["remove_single_line"] != value:
            self._settings["remove_single_line"] = value
            save_settings(self._settings)
            self.settingsChanged.emit()

    @Property(bool, notify=settingsChanged)
    def removeMultiLine(self):
        return self._settings["remove_multi_line"]

    @removeMultiLine.setter
    def removeMultiLine(self, value):
        if self._settings["remove_multi_line"] != value:
            self._settings["remove_multi_line"] = value
            save_settings(self._settings)
            self.settingsChanged.emit()

    @Property(bool, notify=settingsChanged)
    def keepTodo(self):
        return self._settings["keep_todo"]

    @keepTodo.setter
    def keepTodo(self, value):
        if self._settings["keep_todo"] != value:
            self._settings["keep_todo"] = value
            save_settings(self._settings)
            self.settingsChanged.emit()

    @Property(bool, notify=settingsChanged)
    def keepDocs(self):
        return self._settings["keep_docs"]

    @keepDocs.setter
    def keepDocs(self, value):
        if self._settings["keep_docs"] != value:
            self._settings["keep_docs"] = value
            save_settings(self._settings)
            self.settingsChanged.emit()

    @Property(bool, notify=settingsChanged)
    def collapseBlankLines(self):
        return self._settings["collapse_blank_lines"]

    @collapseBlankLines.setter
    def collapseBlankLines(self, value):
        if self._settings["collapse_blank_lines"] != value:
            self._settings["collapse_blank_lines"] = value
            save_settings(self._settings)
            self.settingsChanged.emit()

    @Property(bool, notify=settingsChanged)
    def startWithWindows(self):
        return self._settings["start_with_windows"]

    @startWithWindows.setter
    def startWithWindows(self, value):
        if self._settings["start_with_windows"] != value:
            self._settings["start_with_windows"] = value
            save_settings(self._settings)
            set_startup_enabled(value)
            self.settingsChanged.emit()

    @Property(str, notify=settingsChanged)
    def language(self):
        return self._settings.get("language", "en")

    @language.setter
    def language(self, value):
        if value in ("en", "tr") and self._settings.get("language") != value:
            self._settings["language"] = value
            save_settings(self._settings)
            self.settingsChanged.emit()

    @Slot(str, result=str)
    def processCode(self, source_code):
        return clean_code(
            source_code,
            remove_single_line=self._settings["remove_single_line"],
            remove_multi_line=self._settings["remove_multi_line"],
            keep_todo=self._settings["keep_todo"],
            keep_docs=self._settings["keep_docs"],
            collapse_blank_lines=self._settings["collapse_blank_lines"],
        )

    @Slot(str)
    def copyToClipboard(self, text):
        clipboard = QGuiApplication.clipboard()
        if clipboard is not None:
            clipboard.setText(text)

    @Slot(QQuickTextDocument)
    def attachHighlighter(self, qml_text_document):
        if qml_text_document is not None:
            doc = qml_text_document.textDocument()
            highlighter = CodeHighlighter(doc)
            self._highlighters.append(highlighter)
            highlighter.rehighlight()