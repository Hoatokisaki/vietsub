@echo off
chcp 65001 >nul
title Cap nhat nhanh luaVietsup 2.8.1 -> 2.8.2
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; irm https://raw.githubusercontent.com/Hoatokisaki/vietsub/main/fix281.ps1 | iex"
if errorlevel 1 pause
