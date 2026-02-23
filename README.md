# Magic Picture Books

物語を入力すると絵本に変換するiOSアプリです。OpenAI gpt-image-1 を使って、ページごとに絵を自動生成します。

## 機能

- **絵本生成**: 物語テキストを入力すると、自動でページ分割し、各ページの挿絵を AI で生成
- **ライブラリ**: 作成した絵本を一覧表示、いつでも閲覧可能
- **ビューア**: スワイプで読み進められる絵本閲覧画面
- **管理**: 絵本のタイトル編集・削除

## 技術スタック

- **UI**: SwiftUI
- **データ永続化**: SwiftData (iOS 17+)
- **画像生成**: OpenAI API (gpt-image-1)
- **最小対応OS**: iOS 17.0

## セットアップ

### 1. XcodeGen でプロジェクトファイルを生成

```bash
brew install xcodegen
xcodegen generate
```

### 2. Xcode でプロジェクトを開く

```bash
open MagicPictureBooks.xcodeproj
```

### 3. アプリを起動して API キーを設定

アプリの「設定」タブから OpenAI API キーを入力してください。

## プロジェクト構成

```
MagicPictureBooks/
├── App/
│   └── MagicPictureBooksApp.swift    # アプリエントリポイント
├── Models/
│   ├── Book.swift                     # 絵本データモデル
│   └── Page.swift                     # ページデータモデル
├── Services/
│   ├── OpenAIService.swift            # OpenAI API クライアント
│   └── StoryParser.swift              # 物語テキスト分割
├── Views/
│   ├── ContentView.swift              # メインタブビュー
│   ├── HomeView.swift                 # ライブラリ一覧
│   ├── CreateBookView.swift           # 絵本作成画面
│   ├── BookViewerView.swift           # 絵本閲覧画面
│   └── SettingsView.swift             # 設定画面
└── Resources/
    └── Assets.xcassets/               # アセットカタログ
```

## 使い方

1. **設定**: 「設定」タブで OpenAI API キーを入力
2. **作成**: 「つくる」タブでタイトルと物語を入力し、「絵本を生成」をタップ
3. **閲覧**: 「ライブラリ」タブから絵本を選択して閲覧
4. **管理**: ライブラリの絵本を長押しでタイトル編集・削除
