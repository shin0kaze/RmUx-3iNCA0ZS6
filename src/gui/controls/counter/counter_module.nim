## CounterModule — MVU-контрол.
## Модель: значение счётчика.
## View: отображает значение и три кнопки (-, Reset, +).
## Update: по клику мыши изменяет модель.

import raylib

type
  CounterModel* = object
    value*: int

  CounterButtonKind* = enum
    Minus
    Plus
    Reset

const
  ButtonWidth*: int32 = 100
  ButtonHeight*: int32 = 50
  ButtonY*: int32 = 300

  MinusX*: int32 = 150
  PlusX*: int32 = 300
  ResetX*: int32 = 450

  DisplayX*: int32 = 250
  DisplayY*: int32 = 200

# ───────────────────────────────────────────────
# View
# ───────────────────────────────────────────────

proc drawCounter*(model: CounterModel) =
  ## Отрисовывает счётчик: значение и три кнопки.
  # Значение
  let valueText = $model.value
  drawText(valueText, DisplayX, DisplayY, 40, Black)

  # Кнопка "-"
  drawRectangle(MinusX, ButtonY, ButtonWidth, ButtonHeight, LightGray)
  drawText("-", MinusX + 25, ButtonY + 10, 30, Black)

  # Кнопка "+"
  drawRectangle(PlusX, ButtonY, ButtonWidth, ButtonHeight, LightGray)
  drawText("+", PlusX + 25, ButtonY + 10, 30, Black)

  # Кнопка "Reset"
  drawRectangle(ResetX, ButtonY, ButtonWidth, ButtonHeight, LightGray)
  drawText("Reset", ResetX + 10, ButtonY + 10, 20, Black)

# ───────────────────────────────────────────────
# Input / Update
# ───────────────────────────────────────────────

proc updateCounter*(model: var CounterModel) =
  ## Обрабатывает ввод: проверяет клики по кнопкам и изменяет модель.
  if not isMouseButtonPressed(MouseButton.Left):
    return

  let mousePos = getMousePosition()
  var clicked: CounterButtonKind

  if checkCollisionPointRec(
    mousePos,
    Rectangle(
      x: MinusX.float32,
      y: ButtonY.float32,
      width: ButtonWidth.float32,
      height: ButtonHeight.float32,
    ),
  ):
    clicked = CounterButtonKind.Minus
  elif checkCollisionPointRec(
    mousePos,
    Rectangle(
      x: PlusX.float32,
      y: ButtonY.float32,
      width: ButtonWidth.float32,
      height: ButtonHeight.float32,
    ),
  ):
    clicked = CounterButtonKind.Plus
  elif checkCollisionPointRec(
    mousePos,
    Rectangle(
      x: ResetX.float32,
      y: ButtonY.float32,
      width: ButtonWidth.float32,
      height: ButtonHeight.float32,
    ),
  ):
    clicked = CounterButtonKind.Reset
  else:
    return

  case clicked
  of CounterButtonKind.Minus:
    model.value = model.value - 1
  of CounterButtonKind.Plus:
    model.value = model.value + 1
  of CounterButtonKind.Reset:
    model.value = 0

# ───────────────────────────────────────────────
# Инициализация модели
# ───────────────────────────────────────────────

proc initCounter*(): CounterModel =
  result = CounterModel(value: 0)

# ───────────────────────────────────────────────
# Демонстрационный isMainModule
# ───────────────────────────────────────────────

when isMainModule:
  import main

  echo "Counter module loaded. Use initCounter(), drawCounter(), updateCounter()."
