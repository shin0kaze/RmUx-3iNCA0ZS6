# game_logic — базовый модуль игровой логики

Базовое состояние игры и его обновление/отрисовка. Сейчас это отладочный скелет:
шаги игрока по нажатию клавиш (WASD/стрелки). По мере роста должен разбиваться
на feature-модули.

## API
- Зависит от: `raylib`, `libs/mvu/mvu_lib`, `std/options`
- Экспортирует:
  - `type GameModel*` — состояние (`playerPos: Vector2`)
  - `type GameMsg* = enum MoveUp, MoveDown, MoveLeft, MoveRight`
  - `const StepPixels*: float32 = 40.0` — размер шага
  - `proc initGame*(): GameModel` — начальное состояние (400, 300)
  - `proc gameUpdate*(model, msg): Option[MvuTransition[GameModel]]` — чистый Update, один шаг за сообщение
  - `proc drawGame*(model: GameModel)` — View
  - `proc readGameInput*(): Option[GameMsg]` — край ввода: `isKeyPressed` → сообщение
- Кому доступен: корневому `main` и вышестоящим модулям
- Тесты рядом: `src/game_logic_test.nim`

## Описание и обоснование
- Выделен отдельно от `main`, чтобы точка входа оставалась тонкой.
- Переведён на MVU (SPEC §3): `gameUpdate` — чистая функция без `deltaTime`,
  поэтому движение пошаговое (по нажатию), а не непрерывное — игра пошаговая
  по SPEC §1. `isKeyDown` заменён на `isKeyPressed` в `readGameInput`.

## Примеры с точки зрения игрока
- Каждое нажатие WASD/стрелки сдвигает персонажа на 40 px; движение
  дискретное, без инерции.

## Список задач
- [ ] Разбить на feature-модули с постфиксом `_module` (игрок, карта, враги) по мере роста
- [ ] Ограничить движение границами поля/окна
- [ ] Добавить unit-тесты на границах поля (SPEC §6)

## История решений
- Сначала движение было непрерывным (`isKeyDown` + `deltaTime`) — несовместимо
  с чистой Update по SPEC §3; заменено на шаги за сообщение.
