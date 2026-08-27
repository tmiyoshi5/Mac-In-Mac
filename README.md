# Mac-In-Mac

Apple の [Virtualization フレームワーク](https://developer.apple.com/documentation/virtualization) を使い、Apple Silicon Mac 上で macOS 仮想マシンを動かすアプリです。

ホスト Mac の中にもう 1 台の Mac デスクトップが立ち上がり、ウィンドウ内で操作できます。アプリを閉じると VM の状態が自動保存され、次回起動時にそのまま復元されます。

## 必要環境

- Apple Silicon Mac (M1 以降)
- macOS 14 (Sonoma) 以降
- Swift 5.10+ (Command Line Tools または Xcode)

## 使い方

### 1. macOS のインストール（初回のみ）

```sh
make run-install
```

最新の macOS リストアイメージ (~13 GB) が自動ダウンロードされ、仮想マシンにインストールされます。所要時間は 30〜60 分程度です。

手元に IPSW ファイルがある場合は直接指定できます。

```sh
.build/release/InstallationTool /path/to/RestoreImage.ipsw
```

VM バンドルは `~/Mac-In-Mac/VM.bundle/` に作成されます。

### 2. 仮想マシンの起動

```sh
make run-app
```

Mac-In-Mac.app が起動し、ウィンドウ内に macOS デスクトップが表示されます。

- ウィンドウをリサイズすると VM のディスプレイ解像度も自動追従します
- アプリを閉じると VM 状態が自動保存され、次回 `make run-app` で復元されます

### 3. VM の削除

```sh
rm -rf ~/Mac-In-Mac/VM.bundle
```

## ファイル共有

ホストとゲスト VM の間で `~/Mac-In-Mac/Shared/` フォルダが共有されます。

- **ホスト → ゲスト**: `~/Mac-In-Mac/Shared/` にファイルを置く
- **ゲスト → ホスト**: ゲストの Finder サイドバーに自動マウントされた共有フォルダにファイルを置く

読み書き双方向で、VM 起動中にリアルタイムで反映されます。

## 設定

プロジェクト直下の `config.json` で VM のスペックを変更できます。再ビルド不要です。

`make run-install` / `make run-app` 実行時に `~/Mac-In-Mac/config.json` へ自動コピーされ、アプリがそちらを読み込みます（既にコピー済みなら上書きしません）。

ディスクサイズを変更したい場合は **`make run-install` の前に** `config.json` を編集してください。

```json
{
  "cpuCount": 4,
  "memoryGB": 4,
  "diskSizeGB": 64,
  "displayWidth": 1920,
  "displayHeight": 1200,
  "displayPPI": 80
}
```

| 項目 | デフォルト | 説明 |
|------|-----------|------|
| `cpuCount` | `4` | VM に割り当てる CPU コア数。`null` にするとホストのコア数の半分を自動割り当て |
| `memoryGB` | `4` | VM のメモリサイズ (GB) |
| `diskSizeGB` | `64` | ディスクイメージのサイズ (GB)。スパースファイルのため、実使用量は書き込んだ分だけ。macOS 自体で約 15 GB 使用 |
| `displayWidth` | `1920` | 初期ディスプレイ幅 (px) |
| `displayHeight` | `1200` | 初期ディスプレイ高さ (px) |
| `displayPPI` | `80` | ディスプレイの PPI |

### 設定の変更手順

1. プロジェクト直下の `config.json` を編集する
2. デプロイ済みの設定を削除する
   ```sh
   rm ~/Mac-In-Mac/config.json
   ```
3. `make run-app`（または `make run-install`）を実行すると、編集後の `config.json` が `~/Mac-In-Mac/` にコピーされ反映される

### 設定変更時の注意

- **CPU・メモリ・ディスプレイ**: 上記手順で VM を再起動すれば即反映されます
- **ディスクサイズ**: 新規インストール (`make run-install`) 時のみ有効です。既存の VM には影響しません
