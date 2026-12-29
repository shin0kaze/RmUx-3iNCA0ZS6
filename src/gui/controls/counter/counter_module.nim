## CounterModule — MVU-контрол (SPEC §3).
## Model: значение счётчика.
## Update: `counterUpdate` — чистая функция, по сообщению строит дельту.
## View: `drawCounter` — значение и три кнопки (-, Reset, +).
## Input: `readCounterInput` — клик мыши превращается в сообщение (край цикла).

import std/options
import raylib
import ../../../libs/mvu/mvu_lib

const
  ButtonWidth*: int32 = 100
  ButtonHeight*: int32 = 50
  ButtonY*: int32 = 300

  MinusX*: int32 = 150
  PlusX*: int32 = 300
  ResetX*: int32 = 450

  DisplayX*: int32 = 250
  DisplayY*: int32 = 200

type
  CounterModel* = object
    value*: int

  CounterMsg* = enum
    Decrement
    Increment
    Reset

# ───────────────────────────────────────────────
# Model
# ───────────────────────────────────────────────

proc initCounter*(): CounterModel =
  result = CounterModel(value: 0)

# ───────────────────────────────────────────────
# Update (чистая функция)
# ───────────────────────────────────────────────

proc counterUpdate*(
    model: CounterModel, msg: CounterMsg
): Option[MvuTransition[CounterModel]] =
  ## Возвращает дельту нового состояния; анимации у счётчика нет — один кадр.
  var next = model
  case msg
  of Decrement:
    next.value = next.value - 1
  of Increment:
    next.value = next.value + 1
  of Reset:
    next.value = 0
  some(@[next])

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
# Input (край цикла: сайд-эффект)
# ───────────────────────────────────────────────

proc hitButton(mousePos: Vector2, x: int32): bool =
  checkCollisionPointRec(
    mousePos,
    Rectangle(
      x: x.float32,
      y: ButtonY.float32,
      width: ButtonWidth.float32,
      height: ButtonHeight.float32,
    ),
  )

proc readCounterInput*(): Option[CounterMsg] =
  ## Единственное место контрола, читающее мышь: клик по кнопке → сообщение.
  if not isMouseButtonPressed(MouseButton.Left):
    return none(CounterMsg)

  let mousePos = getMousePosition()
  if hitButton(mousePos, MinusX):
    some(Decrement)
  elif hitButton(mousePos, PlusX):
    some(Increment)
  elif hitButton(mousePos, ResetX):
    some(Reset)
  else:
    none(CounterMsg)

# ───────────────────────────────────────────────
# Демонстрационный isMainModule
# ───────────────────────────────────────────────

when isMainModule:
  import main

  echo "Counter module loaded. Use initCounter(), counterUpdate(), drawCounter()."
