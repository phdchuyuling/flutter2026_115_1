# Flutter 網頁課程：Windows 可攜式開發環境

**本課程只做網頁版。**學生下載並解壓專案 ZIP 後，先執行 `Setup.bat`，再執行 `Start-VSCode.bat`；需自行安裝 Chrome 或 Edge。

這個儲存庫包含 BMI 範例與 Windows x64 的環境建置腳本。工具會下載到專案**同一層**的 `PortableDev-tools` 資料夾，不會上傳到 GitHub；將整個資料夾連同專案移到另一台相容的 Windows 電腦即可使用。VS Code 的設定與擴充功能也存放於該工具資料夾。

## BMI 靜態網頁

專案根目錄的 `index.html` 是可攜式 BMI 計算器，使用原生 HTML、CSS 與 JavaScript，不需安裝套件或啟動伺服器。可直接開啟 `index.html`，也可將儲存庫發布到 GitHub Pages。`styles.css` 管理頁面樣式、`app.js` 管理計算與互動；官方校徽位於 `images/hdut-logo.png`。

成人 BMI 分類依[衛生福利部國民健康署成人健康體位標準](https://www.hpa.gov.tw/Pages/Detail.aspx?nodeid=542&pid=9737)：BMI < 18.5 為體重過輕、18.5 至未滿 24 為健康體重、24 至未滿 27 為體重過重、27 以上為肥胖。校徽取自[宏國德霖科技大學官方網站](https://www.hdut.edu.tw/)。

原有 Flutter 網頁範例仍保留在 `lib/main.dart` 與 `web/index.html`，可依原課程方式執行 Flutter 專案。

## 需求

- Windows 10 或 11，x64；約 15 GB 可用空間，首次下載需要網路。
- 電腦須另行安裝 Chrome 或 Edge。此環境以 Flutter 網頁開發為目標，不包含 Android SDK、模擬器或 Windows 桌面編譯工具。
- GitHub 帳號；提交作業需要登入 GitHub。工具下載與使用須遵守各工具的授權條款。

## 第一次建置

1. 在 GitHub 本專案頁面選擇 **Code → Download ZIP**，解壓縮到例如 `C:\PortableDev`。建議使用不含空格或中文的短路徑。
2. 打開解壓後的專案資料夾，雙擊 `Setup.bat`，等待所有步驟完成。此步驟會下載 VS Code、Flutter SDK、Python、Git 和 VS Code 擴充功能，並執行 `flutter pub get`。失敗時請查看視窗中的錯誤，排除網路或空間問題後重新執行。
3. 雙擊 `Start-VSCode.bat`。在 VS Code 選擇 **Terminal → New Terminal**，執行：

   ```powershell
   flutter run -d chrome
   ```

   若使用 Edge，改成 `flutter run -d edge`。也可在終端機執行 `python --version`、`git --version` 與 `flutter doctor`；`flutter doctor` 對 Android 或 Visual Studio 的提示不影響網頁開發。

## 學生 clone、修改與繳交

1. 登入 GitHub，從本儲存庫按 **Fork**，建立自己的副本。
2. 在上述解壓後的專案資料夾雙擊 `Terminal.bat`。在開啟的視窗執行以下命令，將 `你的帳號` 換成自己的 GitHub 使用者名稱：

   ```bat
   cd ..
   git clone https://github.com/你的帳號/flutter2026_115_1.git
   ```

   請確保 clone 後的 `flutter2026_115_1` 和 `PortableDev-tools` 在同一層。如果該資料夾名稱已存在，請在 `git clone` 命令最後加上另一個資料夾名稱。
3. 進入新 clone 的資料夾，雙擊其中的 `Start-VSCode.bat`。若工具資料夾尚不存在，先執行該專案內的 `Setup.bat`。
4. 修改程式並執行測試；在 VS Code 終端機依序執行：

   ```powershell
   git config user.name "你的名字"
   git config user.email "你的 GitHub 信箱"
   git add .
   git commit -m "完成課程作業"
   git push origin main
   ```

   GitHub 可能要求透過瀏覽器完成登入。推送後，在自己 fork 的 GitHub 頁面選擇 **Contribute → Open pull request**，將修改送回老師的儲存庫；若課程要求截圖或執行結果，也請依老師指定方式提供。

## 工具與搬移

`PortableDev-tools` 包含可攜式 VS Code、Flutter 3.50.1、Git for Windows 2.56.1.2 與 python-build-standalone 3.13.18（以 `python -m pip` 使用 pip）；VS Code 與擴充功能於首次建置時下載當時的穩定版本。工具壓縮檔會檢查 SHA-256，擴充功能由 VS Code 市集安裝。建置可能需要數十分鐘，時間依網路速度而定。

請保持專案資料夾與 `PortableDev-tools` 同一層。搬移後從專案重新執行 `Start-VSCode.bat`，並在終端機執行 `flutter pub get` 更新套件路徑；此步驟可能需要網路。請勿把工具、`.dart_tool`、建置產物、帳號憑證或個人資料提交至 GitHub。
