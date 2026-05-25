# QuizApp 仕様書

最終更新：2026-05-25

---

## 概要

英語学習クイズアプリ。Firebase Firestore をバックエンドに、英単語（記述式）と TOEIC（4択）の2カテゴリに対応。セッション形式で出題し、正誤をFirestoreへ記録して学習進捗を管理する。

---

## 技術スタック

| 項目 | 内容 |
|------|------|
| プラットフォーム | iOS（SwiftUI） |
| バックエンド | Firebase Firestore |
| アーキテクチャ | MVVM |
| 並行処理 | Swift Concurrency（async/await, Task） |
| エントリポイント | `QuizAppApp.swift`（`FirebaseApp.configure()` → `HomeView`） |

---

## データモデル

### Firestoreコレクション：`words`

| フィールド | 型 | 説明 |
|-----------|-----|------|
| `word` | String | 出題される単語・問題文 |
| `meaning` | String | 正解（日本語訳など） |
| `explanation` | String? | 解説（TOEICのみ使用） |
| `category` | String | `"TOEIC"` または `"英語"` |
| `correct` | Int | 正解回数（3回で習得済み扱い） |
| `wrongCount` | Int | 不正解回数 |
| `asked` | Bool | 一度でも出題されたか |
| `learned` | Bool | 習得済みフラグ（出題対象外） |
| `rowNumber` | Int | 登録順 |

### QuizCategory（enum）

```
.toeic  → rawValue: "TOEIC"
.english → rawValue: "英語"
```

---

## 画面構成とフロー

```
HomeView
  └─ QuizContainerView
       ├─ ProgressView（読み込み中）
       ├─ BonusMinigameView（みかん演出）  ← ボーナストリガー時
       ├─ TOEICQuizView / EnglishQuizView  ← 出題中
       ├─ ResultView                       ← 正誤結果
       └─ SessionResultView               ← セッション終了
```

---

## 各画面仕様

### HomeView

- カテゴリ切替セグメント（TOEIC / 英単語）
- 統計表示：残り問題数・習得済み数（Firestore から取得）
- モード選択ボタン3種 → `QuizContainerView` へ遷移
- `QuizViewModel` は `@StateObject` として HomeView に保持（セッション間で共有）

### QuizContainerView

- `QuizViewModel` の状態に応じて表示を切り替える
- 表示されるたびに `.task` で `vm.start()` を呼び出し → 必ず新セッション開始（モード切替時のバグ防止）
- ナビゲーションバー非表示・左上に × ボタン（dismiss）

**状態遷移（優先順）**

| 条件 | 表示 |
|------|------|
| `vm.isFinished == true` | SessionResultView |
| `vm.showBonusMinigame == true` | BonusMinigameView |
| `vm.currentItem != nil && vm.showResult == true` | ResultView |
| `vm.currentItem != nil && vm.showResult == false` | TOEICQuizView または EnglishQuizView |
| それ以外 | ProgressView |

---

### TOEICQuizView

- 上部：BonusBanner（ボーナス問題時のみ）
- プログレスヘッダー（問題番号 / 合計）
- スクロール可能な問題文エリア（本文 + 設問）
- 下部固定：A〜D の選択肢ボタン（`ChoiceButton`）
- 問題文は `parseTOEIC()` でパース：本文・設問・選択肢に分割

**TOEIC正誤判定**：入力を `uppercased()` 同士で比較

### EnglishQuizView

- 上部：BonusBanner（ボーナス問題時のみ）
- プログレスヘッダー
- 中央：単語を大きく表示（フォントサイズ42、`minimumScaleFactor: 0.3`、`lineLimit: 1`で見切れ防止）
- 下部：日本語テキスト入力フィールド + 「答える」ボタン
- キーボード自動フォーカス（`.onAppear`）
- Returnキー / ボタンで送信

**英語正誤判定**：前後空白をトリムして完全一致

---

### ResultView（正誤結果画面）

- ボーナス問題の場合：上部に BonusBanner 表示
- 正誤バナー（緑 / 赤）
  - 通常：「正解！」または「不正解」
  - ボーナス正解：「ボーナス: スコア +2 獲得！」＋ `+2` バッジ
  - ボーナス不正解：「ボーナス: ミスカウント ×2」
- 正解表示カード + 解説（TOEIC のみ）
- **正解時ファンファーレ演出**（`FanfareOverlay`）
  - 紙吹雪 28枚がランダムに落下（黄・橙・緑・青・ピンク・紫）
  - 「⭐ 経験値 UP！」カプセルが中央から浮き上がりフェードアウト
  - ボーナス正解時は「⭐ 経験値 × 2 UP！」オレンジ表示
- ボタン
  - 「次の問題へ」（常に表示）
  - 「覚えた・今後出題しない」（通常問題のみ表示、ボーナス時は非表示）

---

### BonusMinigameView（みかん演出）

ボーナス問題トリガー時に全画面表示されるインタラクティブ演出。

**フロー**

1. 黒半透明オーバーレイ上に「みかんをタップ！」テキストが表示
2. みかん（🍊）が左端から飛んでくる
   - 水平：左外→右外へ 2.2秒で一定速度
   - 垂直：放物線（easeInOut）で上下に弧を描く
   - 回転：2.2秒で3回転（スピン）
