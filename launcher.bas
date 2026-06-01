OPTION DEFAULT INTEGER

' PicoNaut launcher for PicoCalc / PicoMite
' First version: icon grid, arrow navigation, Enter to launch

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

CONST KEY_ENTER = 13
CONST KEY_ESC = 27

' These values may need adjustment for the actual PicoCalc keyboard mapping.
CONST KEY_LEFT = 130
CONST KEY_RIGHT = 131
CONST KEY_UP = 128
CONST KEY_DOWN = 129

DIM appName$(8)
DIM appFile$(8)
DIM appColor(8)
DIM appIcon$(8)

appCount = 6
selected = 1

InitApps

DO
  DrawLauncher selected
  HandleInput
  PAUSE 25
LOOP

SUB InitApps
  appName$(1) = "Demo"
  appFile$(1) = "demoapp.bas"
  appColor(1) = RGB(0,120,255)
  appIcon$(1) = "D"

  appName$(2) = "Calc"
  appFile$(2) = "calc.bas"
  appColor(2) = RGB(0,180,120)
  appIcon$(2) = "C"

  appName$(3) = "Clock"
  appFile$(3) = "clock.bas"
  appColor(3) = RGB(255,170,0)
  appIcon$(3) = "K"

  appName$(4) = "Game"
  appFile$(4) = "game.bas"
  appColor(4) = RGB(220,80,80)
  appIcon$(4) = "G"

  appName$(5) = "Monitor"
  appFile$(5) = "monitor.bas"
  appColor(5) = RGB(180,80,220)
  appIcon$(5) = "M"

  appName$(6) = "Setup"
  appFile$(6) = "setup.bas"
  appColor(6) = RGB(140,140,140)
  appIcon$(6) = "S"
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
  TEXT SCREEN_W - 8, 4, "Enter=Launch  Esc=Reserved", "RT", 1, 1, RGB(180,180,180), TITLE_BG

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
  BOX 0, SCREEN_H - 18, SCREEN_W, 18, 1, PANEL_BG, PANEL_BG
  TEXT 6, SCREEN_H - 15, "Selected: " + appName$(sel), "LT", 1, 1, TEXT_FG, PANEL_BG
  TEXT SCREEN_W - 6, SCREEN_H - 15, appFile$(sel), "RT", 1, 1, RGB(180,180,180), PANEL_BG
END SUB
