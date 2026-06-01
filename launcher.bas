OPTION DEFAULT INTEGER

' PicoNaut launcher for PicoCalc / PicoMite
' App list is loaded from apps.csv

CONST SCREEN_W = 320
CONST SCREEN_H = 240
CONST ICON_W = 64
CONST ICON_H = 48
CONST LABEL_H = 14
CONST COLS = 4
CONST GAP_X = 12
CONST GAP_Y = 18
CONST START_X = 12
CONST START_Y = 28
CONST TITLE_BG = RGB(20,20,30)
CONST MAIN_BG = RGB(20,20,30)
CONST PANEL_BG = RGB(35,35,50)
CONST TEXT_FG = RGB(255,255,255)
CONST SELECT_FG = RGB(255,220,0)
CONST SELECT_BG = RGB(70,70,20)
CONST MAX_APPS = 24
CONST CONFIG_FILE$ = "apps.csv"

CONST KEY_ENTER = 13
CONST KEY_ESC = 27

' These values may need adjustment for the actual PicoCalc keyboard mapping.
CONST KEY_LEFT = 130
CONST KEY_RIGHT = 131
CONST KEY_UP = 128
CONST KEY_DOWN = 129

DIM appName$(MAX_APPS)
DIM appFile$(MAX_APPS)
DIM appColor(MAX_APPS)
DIM appIcon$(MAX_APPS)

appCount = 0
selected = 1

LoadApps

IF appCount = 0 THEN
  LoadDefaultApps
END IF

DO
  IF selected > appCount THEN selected = appCount
  IF selected < 1 THEN selected = 1

  DrawLauncher selected
  HandleInput
  PAUSE 25
LOOP

