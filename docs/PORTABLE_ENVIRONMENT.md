# Windows Portable 標準模式

本 repo（flutter2026_115_1）為 Windows Portable 免安裝環境的標準模式，其他課程的 Windows 本機環境以此為準。

## 流程

1. `Setup.bat`：首次設定，執行 `scripts/setup.ps1` 建立可攜式 Flutter SDK 環境（免管理員權限）。
2. `Start.bat`：日常啟動，開啟 VS Code 並執行 Flutter Web 範例。
3. `Terminal.bat`：開啟已設定 PATH 的終端機。
4. `cleanup.ps1`：課後清理可攜式環境檔案。

## 統一約定

- 編碼：UTF-8、行尾 LF
- 啟動腳本命名：`Setup.bat` / `Start.bat` / `START_OFFLINE.bat`
- 環境腳本放在 `scripts/`（PowerShell）

## Codespaces 備援

無法使用 Windows 本機環境時，Codespaces 備援見 [CS-Environment-Template](https://github.com/phdchuyuling/CS-Environment-Template)。教學入口見 [CS-Teaching-Portal](https://github.com/phdchuyuling/CS-Teaching-Portal)。
