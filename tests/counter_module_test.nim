import unittest2
import gui/controls/counter/counter_module

suite "CounterModel":
  test "initCounter sets value to 0":
    let model = initCounter()
    check model.value == 0

  test "initCounter returns proper type":
    let model = initCounter()
    check model is CounterModel

suite "CounterConstants":
  test "ButtonWidth is positive":
    check ButtonWidth > 0

  test "ButtonHeight is positive":
    check ButtonHeight > 0

  test "ButtonY is positive":
    check ButtonY > 0

  test "MinusX is less than PlusX":
    check MinusX < PlusX

  test "PlusX is less than ResetX":
    check PlusX < ResetX

  test "DisplayX is positive":
    check DisplayX > 0

  test "DisplayY is positive":
    check DisplayY > 0