SUB LoadApps
  LOCAL line$
  LOCAL name$
  LOCAL file$
  LOCAL icon$
  LOCAL r
  LOCAL g
  LOCAL b

  appCount = 0

  ON ERROR SKIP 1
  OPEN CONFIG_FILE$ FOR INPUT AS #1
  IF MM.ERRNO <> 0 THEN
    EXIT SUB
  END IF
  ON ERROR ABORT

  DO WHILE NOT EOF(#1)
    LINE INPUT #1, line$
    line$ = TRIM$(line$)

    IF line$ <> "" THEN
      IF LEFT$(line$, 1) <> "#" THEN
        IF ParseAppLine(line$, name$, file$, r, g, b, icon$) THEN
          IF appCount < MAX_APPS THEN
            appCount = appCount + 1
            appName$(appCount) = name$
            appFile$(appCount) = file$
            appColor(appCount) = RGB(r, g, b)
            appIcon$(appCount) = icon$
          END IF
        END IF
      END IF
    END IF
  LOOP

  CLOSE #1
END SUB

FUNCTION ParseAppLine(line$, name$, file$, r, g, b, icon$)
  LOCAL c1
  LOCAL c2
  LOCAL c3
  LOCAL c4
  LOCAL c5
  LOCAL c6
  LOCAL s1$
  LOCAL s2$
  LOCAL s3$
  LOCAL s4$
  LOCAL s5$
  LOCAL s6$
  LOCAL s7$

  ParseAppLine = 0

  c1 = INSTR(line$, ",")
  IF c1 = 0 THEN EXIT FUNCTION
  c2 = INSTR(c1 + 1, line$, ",")
  IF c2 = 0 THEN EXIT FUNCTION
  c3 = INSTR(c2 + 1, line$, ",")
  IF c3 = 0 THEN EXIT FUNCTION
  c4 = INSTR(c3 + 1, line$, ",")
  IF c4 = 0 THEN EXIT FUNCTION
  c5 = INSTR(c4 + 1, line$, ",")
  IF c5 = 0 THEN EXIT FUNCTION
  c6 = INSTR(c5 + 1, line$, ",")
  IF c6 = 0 THEN EXIT FUNCTION

  s1$ = TRIM$(LEFT$(line$, c1 - 1))
  s2$ = TRIM$(MID$(line$, c1 + 1, c2 - c1 - 1))
  s3$ = TRIM$(MID$(line$, c2 + 1, c3 - c2 - 1))
  s4$ = TRIM$(MID$(line$, c3 + 1, c4 - c3 - 1))
  s5$ = TRIM$(MID$(line$, c4 + 1, c5 - c4 - 1))
  s6$ = TRIM$(MID$(line$, c5 + 1, c6 - c5 - 1))
  s7$ = TRIM$(MID$(line$, c6 + 1))

  IF s1$ = "" THEN EXIT FUNCTION
  IF s2$ = "" THEN EXIT FUNCTION
  IF s7$ = "" THEN s7$ = LEFT$(s1$, 1)

  name$ = s1$
  file$ = s2$
  r = VAL(s3$)
  g = VAL(s4$)
  b = VAL(s5$)
  icon$ = LEFT$(s7$, 1)

  IF r < 0 THEN r = 0
  IF r > 255 THEN r = 255
  IF g < 0 THEN g = 0
  IF g > 255 THEN g = 255
  IF b < 0 THEN b = 0
  IF b > 255 THEN b = 255

  ParseAppLine = -1
END FUNCTION

SUB LoadDefaultApps
  appCount = 1
  appName$(1) = "Demo"
  appFile$(1) = "demoapp.bas"
  appColor(1) = RGB(0,120,255)
  appIcon$(1) = "D"
END SUB

SUB HandleInput
  LOCAL k$
  LOCAL code

  k$ = INKEY$
  IF k$ = "" THEN EXIT SUB

  code = ASC(k$)

  SELECT CASE code
    CASE KEY_LEFT
      MoveSelection -1, 0
    CASE KEY_RIGHT
      MoveSelection 1, 0
    CASE KEY_UP
      MoveSelection 0, -1
    CASE KEY_DOWN
      MoveSelection 0, 1
    CASE KEY_ENTER
      LaunchSelected
    CASE KEY_ESC
      ' reserved for future use in launcher
  END SELECT
END SUB

SUB LaunchSelected
  IF appCount = 0 THEN EXIT SUB

  CLS MAIN_BG
  TEXT SCREEN_W \ 2, SCREEN_H \ 2 - 8, "Launching", "CM", 1, 2, TEXT_FG, MAIN_BG
  TEXT SCREEN_W \ 2, SCREEN_H \ 2 + 16, appName$(selected), "CM", 1, 1, TEXT_FG, MAIN_BG
  PAUSE 250
  CHAIN appFile$(selected)
END SUB

SUB MoveSelection(dx, dy)
  LOCAL col
  LOCAL row
  LOCAL newCol
  LOCAL newRow
  LOCAL newSel
  LOCAL maxRows

  IF appCount = 0 THEN EXIT SUB

  col = (selected - 1) MOD COLS
  row = (selected - 1) \ COLS
  maxRows = (appCount - 1) \ COLS

  newCol = col + dx
  newRow = row + dy

  IF newCol < 0 THEN EXIT SUB
  IF newCol >= COLS THEN EXIT SUB
  IF newRow < 0 THEN EXIT SUB
  IF newRow > maxRows THEN EXIT SUB

  newSel = newRow * COLS + newCol + 1

  IF newSel >= 1 AND newSel <= appCount THEN
    selected = newSel
  END IF
END SUB

SUB DrawLauncher(sel)
  LOCAL i
  LOCAL x
  LOCAL y
  LOCAL col
  LOCAL row

  CLS MAIN_BG
  BOX 0, 0, SCREEN_W, 20, 1, TITLE_BG, TITLE_BG
  TEXT 8, 3, "PicoNaut", "LT", 1, 2, TEXT_FG, TITLE_BG
  TEXT SCREEN_W - 8, 4, "Enter=Launch", "RT", 1, 1, RGB(180,180,180), TITLE_BG

  FOR i = 1 TO appCount
    col = (i - 1) MOD COLS
    row = (i - 1) \ COLS

    x = START_X + col * (ICON_W + GAP_X)
    y = START_Y + row * (ICON_H + LABEL_H + GAP_Y)

    DrawTile x, y, i, (i = sel)
  NEXT i

  DrawStatusBar sel
END SUB

SUB DrawTile(x, y, index, isSelected)
  LOCAL borderColor
  LOCAL fillColor
  LOCAL labelBg

  IF isSelected THEN
    borderColor = SELECT_FG
    fillColor = SELECT_BG
    labelBg = MAIN_BG
    BOX x - 4, y - 4, ICON_W + 8, ICON_H + LABEL_H + 8, 2, SELECT_FG, MAIN_BG
  ELSE
    borderColor = RGB(255,255,255)
    fillColor = appColor(index)
    labelBg = MAIN_BG
  END IF

  BOX x, y, ICON_W, ICON_H, 1, borderColor, fillColor
  TEXT x + ICON_W \ 2, y + ICON_H \ 2, appIcon$(index), "CM", 1, 3, TEXT_FG, fillColor
  TEXT x + ICON_W \ 2, y + ICON_H + 6, appName$(index), "CT", 1, 1, TEXT_FG, labelBg
END SUB

SUB DrawStatusBar(sel)
  LOCAL message$

  BOX 0, SCREEN_H - 18, SCREEN_W, 18, 1, PANEL_BG, PANEL_BG

  IF appCount = 0 THEN
    message$ = "No apps configured"
    TEXT 6, SCREEN_H - 15, message$, "LT", 1, 1, TEXT_FG, PANEL_BG
  ELSE
    TEXT 6, SCREEN_H - 15, "Selected: " + appName$(sel), "LT", 1, 1, TEXT_FG, PANEL_BG
    TEXT SCREEN_W - 6, SCREEN_H - 15, appFile$(sel), "RT", 1, 1, RGB(180,180,180), PANEL_BG
  END IF
END SUB
