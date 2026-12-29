import std/options
import raylib
import game_logic
import gui/controls/counter/counter_module
import libs/mvu/mvu_lib

const
  ScreenWidth = 800
  ScreenHeight = 600
  TargetFPS = 60

type
  AppModel* = object
    game*: GameModel
    counter*: CounterModel

  AppMsgKind* = enum
    AppGame
    AppCounter

  AppMsg* = object
    case kind*: AppMsgKind
    of AppGame:
      gameMsg*: GameMsg
    of AppCounter:
      counterMsg*: CounterMsg

#region App update

proc appUpdate*(model: AppModel, msg: AppMsg): Option[MvuTransition[AppModel]] =
  ## Корневой Update: маршрутизирует сообщение подмодулю и оборачивает его
  ## дельты в AppModel.
  case msg.kind
  of AppGame:
    let states = gameUpdate(model.game, msg.gameMsg)
    if states.isNone:
      return none(MvuTransition[AppModel])
    var transition: MvuTransition[AppModel] = @[]
    for gameState in states.get():
      transition.add AppModel(game: gameState, counter: model.counter)
    result = some(transition)
  of AppCounter:
    let states = counterUpdate(model.counter, msg.counterMsg)
    if states.isNone:
      return none(MvuTransition[AppModel])
    var transition: MvuTransition[AppModel] = @[]
    for counterState in states.get():
      transition.add AppModel(game: model.game, counter: counterState)
    result = some(transition)

#endregion

#region Input edge

proc pollInputs(): seq[AppMsg] =
  ## Край ввода: опрашивает подсистемы в фиксированном порядке
  ## (игра → счётчик) и превращает ввод в сообщения.
  result = @[]
  let gameInput = readGameInput()
  if gameInput.isSome:
    result.add AppMsg(kind: AppGame, gameMsg: gameInput.get())
  let counterInput = readCounterInput()
  if counterInput.isSome:
    result.add AppMsg(kind: AppCounter, counterMsg: counterInput.get())

#endregion

#region Main

proc main() =
  # 1. Инициализация окна
  setConfigFlags(flags(WindowResizable, VsyncHint))
  initWindow(ScreenWidth, ScreenHeight, "DungeonCards")
  defer:
    closeWindow()

  setTargetFPS(TargetFPS)

  # 2. MVU: начальная Model + чистый Update
  var app = initMvu(AppModel(game: initGame(), counter: initCounter()), appUpdate)

  # 3. Главный игровой цикл: ввод → Update → View
  while not windowShouldClose():
    # 3.1. Ввод (сайд-эффект) → сообщения → Update
    for msg in pollInputs():
      discard app.dispatch(msg)

    # 3.2. Откат последнего действия и пропуск анимации (возможности ядра)
    if isKeyPressed(KeyboardKey.Backspace):
      discard app.undo()
    if isKeyPressed(KeyboardKey.Space):
      app.skipAnimations()

    # 3.3. View получает следующую дельту каждые 16 мс
    discard app.tick(getFrameTime())

    # 3.4. Отрисовка кадра: View читает только viewState
    drawing:
      clearBackground(RayWhite)
      drawGame(app.viewState.game)
      drawCounter(app.viewState.counter)
      drawText("Backspace: undo   Space: skip animation", 10, 570, 20, Gray)

#endregion

when isMainModule:
  main()
