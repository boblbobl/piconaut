# PicoNaut

PicoNaut is a small PicoCalc launcher project for Raspberry Pi Pico 2 running PicoMite / MMBasic.

## Included

- `launcher.bas` - icon-grid style launcher
- `demoapp.bas` - simple demo app that returns to launcher on Esc

## Current behavior

- Draws a grid of app tiles
- Moves selection with arrow keys (key codes may need adjustment on your hardware)
- Launches selected app with Enter
- Demo app returns to launcher with Esc

## Notes

PicoMite keyboard scan codes can vary by setup. If arrow keys do not work as-is, update the key handling values in `launcher.bas` after testing on the device.

The current launcher uses `CHAIN` to start apps, and apps return using `CHAIN "launcher.bas"`.
