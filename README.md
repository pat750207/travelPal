# TravelPal

**你的旅行小幫手** — 出門前檢查、打包清單、行程規劃與預算管理，一個 App 搞定。

---

## 功能截圖

| 檢查清單 | 預算管理 |
|---------|---------|
| <img src="Screenshots/screenshot-checklist.png" width="280"> | <img src="Screenshots/screenshot-budget.png" width="280"> |

| 行程規劃 | 打包清單 |
|---------|---------|
| <img src="Screenshots/screenshot-itinerary.png" width="280"> | <img src="Screenshots/screenshot-packing.png" width="280"> |

> **請將四張 App 功能截圖放入 `Screenshots/` 資料夾，並命名為：**
> - `screenshot-checklist.png` — 檢查清單分頁  
> - `screenshot-budget.png` — 預算分頁  
> - `screenshot-itinerary.png` — 行程分頁  
> - `screenshot-packing.png` — 打包清單分頁  

---

## 關於 TravelPal

TravelPal 是一支 iOS 旅行規劃 App，從行前準備到花費追蹤都集中在一起，讓你在手機上就能完成「檢查清單 → 打包 → 行程 → 預算」的完整流程。

### 主要功能

- **檢查清單 (Checklist)** — 建立行前待辦，用進度環掌握完成度，不怕漏事。
- **打包清單 (Packing)** — 列出要帶的物品、勾選完成，同樣有進度顯示。
- **行程 (Itinerary)** — 依日期與時間排行程，總天數與預估花費一目了然。
- **預算 (Budget)** — 依類別記錄支出、查看總額，支援多種幣別（含 TWD）。

資料皆儲存於本機，並提供設定中的「清除資料」與「登出」，方便管理。

---

## 技術說明

- **平台**：iOS（Swift、UIKit）
- **架構**：MVVM，本地資料由 `TravelDataManager` 統一管理
- **最低需求**：請依專案設定之 iOS 版本為準

---

## 如何執行

1. 使用 Xcode 開啟專案根目錄中的 `.xcodeproj` 或 `.xcworkspace`。
2. 選擇目標裝置或模擬器，按下 Run（⌘R）建置並執行。

---

## 作者

**Pat Chang**

---

*TravelPal — Your travel companion.*
