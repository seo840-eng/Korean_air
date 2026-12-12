@echo off
setlocal EnableExtensions DisableDelayedExpansion
chcp 65001 >nul
pushd "%~dp0" || exit /b 1
title SKYPASS Finder
echo [1/3] 실행 환경 확인
where node >nul 2>&1 || goto node_missing
where npm.cmd >nul 2>&1 || goto node_missing
node scripts\check-environment.mjs --prerequisites
if errorlevel 1 goto python_check
if exist "node_modules\.bin\vitest.cmd" goto check
echo 처음 실행할 때 프로젝트에 필요한 패키지를 npm에서 내려받습니다.
call npm.cmd ci --no-fund --no-audit
if errorlevel 1 goto fail
:check
call setup-windows.bat --check
if errorlevel 1 goto fail
echo [2/3] 저장된 달력으로 검사합니다. 현재 좌석은 조회하지 않습니다.
call npm.cmd test -- tests/parser.test.ts tests/collector.test.ts
if errorlevel 1 goto fail
echo [3/3] 검사 통과. 기존 앱을 엽니다. 종료하려면 Ctrl+C를 누르세요.
echo 이번에는 첫 화면까지만 확인하세요. 새 조회는 항공사에 접속합니다.
call start-windows.bat
if errorlevel 1 goto fail
popd
exit /b 0
:node_missing
echo Node.js 22 이상 LTS 설치 후 다시 실행하세요. https://nodejs.org/
goto fail
:python_check
echo Node.js 22 이상과 Python 3.11 이상 권장. https://www.python.org/downloads/windows/
:fail
echo 위 오류를 확인하세요. 압축을 모두 풀었는지 확인하세요.
pause
popd
exit /b 1
