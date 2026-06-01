# PicoNaut

PicoNaut is a small PicoCalc launcher project for Raspberry Pi Pico 2 running PicoMite / MMBasic.

## Included

- `launcher.bas` - icon-grid style launcher
- `demoapp.bas` - simple demo app that returns to launcher on Esc
- `apps.csv` - app list configuration

## Current behavior

- Draws a grid of app tiles
- Loads app entries from `apps.csv`
- Moves selection with arrow keys (key codes may need adjustment on your hardware)
- Launches selected app with Enter
- Demo app returns to launcher with Esc

## apps.csv format

One app per line:

`Name,filename.bas,R,G,B,Icon`

Example:

`Demo,demoapp.bas,0,120,255,D`

Fields:

- `Name` - label shown under the tile
- `filename.bas` - file launched with `CHAIN`
- `R,G,B` - icon color components from 0 to 255
- `Icon` - single-character icon shown inside the tile

Lines starting with `#` are ignored.

## Notes

PicoMite keyboard scan codes can vary by setup. If arrow keys do not work as-is, update the key handling values in `launcher.bas` after testing on the device.

The launcher uses `CHAIN` to start apps, and apps should return using `CHAIN "launcher.bas"` when Esc is pressed.
