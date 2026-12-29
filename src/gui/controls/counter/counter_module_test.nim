import std/options
import unittest2
import counter_module

suite "CounterUpdate":
  test "Increment добавляет 1":
    let model = CounterModel(value: 5)
    let transition = counterUpdate(model, Increment)
    check transition.isSome
    check transition.get().len == 1
    check transition.get()[0].value == 6

  test "Decrement вычитает 1":
    let model = CounterModel(value: 5)
    let transition = counterUpdate(model, Decrement)
    check transition.isSome
    check transition.get().len == 1
    check transition.get()[0].value == 4

  test "Decrement уходит в отрицательные значения":
    let model = CounterModel(value: 0)
    let transition = counterUpdate(model, Decrement)
    check transition.isSome
    check transition.get()[0].value == -1

  test "Reset обнуляет значение":
    let model = CounterModel(value: 42)
    let transition = counterUpdate(model, Reset)
    check transition.isSome
    check transition.get()[0].value == 0

  test "Update не мутирует исходную модель":
    var model = CounterModel(value: 5)
    discard counterUpdate(model, Increment)
    check model.value == 5

suite "CounterModel: init":
  test "initCounter задаёт ноль":
    let model = initCounter()
    check model.value == 0
