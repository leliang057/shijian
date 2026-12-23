@echo off
chcp 65001 >nul
cd /d "%~dp0"
where py >nul 2>nul
if %errorlevel%==0 (
  py -3 run_server.py
) else (
  python run_server.py
)
if errorlevel 1 (
  echo.
  echo 启动失败。请先安装 Python 3，并确保已加入 PATH。
  pause
)
