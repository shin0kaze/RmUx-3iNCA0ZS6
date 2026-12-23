# dev.nim — единый dev-скрипт проекта (кроссплатформенный).
# Запуск напрямую:  nim r scripts/dev.nim <команда> [аргументы]
# Через обёртки:    scripts/dev.sh <команда>  (Linux/macOS) / scripts\dev.bat <команда> (Windows)
#
# Команды:
#   deps     — установить зависимости (nimble install)
#   build    — сборка debug
#   release  — сборка release
#   run      — сборка release + запуск
#   test     — запуск тестов (testament all)
#   clean    — очистить bin/ (кроме logs)
#   fmt      — форматирование (nph), опц. путь [по умолчанию src/main.nim]
#   check    — стиль-чекер (--styleCheck:error), опц. путь

import std/os

const
  MainFile = "src/main.nim"
  BinDir = "bin"

proc runCmd(cmd: string) =
  echo "> ", cmd
  discard execShellCmd(cmd)

proc build(debug: bool) =
  let mode = if debug: "--debugger:native -g" else: "-d:release -d:strip"
  runCmd("nim c " & mode & " --out:" & BinDir / "main " & MainFile)

proc runGame() =
  runCmd("nim r -d:release -d:strip --out:" & BinDir / "main " & MainFile)

proc runTests() =
  runCmd("testament all")

proc clean() =
  createDir(BinDir)
  for kind, path in walkDir(BinDir):
    if kind == pcDir:
      if path.extractFilename != "logs":
        removeDir(path)
    else:
      removeFile(path)
  echo "bin очищен (кроме logs)"

proc fmt(path: string) =
  runCmd("nph " & path)

proc check(path: string) =
  runCmd("nim c --styleCheck:error " & path)

when isMainModule:
  let args = commandLineParams()
  if args.len == 0:
    echo "Команды: deps | build | release | run | test | clean | fmt [path] | check [path]"
    quit 1

  let path = if args.len > 1: args[1] else: MainFile

  case args[0]:
  of "deps":    runCmd("nimble install")
  of "build":   build(true)
  of "release": build(false)
  of "run":     runGame()
  of "test":    runTests()
  of "clean":   clean()
  of "fmt":     fmt(path)
  of "check":   check(path)
  else:
    echo "Неизвестная команда: ", args[0]
