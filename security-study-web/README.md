# 情報処理安全確保支援士 学習Webアプリ

このフォルダは、情報処理安全確保支援士の学習用Webアプリです。

## 機能
- 4択問題の演習（10・20・50問）
- 分野別の絞り込み
- ランダム出題（10・20・50問）
- 間違えた問題だけ復習\n- お気に入り登録・お気に入り問題からの出題\n- 100分の試験タイマー（一時停止・再開に対応）
- 回答直後の正解・解説表示
- 正答率・学習履歴の表示
- スマートフォン対応

## ファイル
- `index.html`：アプリ本体
- `data/questions.json`：問題データ（GitHubで管理）

## GitHub Pagesで公開する方法
1. GitHubでこのリポジトリ `noelmosuki/QuizApp` を開く
2. Settings → Pages を開く
3. Build and deployment の Source を **GitHub Actions** にする
4. main ブランチにこのフォルダの変更を push すると、`.github/workflows/deploy-security-study.yml` が公開処理を行う
5. Actions タブで完了を確認する。公開URLは通常 `https://noelmosuki.github.io/QuizApp/` です

※リポジトリの公開設定やGitHubプランによってPagesを利用できる条件が異なる場合があります。公開できない場合は、リポジトリのVisibilityとPages設定を確認してください。

## データとプライバシー
- 問題データはGitHubの `security-study-web/data/questions.json` にあります。
- 回答履歴・間違いリスト・お気に入りは利用中のブラウザのlocalStorageに保存します。
- 学習履歴はGitHubや外部サーバーには送信しません。別の端末・ブラウザとは同期されません。
- ブラウザのデータを消去すると、保存された学習履歴も消える場合があります。

## 問題の出典について
現在収録している50問は、会話内で作成した**学習用の再構成問題**です。IPA公式過去問の原文・公式解答を転載したものではありません。公式過去問を追加する場合は、IPAの公開資料を確認し、出典・年度・問題番号・正答を照合して登録してください。

IPA公式過去問題：https://www.ipa.go.jp/shiken/mondai-kaiotu/index.html
