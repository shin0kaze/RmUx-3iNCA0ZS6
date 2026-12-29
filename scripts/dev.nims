#!/usr/bin/env -S nim e --hints:off
# dev.nims — единый dev-скрипт проекта (кроссплатформенный, NimScript).
# Запуск напрямую:  nim e scripts/dev.nims <команда> [аргументы]   (компиляция в C и gcc не нужны)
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

import std/strutils

const
  MainFile = "src/main.nim"
  BinDir = "bin"
  Usage =
    "Команды: deps | build | release | run | test | clean | fmt [path] | check [path]"

when defined(windows):
  const Exe = ".exe"
  const DirSep = '\\'
  const CdPrefix = "cd /d "
else:
  const Exe = ""
  const DirSep = '/'
  const CdPrefix = "cd "

proc lastDirSep(path: string): int =
  max(path.rfind('/'), path.rfind('\\'))

proc dirName(path: string): string =
  let i = lastDirSep(path)
  if i > 0:
    path[0 ..< i]
  else:
    ""

proc baseName(path: string): string =
  let i = lastDirSep(path)
  if i >= 0:
    path[i + 1 .. path.len - 1]
  else:
    path

proc quoted(path: string): string =
  if path.contains(' ') or path.contains('"'):
    '"' & path & '"'
  else:
    path

proc isAbs(path: string): bool =
  if path.len == 0:
    false
  elif path[0] == '/':
    true
  else:
    path.len > 1 and path[1] == ':'

# Аргументы скрипта: paramStr видит всю командную строку nim —
# 0 = nim, 1 = e, далее флаги/путь скрипта, и только потом аргументы скрипта.
var scriptIdx = 2
for i in 0 .. paramCount():
  if baseName(paramStr(i)) == "dev.nims":
    scriptIdx = i
    break

var scriptArgs: seq[string] = @[]
for i in scriptIdx + 1 .. paramCount():
  scriptArgs.add paramStr(i)

let
  nimExe = quoted(paramStr(0))
  toolDir = dirName(paramStr(0))
  absScript = (
    if isAbs(paramStr(scriptIdx)): paramStr(scriptIdx)
    else: getCurrentDir() & DirSep & paramStr(scriptIdx)
  )
  scriptDir = dirName(absScript)
  # gorgeEx запускает команды в каталоге скрипта (scripts/), а не в cwd,
  # поэтому все внешние команды выполняем из корня проекта.
  repoRoot =
    if scriptDir.len > 0:
      dirName(scriptDir)
    else:
      "."

proc tool(name: string): string =
  ## Утилита из тулчейна рядом с nim (nimble, testament), иначе — из PATH.
  let sibling = (if toolDir.len > 0: toolDir & DirSep else: "") & name & Exe
  if fileExists(sibling):
    quoted(sibling)
  else:
    name

proc binPath(): string =
  BinDir & DirSep & "main" & Exe

var failed = false

proc runCmd(cmd: string) =
  echo "> ", cmd
  let (output, exitCode) = gorgeEx(CdPrefix & quoted(repoRoot) & " && " & cmd)
  if output.len > 0:
    echo output
  if exitCode != 0:
    echo "! код возврата: ", exitCode
    failed = true

proc build(debug: bool) =
  let mode = if debug: "--debugger:native -g" else: "-d:release -d:strip"
  runCmd(nimExe & " c " & mode & " --out:" & binPath() & " " & MainFile)

proc runGame() =
  runCmd(nimExe & " r -d:release -d:strip --out:" & binPath() & " " & MainFile)

proc runTests() =
  runCmd(tool("testament") & " all")

proc clean() =
  mkDir(BinDir)
  for path in listFiles(BinDir):
    rmFile(path)
  for path in listDirs(BinDir):
    if baseName(path) != "logs":
      rmDir(path)
  echo "bin очищен (кроме logs)"

proc fmt(path: string) =
  runCmd(tool("nph") & " " & quoted(path))

proc check(path: string) =
  runCmd(nimExe & " c --styleCheck:error " & quoted(path))

if scriptArgs.len == 0:
  echo Usage
  quit 1

let argPath =
  if scriptArgs.len > 1:
    scriptArgs[1]
  else:
    MainFile

case scriptArgs[0]
of "deps":
  runCmd(tool("nimble") & " install")
of "build":
  build(true)
of "release":
  build(false)
of "run":
  runGame()
of "test":
  runTests()
of "clean":
  clean()
of "fmt":
  fmt(argPath)
of "check":
  check(argPath)
else:
  echo "Неизвестная команда: ", scriptArgs[0]
  echo Usage
  quit 1

if failed:
  quit 1
