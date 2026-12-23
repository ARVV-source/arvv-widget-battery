# Terreverte Battery Widget

Charge, time left, watts and battery health for the KDE Plasma 6 desktop. It uses the system colors.

The watts come from the `lmsensors/BAT0-acpi-0/power1` sensor. If your battery has another name, find it with `kstatsviewer --list` and change it in `package/contents/ui/main.qml`.

## Usage

    ./install.sh      # install, or update if you changed something
    ./uninstall.sh    # remove it

To move it or resize it: right-click the desktop → Enter Edit Mode.

The interface is in English, with a Spanish translation. To add a language, copy `po/es.po` to `po/<code>.po` and translate it.

License: GPL-3.0-or-later
