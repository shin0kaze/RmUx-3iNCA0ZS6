import raylib
import game_logic
import gui/controls/counter/counter_module

const
  ScreenWidth = 800
  ScreenHeight = 600
  TargetFPS = 60

#region Main

proc main() =
  # 1. Инициализация окна
  setConfigFlags(flags(WindowResizable, VsyncHint))
  initWindow(ScreenWidth, ScreenHeight, "My Naylib Game")
  defer:
    closeWindow()

  setTargetFPS(TargetFPS)

  # 2. Инициализация игры
  var game = initGame()
  var counter = initCounter()

  # 3. Главный игровой цикл
  while not windowShouldClose():
    # Обновление логики
    let deltaTime = getFrameTime()
    game.update(deltaTime)

    # MVU: сначала обрабатываем ввод
    updateCounter(counter)

    # Отрисовка кадра
    # Шаблон drawing: автоматически вызывает beginDrawing() и endDrawing()
    # и гарантирует, что они будут вызваны парно, даже при ошибке[reference:1]
    drawing:
      clearBackground(RayWhite)
      game.draw()
      drawCounter(counter)

#endregion

# Запускаем игру
when isMainModule:
  main()
