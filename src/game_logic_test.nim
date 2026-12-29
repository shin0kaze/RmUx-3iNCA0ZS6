import std/options
import unittest2
import game_logic

suite "GameModel: init":
  test "initGame ставит игрока в центр окна":
    let model = initGame()
    check model.playerPos.x == 400.0'f32
    check model.playerPos.y == 300.0'f32

suite "GameUpdate":
  test "MoveUp уменьшает y на шаг":
    let transition = gameUpdate(initGame(), MoveUp)
    check transition.isSome
    check transition.get().len == 1
    check transition.get()[0].playerPos.y == 300.0'f32 - StepPixels
    check transition.get()[0].playerPos.x == 400.0'f32

  test "MoveDown увеличивает y на шаг":
    let transition = gameUpdate(initGame(), MoveDown)
    check transition.isSome
    check transition.get()[0].playerPos.y == 300.0'f32 + StepPixels

  test "MoveLeft уменьшает x на шаг":
    let transition = gameUpdate(initGame(), MoveLeft)
    check transition.isSome
    check transition.get()[0].playerPos.x == 400.0'f32 - StepPixels
    check transition.get()[0].playerPos.y == 300.0'f32

  test "MoveRight увеличивает x на шаг":
    let transition = gameUpdate(initGame(), MoveRight)
    check transition.isSome
    check transition.get()[0].playerPos.x == 400.0'f32 + StepPixels

  test "шаг не мутирует исходную модель":
    var model = initGame()
    discard gameUpdate(model, MoveUp)
    check model.playerPos.y == 300.0'f32

  test "шаги накапливаются":
    var model = initGame()
    for msg in [MoveRight, MoveRight, MoveDown, MoveLeft]:
      let transition = gameUpdate(model, msg)
      check transition.isSome
      model = transition.get()[^1]
    check model.playerPos.x == 400.0'f32 + StepPixels
    check model.playerPos.y == 300.0'f32 + StepPixels