3. **タップした場合（キャッチ）**
   - みかんが右壁へ激突（0.12秒でズーム移動）
   - スケールが 1.6 → 0.9 にバウンス
   - オレンジのフラッシュ（0.18秒）
   - 「🍊 BONUS TIME!」テキストが spring アニメーションで登場
   - 0.9秒後 → `onCatch()` → ボーナス問題へ
4. **タップしなかった場合（素通り）**
   - 2.2秒後に `onMiss()` → 通常の次問題へ

---

### SessionResultView（セッション終了）

- スコア表示：`正解数 / 合計問題数`
- 正解率：`min(1.0, 正解/合計) × 100%`（ボーナス正解による超過をキャップ）
- 星評価（1〜5）
  - ★5：90%以上
  - ★4：70%以上
  - ★3：50%以上
  - ★2：30%以上
  - ★1：30%未満
- ボタン：「もう一度」（同モード再スタート） / 「ホームへ戻る」

---

## QuizViewModel ロジック

### セッション管理

| プロパティ | 型 | 説明 |
|-----------|-----|------|
| `currentItem` | QuizItem? | 現在の問題 |
| `currentIndex` | Int | 通常問題のインデックス |
| `totalCount` | Int | セッション合計問題数（ボーナス受諾時+1） |
| `correctCount` | Int | セッション正解数 |
| `isFinished` | Bool | セッション終了フラグ |
| `showResult` | Bool | 結果画面表示フラグ |
| `lastResult` | Bool? | 直前の正誤 |

### ボーナス管理

| プロパティ | 型 | 説明 |
|-----------|-----|------|
| `showBonusMinigame` | Bool | みかん演出表示フラグ |
| `isBonusQuestion` | Bool | 現在ボーナス問題中か |
| `correctStreak`（private） | Int | 連続正解カウント |
| `bonusPool`（private） | [QuizItem] | ボーナス用予備問題（最大5問） |

### start()

1. Firestore から対象カテゴリの未習得問題を取得
2. モードに応じてソート
   - 通常：未出題優先 → 出題済み
   - 復習：wrongCount 降順（1以上のみ）
   - ランダム：shuffle
3. 先頭10問 → `items`（通常セッション）
4. 11〜15問目（最大5問）→ `bonusPool`
5. 全状態をリセットして開始

### submitAnswer()

- 正誤判定後、即座に UI 状態を更新（同期）
- Firestore 記録は非同期（Task）
- **ボーナス正解**：`correctCount += 2`、Firestore は通常通り1回
- **ボーナス不正解**：`recordWrong` を2回呼び出し（wrongCount +2）
- 通常不正解：連続正解カウントをリセット

### next()

1. ボーナス問題終了後：`isBonusQuestion = false`、通常インデックスへ戻る
2. 通常問題：`currentIndex += 1`
3. **ボーナストリガー条件**：`correctStreak >= 3 && !bonusPool.isEmpty && currentIndex < items.count`
   - 条件成立 → `showBonusMinigame = true`、streakリセット
4. 終了チェック：`currentIndex >= items.count` → `isFinished = true`

### acceptBonus() / declineBonus()

| 操作 | 処理 |
|------|------|
| acceptBonus | `showBonusMinigame = false`、`isBonusQuestion = true`、`totalCount += 1`、bonusPool から1問取得 |
| declineBonus | `showBonusMinigame = false`、通常の次問題または終了 |

---

## Firestoreサービス

| メソッド | 処理 |
|---------|------|
| `fetchItems(category:)` | `learned == false` の問題を取得 |
| `fetchStats(category:)` | 全件数・習得済み件数を並列取得 |
| `recordCorrect(item:)` | `correct += 1`、`asked = true`。`correct >= 3` で `learned = true` |
| `recordWrong(item:)` | `wrongCount += 1`、`asked = true` |
| `markLearned(item:)` | `learned = true` |

---

## ProgressHeader

- 「問題 N / 合計」テキスト
- 青いプログレスバー（`easeInOut` アニメーション）
- ボーナス問題時は通常インデックスのまま表示（BonusBanner で区別）

---

## ファイル一覧

```
QuizApp/
├── QuizAppApp.swift               # エントリポイント
├── Models/
│   ├── QuizItem.swift             # データモデル + QuizCategory enum
│   └── ParsedTOEIC.swift          # TOEIC問題文パーサ
├── Services/
│   └── FirestoreService.swift     # Firestore CRUD
├── ViewModels/
│   ├── HomeViewModel.swift        # 統計取得
│   └── QuizViewModel.swift        # セッション管理・ボーナスロジック
└── Views/
    ├── HomeView.swift             # ホーム・モード選択
    ├── QuizContainerView.swift    # 状態ルーター
    ├── ProgressHeader.swift       # プログレスバー
    ├── TOEICQuizView.swift        # TOEIC出題UI（ChoiceButton含む）
    ├── EnglishQuizView.swift      # 英単語出題UI
    ├── BonusChallengeView.swift   # BonusMinigameView + BonusBanner
    ├── ResultView.swift           # 正誤結果 + ファンファーレ
    └── SessionResultView.swift    # セッション終了・星評価
```
