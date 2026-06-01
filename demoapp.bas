OPTION DEFAULT INTEGER

CONST BG = RGB(0, 60, 90)
CONST FG = RGB(255, 255, 255)
CONST KEY_ESC = 27

angle = 0

DO
  CLS BG
  TEXT 160, 40, "Demo App", "CM", 1, 3, FG, BG
  TEXT 160, 80, "This is a placeholder app.", "CM", 1, 1, FG, BG
  TEXT 160, 100, "Press Esc to return to PicoNaut.", "CM", 1, 1, FG, BG

  CIRCLE 160, 160, 30, 1, RGB(255,220,0), RGB(255,220,0)
  LINE 160, 160, 160 + 24 * COS(RAD(angle)), 160 + 24 * SIN(RAD(angle)), 1, RGB(255,80,80)

  k$ = INKEY$
  IF k$ <> "" THEN
    IF ASC(k$) = KEY_ESC THEN CHAIN "launcher.bas"
  END IF

  angle = angle + 15
  IF angle >= 360 THEN angle = angle - 360

  PAUSE 50
LOOP
