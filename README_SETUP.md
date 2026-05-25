# セットアップ手順

## 1. Xcodeプロジェクト作成
1. Xcode起動 → New Project → iOS → App
2. Product Name: `QuizApp`
3. Bundle Identifier: 任意（例: `com.yourname.quizapp`）
4. Interface: SwiftUI / Language: Swift

## 2. Firebase SDK追加（Swift Package Manager）
1. File → Add Package Dependencies
2. URL: `https://github.com/firebase/firebase-ios-sdk`
3. 追加するライブラリ: `FirebaseFirestore` のみ選択

## 3. GoogleService-Info.plist配置
1. Firebaseコンソール → プロジェクト設定 → iOSアプリを追加
2. ダウンロードした `GoogleService-Info.plist` をXcodeプロジェクトルートに追加

## 4. ソースファイルをXcodeに追加
`~/Documents/Claude/QuizApp/` 以下のすべての `.swift` ファイルをXcodeプロジェクトにドラッグ＆ドロップ

## 5. コレクション名の確認
`FirestoreService.swift` の以下を実際のコレクション名に変更：
```swift
private let collection = "words"  // ← ここを変更
```

## ファイル構成
- `Models/QuizItem.swift` — データモデル
- `Models/ParsedTOEIC.swift` — TOEIC問題文パーサー
- `Services/FirestoreService.swift` — Firestore読み書き
- `ViewModels/HomeViewModel.swift` — ホーム画面ロジック
- `ViewModels/QuizViewModel.swift` — クイズロジック
- `Views/HomeView.swift` — ホーム画面
- `Views/QuizContainerView.swift` — 画面切替コンテナ
- `Views/TOEICQuizView.swift` — TOEIC問題画面
- `Views/EnglishQuizView.swift` — 英単語記入式画面
- `Views/ResultView.swift` — 解説・正誤画面
- `Views/SessionResultView.swift` — セッション結果画面
- `Views/ProgressHeader.swift` — プログレスバー部品
