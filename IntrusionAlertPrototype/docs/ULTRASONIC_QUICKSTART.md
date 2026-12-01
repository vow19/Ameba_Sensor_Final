# 實作操作：距離校正與真人影像整合

## 接線

先拔 USB。沿用老師 11/26 的課堂接法：VCC → VDD33、GND → GND、Trig → 2、Echo → 1。數字是板上的標示。感測器與開發板分開固定，不要讓背面焊點互相接觸。

本接法沿用你課堂曾使用的 3.3V 供電；仍須確認課堂模組版本及有效量程。不要直接把 VCC 改到 V_USB；若改 5V，必須先處理 Echo 訊號電壓。

## 第一步：不需要 Wi-Fi 的測距

1. Arduino IDE 開啟 `examples/UltrasonicDistanceCheck/UltrasonicDistanceCheck.ino`。
2. 使用你課堂已成功使用的 AMB82-mini 板型與連接埠。不要同時開著另一個 Serial Monitor 佔用連接埠。
3. 上傳會取代板上正在執行的人物辨識程式；原始碼不會被刪除。之後可重新上傳整合版恢復。
4. Serial Monitor 鮑率選 115200，必要時按 RESET 重新看開機標記 `ULTRASONIC_DISTANCE_CHECK_V1`。
5. 感測器正對螢幕表面，以捲尺量探頭前端至螢幕的距離，先試 50 cm。移動感測器後固定，再記錄讀值。

以下只是格式示例，不是實測結果：

```text
DIST_HEADER,uptime_ms,sequence,echo_us,distance_cm,status
DIST,1000,1,2915,50.0,OK
DIST,1280,2,0,,NO_ECHO
```

第 5 欄為距離（cm）。空白表示這次沒有有效距離，不能補成 0。`NO_ECHO` 先檢查探頭方向、遮擋、供電與 GPIO 1／2 是否插對；`OUT_OF_RANGE` 表示換算值超出設定範圍。沒有輸出則先確認鮑率、連接埠、韌體與 USB。

## 第二步：影像與測距整合版

1. 開啟專案根目錄 `IntrusionAlertPrototype.ino`，使用既有的 Realtek AmebaPro2 Core 4.0.9 與 JXF37 相機設定。
2. Wi-Fi 名稱與密碼直接填在 `IntrusionAlertPrototype.ino` 最上方的 `ssid` 與 `pass`。兩個 WiFiCredentials 標頭檔已停用。修改後儲存並重新上傳；交作業前請移除主程式內的真實帳密。
3. 用原專案的建置／上傳流程上傳。開機標記應為 `INTRUSION_DISTANCE_V1`。
4. 此版需先連上設定的 Wi-Fi 才會進入量測主迴圈；若一直停在連線提示，先用第一步獨立版測距。
5. 從 Serial 找到 `WEB URL`，電腦與板子在同一網路後開啟。新增的「超聲波測距」會顯示 cm 與樣本編號。
6. 真人模式：固定攝影機與探頭，讓一人沿規劃路線進出 ROI。SURFACE DIST 是探頭至反射面的讀值，不能直接假設屬於人物。先前螢幕播放只是可選的早期測試方式。
7. `OK` 不代表精度已驗證；將數字與捲尺比較。距離不控制本版警笛／LED；警報仍由原本 ROI 入侵狀態控制。

網頁只顯示輪詢時最近一筆距離，更新頻率會受網路與影像影響。暫停網頁、斷線或資料過期時，距離顯示「—」。影像推論失效與超聲波失效分開呈現，不互相冒充有效資料。

## 保存三組實驗紀錄

20、50、100 cm 各記錄 10 次嘗試，失敗也記下。保存 Serial 文字；整合版會混合其他訊息，可篩選 `DIST,` 開頭的行。入侵歷史 CSV 仍只保存入侵事件，不含測距樣本。

請把距離結果、Serial 畫面及網頁截圖填回 `docs/FINAL_PROGRESS_REPORT.md` 的測試結果。GaHu-Video 是先前螢幕素材；本次以自行拍攝的真人影片為主要成果，詳見 VIDEO_TEST_RESULTS.md。未測到的內容維持待測，不填示範數字。

## 編譯與檔案

- 獨立版只使用 Core 內建的 GPIO、Serial、pulseIn，無外加感測器函式庫。
- 整合版沿用原專案內建 WiFi、Multimedia、NeuralNetwork、FreeRTOS 等 Core 函式庫。
- `UltrasonicReading.h`：接腳、週期、範圍與資料有效性。
- `UltrasonicSensor.h`：實際發出 Trig、讀 Echo、Serial 資料輸出。
- `tests/ultrasonic_tests.cpp` 與 `tests/web_tests.js`：電腦端邏輯測試，不取代硬體測試。
- 助理未自動燒錄；使用者已提供真人實作影片，可確認基本功能顯示。詳細證據及限制見 VIDEO_TEST_RESULTS.md，固定距離精度仍未完成。
