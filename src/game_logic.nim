## GameLogic — базовая игровая логика (отладочная заглушка): шаги игрока.
## MVU (SPEC §3): GameModel — состояние, GameMsg — шаг, gameUpdate — чистый
## Update, drawGame — View, readGameInput — край ввода (клавиша → сообщение).

import std/options
import raylib
import libs/mvu/mvu_lib

const StepPixels* = 40.0'f32

type
  GameModel* = object
    playerPos*: Vector2

  GameMsg* = enum
    MoveUp
    MoveDown
    MoveLeft
    MoveRight

# ───────────────────────────────────────────────
# Model
# ───────────────────────────────────────────────

proc initGame*(): GameModel =
  ## Начальное состояние: игрок в центре окна.
  result = GameModel(playerPos: Vector2(x: 400.0, y: 300.0))

# ───────────────────────────────────────────────
# Update (чистая функция)
# ───────────────────────────────────────────────

proc gameUpdate*(model: GameModel, msg: GameMsg): Option[MvuTransition[GameModel]] =
  ## Один шаг игрока за одно сообщение, без deltaTime: мир пошаговый.
  var next = model
  case msg
  of MoveUp:
    next.playerPos.y = next.playerPos.y - StepPixels
  of MoveDown:
    next.playerPos.y = next.playerPos.y + StepPixels
  of MoveLeft:
    next.playerPos.x = next.playerPos.x - StepPixels
  of MoveRight:
    next.playerPos.x = next.playerPos.x + StepPixels
  some(@[next])

# ───────────────────────────────────────────────
# View
# ───────────────────────────────────────────────

proc drawGame*(model: GameModel) =
  ## Отрисовка: игрок кругом и подсказка управления.
  drawCircle(model.playerPos, 20.0, Red)
  drawText("WASD / Arrows: step", 10, 10, 20, DarkGray)

# ───────────────────────────────────────────────
# Input (край цикла: сайд-эффект)
# ───────────────────────────────────────────────

proc readGameInput*(): Option[GameMsg] =
  ## Нажатие клавиши → одно сообщение-шаг (пошаговая игра).
  if isKeyPressed(KeyboardKey.W) or isKeyPressed(KeyboardKey.Up):
    return some(MoveUp)
  if isKeyPressed(KeyboardKey.S) or isKeyPressed(KeyboardKey.Down):
    return some(MoveDown)
  if isKeyPressed(KeyboardKey.A) or isKeyPressed(KeyboardKey.Left):
    return some(MoveLeft)
  if isKeyPressed(KeyboardKey.D) or isKeyPressed(KeyboardKey.Right):
    return some(MoveRight)
  none(GameMsg)
