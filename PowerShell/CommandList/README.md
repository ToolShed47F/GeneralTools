# PowerShell コマンド一覧

日々の作業で調べたPowerShellのコマンドをまとめたメモです。
特に断りがなければ、Windows 11 標準の Windows PowerShell 5.1 と PowerShell 7 のどちらでも使えます。

## 目次

- [ごみ箱](#ごみ箱)
- [ファイルの削除(rm)](#ファイルの削除rm)
- [ファイル・フォルダの作成](#ファイルフォルダの作成)
- [ターミナル内でテキストを編集する(edit)](#ターミナル内でテキストを編集するedit)
- [URLをEdgeで開く](#urlをedgeで開く)
- [GitHubのREADMEを取得して表示する](#githubのreadmeを取得して表示する)
- [MS-IMEに単語登録する](#ms-imeに単語登録する)
- [実行ポリシーと言語モードの確認](#実行ポリシーと言語モードの確認)
- [PowerShell 7 のインストール](#powershell-7-のインストール)
- [GitHub Copilot CLI](#github-copilot-cli)

---

## ごみ箱

エクスプローラーの「ごみ箱」は仮想フォルダなので、そのままでは `cd` できない。
実体は各ドライブ直下の `$Recycle.Bin` にある。

```powershell
cd 'C:\$Recycle.Bin'        # $ が変数扱いされないようシングルクォートで囲む
Get-ChildItem -Force        # 隠し+システム属性なので -Force が必要
```

中のファイル名は `$RXXXXXX`(本体)と `$IXXXXXX`(元のパスなどの情報)に変わっていて読みにくい。
元の名前で一覧するには Shell の COM を使う。

```powershell
$bin = (New-Object -ComObject Shell.Application).NameSpace(10)   # 10 = ごみ箱
$bin.Items() | ForEach-Object {
    [pscustomobject]@{
        Name         = $_.Name
        OriginalPath = $bin.GetDetailsOf($_, 1)   # 元の場所
        DeletedAt    = $bin.GetDetailsOf($_, 2)   # 削除日時
        Path         = $_.Path                    # 実体のパス
    }
}
```

## ファイルの削除(rm)

`rm`(`Remove-Item`)で消したファイルは**ごみ箱に入らず、その場で削除される**。Git Bash の `rm` も同じ。

ごみ箱に送りたいときはこう書く。

```powershell
Add-Type -AssemblyName Microsoft.VisualBasic
[Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile(
    'C:\path\to\file.txt',
    'OnlyErrorDialogs',
    'SendToRecycleBin'
)
# フォルダは DeleteDirectory を同じ引数で使う
```

## ファイル・フォルダの作成

```powershell
New-Item memo.txt                        # 空のファイルを作る(別名: ni)
New-Item memo.txt -Value "最初の内容"     # 内容を入れて作る
New-Item -ItemType Directory work        # フォルダを作る
New-Item C:\temp\a\b\memo.txt -Force     # 途中のフォルダもまとめて作る
```

```powershell
Set-Content memo.txt "内容"       # なければ作る。あれば上書き
Add-Content memo.txt "追記"       # なければ作る。あれば末尾に追記
"内容" > memo.txt                 # Set-Content とほぼ同じ
```

```powershell
# なければ空で作り、あれば何もしない(Linux の touch 相当)
if (-not (Test-Path memo.txt)) { New-Item memo.txt }
```

- `New-Item` は同名のファイルがあるとエラーで止まる。ただし `-Force` を付けると**既存ファイルが空になる**。
- 5.1 で日本語を書くときは `-Encoding UTF8` を付ける(7 は最初から UTF-8)。

## ターミナル内でテキストを編集する(edit)

Windows 11 には、ターミナル内で動くエディタ `edit` が標準で入っている。

```powershell
edit memo.txt      # ファイルを開く(なければ保存時に作成)
edit               # 名前なしの新規ファイルで起動
```

- メニューは `Alt`、保存は `Ctrl+S`、終了は `Ctrl+Q`。
- 名前なしで起動した場合、保存時に「名前を付けて保存」が出る。最初に表示されるのは起動時のカレントディレクトリ。

エディタを開かずに書き換えるなら:

```powershell
(Get-Content memo.txt) -replace '古い','新しい' | Set-Content memo.txt
```

## URLをEdgeで開く

```powershell
Start-Process msedge "https://www.example.com"
Start-Process msedge "--new-window https://www.example.com"           # 新しいウィンドウ
Start-Process msedge "--inprivate https://www.example.com"            # InPrivate
Start-Process msedge "https://a.example.com https://b.example.com"    # 複数タブ
Start-Process "microsoft-edge:https://www.example.com"                # 既定ブラウザに関係なくEdge
Start-Process "https://www.example.com"                               # 既定のブラウザで開く
```

## GitHubのREADMEを取得して表示する

```powershell
# raw の URL: https://raw.githubusercontent.com/<所有者>/<リポジトリ>/<ブランチ>/<パス>
Invoke-RestMethod https://raw.githubusercontent.com/ToolShed47F/GeneralTools/main/README.md

# ブランチ名やファイル名がわからないとき(既定ブランチの README を自動で探す)
Invoke-RestMethod https://api.github.com/repos/ToolShed47F/GeneralTools/readme -Headers @{ Accept = 'application/vnd.github.raw' }
```

- 非公開リポジトリは上の方法では取れない。GitHub CLI にログイン済みなら `gh repo view <所有者>/<リポジトリ>` で表示できる。
- PowerShell 7 なら `| Show-Markdown` を付けると見出しなどに色が付く。

## MS-IMEに単語登録する

標準のコマンドはないので、自作スクリプト [ImeWord.ps1](../../IME/ImeWord/) を使う。

```powershell
. .\ImeWord.ps1
Add-ImeWord くろーど Claude
Add-ImeWord めあど example@example.com 短縮よみ
```

## 実行ポリシーと言語モードの確認

自作スクリプトが動く環境かを確認する。

```powershell
Get-ExecutionPolicy -List
$ExecutionContext.SessionState.LanguageMode
```

- `MachinePolicy` / `UserPolicy` が `Undefined` 以外なら、グループポリシーで実行ポリシーが固定されている。
- 言語モードが `ConstrainedLanguage` なら `Add-Type` などが使えない(AppLocker / WDAC による制限)。

設定を変えずに、その画面だけスクリプトの実行を許可する:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
powershell.exe -ExecutionPolicy Bypass -NoExit -Command ". 'C:\path\to\script.ps1'"
```

## PowerShell 7 のインストール

Windows 11 に最初から入っているのは Windows PowerShell 5.1(`powershell.exe`)だけ。PowerShell 7(`pwsh.exe`)は別途インストールする。5.1 と 7 は同時に使える。

```powershell
winget install --id Microsoft.PowerShell --source winget   # MSI 版
winget install --id 9MZ1SNWT0N5D --source msstore           # MSIX 版(Store)
(Get-Command pwsh -All).Source                              # どちらが入っているか確認
```

- MSIX 版はアプリが隔離されるため、SYSTEM アカウントでの実行や DISM 系コマンドなど管理作業に制限がある。管理作業には MSI 版を使う。
- 普段使いは 7 が便利(標準で UTF-8、入力候補の表示、`&&` / `??` などの書き方、速い)。
- 配布するスクリプトや古い管理用モジュールは 5.1 でも動くようにしておくと無難。

## GitHub Copilot CLI

Claude Code のようにターミナルで起動して使える Copilot。

```powershell
npm install -g @github/copilot   # Node.js 22 以上が必要
copilot                          # 起動(初回は GitHub ログイン)
```

古い `gh copilot suggest` / `gh copilot explain` は GitHub CLI の拡張機能で、コマンドの提案や説明だけをするもの。
