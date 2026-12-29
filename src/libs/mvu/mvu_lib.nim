## MvuLib — своя реализация MVU (Model-View-Update), SPEC §3.
##
## Model — состояние игры (значимый тип). Update — чистая функция
## `model × msg → Option[цепочка состояний]`: цепочка — уже вычисленные
## дельты одного хода, от первого кадра анимации (states[0]) до актуальной
## Model (states[^1], точка нового действия). `none` — логическая ошибка:
## Model не меняется.
##
## View получает по одной дельте каждые FrameMs (16 мс) через `tick`;
## `skipAnimations` досрочно доводит View до актуальной Model без вреда для
## Model/Update. Idle-анимации в историю не пишутся — View вычисляет их сам
## из `viewState`.
##
## История хранит Model до каждого действия — `undo` откатывает последнее.
## Сайд-эффекты, влияющие на Model, — только ввод игрока (превращается в Msg
## на краю цикла) и загрузка сохранения (`loadModel`).

import std/[deques, options]

const
  FrameMs* = 16
  FrameSec* = 16.0'f32 / 1000.0'f32

type
  MvuTransition*[Model] = seq[Model]
    ## Цепочка дельт одного хода: states[0] — первый кадр анимации,
    ## states[^1] — актуальное состояние (точка нового действия).

  MvuUpdate*[Model, Msg] = proc(model: Model, msg: Msg): Option[MvuTransition[Model]]
    ## Чистый редьюсер. Никаких времени, случайностей и ввода внутри.

  MvuApp*[Model, Msg] = object
    ## Ядро MVU: состояние, история действий, очередь дельт анимации.
    model*: Model ## актуальная (логическая) Model
    viewState*: Model ## Model, которую сейчас проигрывает View
    updateFn*: MvuUpdate[Model, Msg]
    history*: seq[Model]
      ## состояния до каждого действия (для отката)
    frames*: Deque[Model]
      ## ещё не проигранные дельты анимации
    acc*: float32 ## накопитель времени кадра, сек

# ───────────────────────────────────────────────
# Инициализация
# ───────────────────────────────────────────────

proc initMvu*[Model, Msg](
    initial: Model, update: MvuUpdate[Model, Msg]
): MvuApp[Model, Msg] =
  ## Создаёт ядро MVU с начальным состоянием и чистым Update.
  result = MvuApp[Model, Msg](
    model: initial,
    viewState: initial,
    updateFn: update,
    history: @[],
    frames: initDeque[Model](),
    acc: 0.0'f32,
  )

# ───────────────────────────────────────────────
# Update: сообщение → цепочка дельт
# ───────────────────────────────────────────────

proc dispatch*[Model, Msg](app: var MvuApp[Model, Msg], msg: Msg): bool =
  ## Применяет сообщение к Model.
  ## false — логическая ошибка (Update вернул none или пустую цепочку):
  ## Model, View и история не меняются.
  let transition = app.updateFn(app.model, msg)
  if transition.isNone or transition.get().len == 0:
    return false

  let states = transition.get()
  app.history.add app.model
  app.model = states[^1]

  # Новая точка действия: незавершённая анимация прошлого хода пропускается
  # (SPEC §3), View сразу получает первую дельту нового хода.
  app.frames.clear()
  app.acc = 0.0'f32
  app.viewState = states[0]
  for i in 1 ..< states.len:
    app.frames.addLast states[i]
  true

# ───────────────────────────────────────────────
# View: проигрывание дельт
# ───────────────────────────────────────────────

proc isAnimating*[Model, Msg](app: MvuApp[Model, Msg]): bool =
  ## true — у View ещё есть непроигранные дельты.
  app.frames.len > 0

proc tick*[Model, Msg](app: var MvuApp[Model, Msg], deltaSeconds: float32): bool =
  ## Продвигает анимацию: каждые FrameMs (16 мс) View получает следующую
  ## дельту. true — viewState изменилась за этот тик.
  if app.frames.len == 0:
    app.acc = 0.0'f32
    return false
  if deltaSeconds <= 0.0'f32:
    return false

  app.acc += deltaSeconds
  var changed = false
  while app.acc >= FrameSec and app.frames.len > 0:
    app.acc -= FrameSec
    app.viewState = app.frames.popFirst()
    changed = true
  changed

proc skipAnimations*[Model, Msg](app: var MvuApp[Model, Msg]) =
  ## Пропускает анимацию до актуальной Model (SPEC §3): Model и Update
  ## не затрагиваются, View просто показывает итог хода.
  app.viewState = app.model
  app.frames.clear()
  app.acc = 0.0'f32

# ───────────────────────────────────────────────
# История: откат
# ───────────────────────────────────────────────

proc canUndo*[Model, Msg](app: MvuApp[Model, Msg]): bool =
  ## true — есть что откатить.
  app.history.len > 0

proc undo*[Model, Msg](app: var MvuApp[Model, Msg]): bool =
  ## Откат последнего действия (SPEC §3). Анимация отменяется, View сразу
  ## показывает восстановленную Model. false — откатывать нечего.
  if app.history.len == 0:
    return false
  app.model = app.history.pop()
  app.viewState = app.model
  app.frames.clear()
  app.acc = 0.0'f32
  true

# ───────────────────────────────────────────────
# Загрузка сохранения
# ───────────────────────────────────────────────

proc loadModel*[Model, Msg](app: var MvuApp[Model, Msg], saved: Model) =
  ## Заменяет Model загруженным сохранением (сайд-эффект из SPEC §3).
  ## История и анимация сбрасываются: сохранение — новая база.
  app.model = saved
  app.viewState = saved
  app.history.setLen(0)
  app.frames.clear()
  app.acc = 0.0'f32
