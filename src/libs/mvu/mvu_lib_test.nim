import std/[deques, options]
import unittest2
import mvu_lib

type
  TestModel = object
    value: int

  TestMsg = enum
    Inc
    Dec
    Fail
    Empty
    Multi

proc testUpdate(model: TestModel, msg: TestMsg): Option[MvuTransition[TestModel]] =
  case msg
  of Inc:
    some(@[TestModel(value: model.value + 1)])
  of Dec:
    some(@[TestModel(value: model.value - 1)])
  of Fail:
    none(MvuTransition[TestModel])
  of Empty:
    some(newSeq[TestModel]())
  of Multi:
    var states: seq[TestModel] = @[]
    for i in 1 .. 3:
      states.add TestModel(value: model.value + i)
    some(states)

proc newApp(): MvuApp[TestModel, TestMsg] =
  initMvu(TestModel(value: 0), testUpdate)

suite "MvuApp: инициализация":
  test "model и viewState равны начальному состоянию":
    let app = newApp()
    check app.model.value == 0
    check app.viewState.value == 0

  test "история и анимация пусты":
    let app = newApp()
    check not app.canUndo()
    check not app.isAnimating()
    check app.history.len == 0
    check app.frames.len == 0

suite "MvuApp: dispatch":
  test "сообщение добавляет дельту к Model":
    var app = newApp()
    check app.dispatch(Inc)
    check app.model.value == 1
    check app.viewState.value == 1
    check app.canUndo()

  test "несколько сообщений накапливаются детерминированно":
    var app = newApp()
    check app.dispatch(Inc)
    check app.dispatch(Inc)
    check app.dispatch(Dec)
    check app.model.value == 1
    check app.history.len == 3

  test "логическая ошибка (none) не меняет Model и историю":
    var app = newApp()
    check app.dispatch(Inc)
    check not app.dispatch(Fail)
    check app.model.value == 1
    check app.viewState.value == 1
    check app.history.len == 1

  test "пустая цепочка дельт считается логической ошибкой":
    var app = newApp()
    check not app.dispatch(Empty)
    check app.model.value == 0
    check not app.canUndo()

  test "цепочка дельт: View получает первую дельту сразу":
    var app = newApp()
    check app.dispatch(Multi)
    check app.model.value == 3
    check app.viewState.value == 1
    check app.isAnimating()
    check app.frames.len == 2

  test "новое действие доигрывает только новую цепочку":
    var app = newApp()
    check app.dispatch(Multi)
    check app.dispatch(Inc)
    check app.model.value == 4
    check app.viewState.value == 4
    check not app.isAnimating()

suite "MvuApp: tick и анимация":
  test "дельта не выдаётся раньше 16 мс":
    var app = newApp()
    discard app.dispatch(Multi)
    check not app.tick(0.010'f32)
    check app.viewState.value == 1
    check app.frames.len == 2

  test "дельта выдаётся каждые 16 мс":
    var app = newApp()
    discard app.dispatch(Multi)
    check not app.tick(0.010'f32)
    check app.tick(0.010'f32)
    check app.viewState.value == 2
    check app.frames.len == 1
    check app.tick(0.020'f32)
    check app.viewState.value == 3
    check app.viewState.value == app.model.value
    check not app.isAnimating()

  test "граница кадра ровно 16 мс":
    var app = newApp()
    discard app.dispatch(Multi)
    check app.tick(FrameSec)
    check app.viewState.value == 2
    check app.frames.len == 1

  test "большой шаг времени проигрывает несколько дельт за тик":
    var app = newApp()
    discard app.dispatch(Multi)
    check app.tick(0.100'f32)
    check app.viewState.value == 3
    check not app.isAnimating()

  test "нулевой и отрицательный шаг времени не двигают анимацию":
    var app = newApp()
    discard app.dispatch(Multi)
    check not app.tick(0.0'f32)
    check not app.tick(-0.1'f32)
    check app.viewState.value == 1
    check app.frames.len == 2

  test "tick без анимации ничего не меняет":
    var app = newApp()
    check not app.tick(1.0'f32)
    check app.viewState.value == 0

  test "Update получает актуальную Model, а не viewState":
    var app = newApp()
    discard app.dispatch(Multi)
    discard app.tick(0.020'f32)
    check app.viewState.value == 2
    check app.model.value == 3
    check app.dispatch(Inc)
    check app.model.value == 4

suite "MvuApp: skipAnimations":
  test "View догоняет актуальную Model":
    var app = newApp()
    discard app.dispatch(Multi)
    app.skipAnimations()
    check app.viewState.value == 3
    check app.viewState.value == app.model.value
    check not app.isAnimating()

  test "пропуск не создаёт действие в истории":
    var app = newApp()
    discard app.dispatch(Multi)
    app.skipAnimations()
    check app.history.len == 1
    check app.canUndo()

suite "MvuApp: undo":
  test "откат последнего действия возвращает Model и View":
    var app = newApp()
    discard app.dispatch(Inc)
    discard app.dispatch(Inc)
    check app.undo()
    check app.model.value == 1
    check app.viewState.value == 1
    check app.undo()
    check app.model.value == 0
    check not app.canUndo()

  test "откат без действий возвращает false":
    var app = newApp()
    check not app.undo()
    check app.model.value == 0

  test "откат отменяет незавершённую анимацию":
    var app = newApp()
    discard app.dispatch(Multi)
    check app.undo()
    check app.model.value == 0
    check app.viewState.value == 0
    check not app.isAnimating()
    check not app.canUndo()

  test "откат не откатывает уже откатанное повторно":
    var app = newApp()
    discard app.dispatch(Inc)
    check app.undo()
    check not app.undo()

suite "MvuApp: loadModel":
  test "загрузка заменяет Model и View":
    var app = newApp()
    discard app.dispatch(Multi)
    app.loadModel(TestModel(value: 42))
    check app.model.value == 42
    check app.viewState.value == 42

  test "загрузка сбрасывает историю и анимацию":
    var app = newApp()
    discard app.dispatch(Multi)
    app.loadModel(TestModel(value: 42))
    check not app.canUndo()
    check not app.isAnimating()
    check app.history.len == 0
    check app.frames.len == 0

  test "после загрузки можно снова действовать и откатывать":
    var app = newApp()
    app.loadModel(TestModel(value: 10))
    discard app.dispatch(Inc)
    check app.model.value == 11
    check app.undo()
    check app.model.value == 10
