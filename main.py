import os
import sys

from PySide6.QtGui import QIcon, QAction
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtWidgets import QApplication, QMenu, QSystemTrayIcon

from bridge import Bridge


def main():
    app = QApplication(sys.argv)
    app.setApplicationName("Delete if unnecessary")
    app.setQuitOnLastWindowClosed(False)

    # Set application-wide window and taskbar icon
    assets_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), "assets")
    png_icon_path = os.path.join(assets_dir, "logo.png")
    ico_icon_path = os.path.join(assets_dir, "logo.ico")

    # Use .ico on Windows, fallback to .png if needed
    app_icon_path = ico_icon_path if os.path.exists(ico_icon_path) else png_icon_path
    if os.path.exists(app_icon_path):
        app.setWindowIcon(QIcon(app_icon_path))

    engine = QQmlApplicationEngine()
    bridge = Bridge()
    engine.rootContext().setContextProperty("bridge", bridge)

    qml_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "ui", "Main.qml")
    engine.load(qml_path)

    if not engine.rootObjects():
        sys.exit(-1)

    window = engine.rootObjects()[0]

    # Setup system tray icon with our custom logo
    tray = QSystemTrayIcon(app)
    if os.path.exists(png_icon_path):
        tray.setIcon(QIcon(png_icon_path))
    else:
        tray.setIcon(app.style().standardIcon(app.style().StandardPixmap.SP_FileDialogDetailedView))

    tray.setToolTip("Delete if unnecessary")

    menu = QMenu()
    show_action = QAction("Open")
    show_action.triggered.connect(lambda: (window.show(), window.raise_(), window.requestActivate()))
    quit_action = QAction("Quit")
    quit_action.triggered.connect(app.quit)

    menu.addAction(show_action)
    menu.addSeparator()
    menu.addAction(quit_action)
    tray.setContextMenu(menu)
    tray.activated.connect(
        lambda reason: (window.show(), window.raise_(), window.requestActivate())
        if reason == QSystemTrayIcon.ActivationReason.DoubleClick
        else None
    )
    tray.show()

    sys.exit(app.exec())


if __name__ == "__main__":
    main()