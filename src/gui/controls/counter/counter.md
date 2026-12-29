# Counter Module

## Описание
Контрол "Счётчик" реализует MVU-паттерн через ядро `libs/mvu/mvu_lib`:
- **Model:** `CounterModel` — хранит текущее значение `value: int`
- **Update:** `counterUpdate(model, msg)` — чистая функция: `CounterMsg` → `Option[MvuTransition]`
- **View:** `drawCounter(model)` — отображает значение и три кнопки: `-`, `Reset`, `+`
- **Input:** `readCounterInput()` — читает клик мыши и превращает его в `CounterMsg` (сайд-эффект на краю цикла)

`CounterMsg`: `Decrement`, `Increment`, `Reset`. Дельтa всегда одна (один кадр) — анимации у счётчика нет.

## Пример использования
```nim
import libs/mvu/mvu_lib
import gui/controls/counter/counter_module

var app = initMvu(initCounter(), counterUpdate)

# В игровом цикле (край ввода → Update → View):
let input = readCounterInput()
if input.isSome:
  discard app.dispatch(input.get())
discard app.tick(getFrameTime())
drawing:
  drawCounter(app.viewState)
```

## API
- Импорт ядра: `import ../../../libs/mvu/mvu_lib` (относительный путь — см. `libs/mvu/mvu.md`)
- Тесты рядом: `counter_module_test.nim` (чистый Update и init; клики мыши не мокаются — нуждаются в окне)

## Кнопки
| Кнопка | Координаты (x, y) | Размер (w×h) |
|--------|-------------------|---------------|
| `-`    | 150, 300          | 100×50        |
| `+`    | 300, 300          | 100×50        |
| Reset  | 450, 300          | 100×50        |

Счётчик отображается в (250, 200) размер шрифта 40.

## Список задач
- [ ] Сделать кнопки красивее (скруглённые углы, тени)
- [ ] Добавить поддержку клавиатуры (стрелки, R)
- [ ] Вынести позиционирование в отдельную конфигурацию

## История решений
- Контрол создан как отдельный модуль в `src/gui/controls/counter/`
- API использует `raylib` напрямую, без абстракций, чтобы не плодить лишние слои
- Переведён на ядро MVU: `updateCounter` заменён чистой `counterUpdate(model, msg)`,
  чтение мыши вынесено в `readCounterInput`. Мутирующий `updateCounter` удалён —
  мутации модели в обход `dispatch` противоречат SPEC §3.
- Старые тесты лежат в `tests/counter_module_test.nim` (перенос к модулю — задача
  `src/main.md`); новые тесты Update — рядом с модулем по SPEC §6.
