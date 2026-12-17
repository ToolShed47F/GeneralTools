# PowerShell コマンド一覧

日々の作業で調べたPowerShellのコマンドをまとめたメモです。
特に断りがなければ、Windows 11 標準の Windows PowerShell 5.1 と PowerShell 7 のどちらでも使えます。

## 目次

- [大文字と小文字の区別](#大文字と小文字の区別)
- [コマンドを調べる(Get-Command / Get-Help)](#コマンドを調べるget-command--get-help)
- [ごみ箱](#ごみ箱)
- [別のドライブに移動する](#別のドライブに移動する)
- [コマンドを続けて実行する(cd してから ls)](#コマンドを続けて実行するcd-してから-ls)
- [ファイルの削除(rm)](#ファイルの削除rm)
- [ファイル・フォルダの作成](#ファイルフォルダの作成)
- [ファイル・フォルダの名前を変える(Rename-Item)](#ファイルフォルダの名前を変えるrename-item)
- [ターミナル内でテキストを編集する(edit)](#ターミナル内でテキストを編集するedit)
- [URLをEdgeで開く](#urlをedgeで開く)
- [スクリーンショットを好きなフォルダに保存する](#スクリーンショットを好きなフォルダに保存する)
- [エクスプローラーのアドレスバーで入力を補完する](#エクスプローラーのアドレスバーで入力を補完する)
- [Markdown を画像付きで表示する](#markdown-を画像付きで表示する)
- [GitHubのREADMEを取得して表示する](#githubのreadmeを取得して表示する)
- [検索結果のURLとWebページの中身を取得する](#検索結果のurlとwebページの中身を取得する)
- [MS-IMEに単語登録する](#ms-imeに単語登録する)
- [キーの割り当てを変更する](#キーの割り当てを変更する)
- [マウスの左右ボタンを入れ替える](#マウスの左右ボタンを入れ替える)
- [実行ポリシーと言語モードの確認](#実行ポリシーと言語モードの確認)
- [プロファイル](#プロファイル)
- [自作コマンドをその場で登録する(Add-MyCommand)](#自作コマンドをその場で登録するadd-mycommand)
- [PowerShell 7 のインストール](#powershell-7-のインストール)
- [Git の変更履歴を見る](#git-の変更履歴を見る)
- [GitHub Copilot CLI](#github-copilot-cli)
- [プロキシを使っているか確認する](#プロキシを使っているか確認する)
- [テスト用のユーザーを作る・消す](#テスト用のユーザーを作る消す)
- [共有フォルダにゲストでつなぐ(テスト用)](#共有フォルダにゲストでつなぐテスト用)

---

## 大文字と小文字の区別

PowerShell は基本的に大文字と小文字を区別しないので、全部小文字で打ってよい(5.1 で動作確認済み)。

```powershell
get-childitem -path c:\windows      # Get-ChildItem -Path C:\Windows と同じ
$abc                                 # $Abc と同じ変数
'ABC' -eq 'abc'                      # True(比較も区別しない)
```

区別したいときや、区別されてしまうところ:

```powershell
'ABC' -ceq 'abc'                     # False(c を付けた -ceq / -cmatch / -creplace は区別する)
'ABC'.Replace('a', 'x')              # ABC のまま(.Replace() などのメソッドは区別する)
'ABC' -replace 'a', 'x'              # xBC(-replace は区別しない)
```

- Windows のファイル名やパスも区別しない。Linux / macOS の PowerShell 7 ではパスは区別される。
## コマンドを調べる(Get-Command / Get-Help)

```powershell
Get-Command *rename*             # 名前に rename が入るコマンドを探す(別名: gcm)
Get-Command -Verb Remove         # 動詞で探す(Remove-○○)
Get-Command -Noun Item           # 名詞で探す(○○-Item)
Get-Help Rename-Item             # 使い方を見る(help Rename-Item でもよい)
Get-Help Rename-Item -Examples   # 使用例だけ見る
Get-Help Rename-Item -Online     # 公式の説明をブラウザで開く
Get-Alias ren                    # 省略形の正体を調べる(ren → Rename-Item)
```

- 最初は `Get-Help` の説明が短い。管理者として `Update-Help` を一度実行すると詳しい説明が入る。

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

## 別のドライブに移動する

```powershell
cd Z:\       # Z ドライブの一番上(ルート)に移動
Z:           # cd を付けずにドライブ名だけでも移動できる
cd Z:        # \ を付けないと、この画面で前に Z ドライブにいた場所に戻る
Get-PSDrive -PSProvider FileSystem   # 使えるドライブの一覧
```

- 「ドライブが見つかりません」と出るときは、`Get-PSDrive` の一覧に Z があるか確認する。
- エクスプローラーで割り当てたネットワークドライブは、管理者として実行した PowerShell からは見えない(未検証の補足: 管理者側でも使うなら、その画面で割り当て直す)。

```powershell
New-PSDrive -Name Z -PSProvider FileSystem -Root \\サーバー名\共有名 -Persist   # ネットワークドライブを割り当てる(未検証)
```

## コマンドを続けて実行する(cd してから ls)

1行に複数のコマンドを書くときは `;` で区切る。

```powershell
cd Z:\; ls          # 移動してからファイル一覧(5.1 / 7)
cd Z:\ && ls        # 移動に成功したときだけ ls する(PowerShell 7 のみ)
ls Z:\              # 移動せずに一覧だけ見るなら、ls に場所を渡す
```

- `;` は前のコマンドが失敗しても次を実行する。`cd` に失敗すると、今いる場所の一覧が出てしまうので注意。
- 5.1 には `&&` がない(書くとエラーになる)。

毎回使うなら [Add-MyCommand](#自作コマンドをその場で登録するadd-mycommand) で1つのコマンドにしておく(5.1 で動作確認済み)。

```powershell
Add-MyCommand cdl {
    param([string]$Path = $HOME)
    Set-Location $Path -ErrorAction Stop   # 移動に失敗したらここで止まり、ls しない
    Get-ChildItem
}
cdl Z:\
cdl          # 場所を省略するとホームフォルダ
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

## ファイル・フォルダの名前を変える(Rename-Item)

```powershell
Rename-Item -Path old.txt -NewName new.txt   # 基本の形
ren old.txt new.txt                          # 省略形(別名: ren / rni)
Rename-Item C:\work\旧フォルダ 新フォルダ       # フォルダも同じ
```

まとめて名前を変える:

```powershell
Get-ChildItem *.txt | Rename-Item -NewName { $_.Name -replace '\.txt$','.md' }   # 拡張子を変える
Get-ChildItem *.jpg | Rename-Item -NewName { "2026_" + $_.Name }                 # 先頭に文字を付ける
```

- `-NewName` にはパスではなく新しい名前だけを書く。別の場所に移すなら `Move-Item` を使う。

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

Chrome で開くときは msedge を chrome に変える。ファイルも開ける。

```powershell
Start-Process chrome "https://www.example.com"
Start-Process chrome "--new-window https://www.example.com"            # 新しいウィンドウ
Start-Process chrome "--incognito https://www.example.com"             # シークレットウィンドウ
Start-Process chrome ([uri](Resolve-Path .\手順書.html).Path).AbsoluteUri   # ファイルを開く(file:/// の URL にして渡す)
```

- `Start-Process chrome` は Chrome がインストールされていれば動く(PATH に入っていなくても、Windows に登録された場所から探す)。`chrome` とだけ打っても動かない。
- ファイルは `[uri]` で `file:///...` の URL にしてから渡すと、日本語や空白を含むパスでも、今いるフォルダがどこでも確実に開ける(確認済み)。パスをそのまま渡すと開かないことがある。

## スクリーンショットを好きなフォルダに保存する

`Win + Shift + S` で切り取った画像はクリップボードに入っているので、PowerShell から好きな場所に保存できる。保存先を毎回選ばなくてよい。

[Add-MyCommand](#自作コマンドをその場で登録するadd-mycommand) で登録しておく(5.1 / 7 で動作確認済み):

```powershell
Add-MyCommand snap {
    param([Parameter(Mandatory)][string]$Name)
    Add-Type -AssemblyName System.Windows.Forms, System.Drawing
    $img = [Windows.Forms.Clipboard]::GetImage()
    if (-not $img) { Write-Warning 'クリップボードに画像がありません。先に Win+Shift+S で切り取ってください。'; return }
    if (-not (Test-Path images)) { New-Item -ItemType Directory images | Out-Null }
    if ($Name -notmatch '\.png$') { $Name += '.png' }
    $path = Join-Path (Resolve-Path images) $Name
    if (Test-Path $path) { Write-Warning "$Name はもうあります。別の名前にしてください。"; return }
    $img.Save($path, [Drawing.Imaging.ImageFormat]::Png)
    "![$($Name -replace '\.png$','')](images/$Name)"
}
```

使い方:

```powershell
cd 手順書のフォルダ
# Win + Shift + S で切り取ってから
snap 04-settings      # .\images\04-settings.png に保存
```

- 今いるフォルダの下の `images` に保存する(なければ作る)。
- 保存すると、Markdown にそのまま貼れる `![04-settings](images/04-settings.png)` が表示される。
- 同じ名前のファイルがあるときは上書きせずに止まる。
- 切り取りツールの自動保存先(`ピクチャ\スクリーンショット`)も変えられるが、手順書ごとにフォルダが違うなら snap のほうが楽。

## エクスプローラーのアドレスバーで入力を補完する

アドレスバーやファイルを開く・保存する画面のパス入力では、途中まで打つと候補の一覧が出る(初期設定でオン)。
候補の一番上を入力欄にも自動で埋めるようにする(未検証):

```powershell
$k = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\AutoComplete'
if (-not (Test-Path $k)) { New-Item $k -Force | Out-Null }
Set-ItemProperty $k -Name 'Append Completion' -Value 'yes'   # 入力欄に候補を自動で埋める
Set-ItemProperty $k -Name 'AutoSuggest' -Value 'yes'         # 候補の一覧を出す
# エクスプローラーを開き直すと反映される(未検証)
```

- 元に戻すときは `'Append Completion'` を `'no'` にする。
- 保存する画面では、「ファイル名」の欄にフォルダのパスごと書いて Enter を押すと、その場所に保存できる(例: `$HOME` の代わりに `%USERPROFILE%\Desktop\memo.png`)。

## Markdown を画像付きで表示する

Windows 11 に最初から入っているソフトでは、Markdown を画像付きで表示できない(メモ帳は見出しや太字は表示するが、画像は出ない。2026年12月、メモ帳 11.2609 で確認)。

PowerShell 7 の `ConvertFrom-Markdown` で HTML にして Edge で開けば、画像付きで見られる。[Add-MyCommand](#自作コマンドをその場で登録するadd-mycommand) で登録しておく(PowerShell 7 のみ。表示されることを確認済み):

```powershell
Add-MyCommand mdview {
    param([Parameter(Mandatory)][string]$Path)
    $md   = Resolve-Path $Path
    $base = ([uri]((Split-Path $md) + '\')).AbsoluteUri
    $body = (ConvertFrom-Markdown -Path $md).Html
    $html = @"
<!doctype html><html><head><meta charset="utf-8"><base href="$base"><title>$(Split-Path $md -Leaf)</title>
<style>body{font-family:'Yu Gothic UI',sans-serif;max-width:860px;margin:2em auto;padding:0 1em;line-height:1.7}
img{max-width:100%;border:1px solid #ccc}code,pre{background:#f4f4f4}pre{padding:.8em;overflow:auto}
blockquote{border-left:4px solid #e0a000;margin:0;padding:.2em 1em;background:#fff8e0}</style></head><body>
$body
</body></html>
"@
    $out = Join-Path $env:TEMP 'mdview.html'
    Set-Content $out $html -Encoding utf8
    Start-Process msedge $out
}
```

使い方:

```powershell
mdview .\手順書.md
```

- HTML は一時フォルダ(`$env:TEMP\mdview.html`)に作るので、手順書のフォルダは汚れない。毎回上書きされる。
- `<base href>` で手順書のフォルダを指しているので、`images/01.png` のような書き方の画像もそのまま表示される。
- 手順書を直したら、もう一度 `mdview` を実行して Edge を再読み込みする。
- 5.1 には `ConvertFrom-Markdown` がないので使えない。
## GitHubのREADMEを取得して表示する

```powershell
# raw の URL: https://raw.githubusercontent.com/<所有者>/<リポジトリ>/<ブランチ>/<パス>
Invoke-RestMethod https://raw.githubusercontent.com/ToolShed47F/GeneralTools/main/README.md

# ブランチ名やファイル名がわからないとき(既定ブランチの README を自動で探す)
Invoke-RestMethod https://api.github.com/repos/ToolShed47F/GeneralTools/readme -Headers @{ Accept = 'application/vnd.github.raw' }
```

このコマンド一覧そのものを取得する(新しいPCなど、`cmdlist` を登録する前に使う):

```powershell
irm https://github.com/ToolShed47F/GeneralTools/raw/main/PowerShell/CommandList/README.md
```

- `irm` は `Invoke-RestMethod` の別名。
- `github.com/<所有者>/<リポジトリ>/raw/<ブランチ>/<パス>` は raw の URL に転送されるので、ブラウザで見ている URL の `blob` を `raw` に変えるだけでよい。

- 非公開リポジトリは上の方法では取れない。GitHub CLI にログイン済みなら `gh repo view <所有者>/<リポジトリ>` で表示できる。
- PowerShell 7 なら `| Show-Markdown` を付けると見出しなどに色が付く(5.1 にはない)。

```powershell
irm https://github.com/ToolShed47F/GeneralTools/raw/main/PowerShell/CommandList/README.md | Show-Markdown
Show-Markdown memo.md                    # 手元の .md ファイルを表示
Show-Markdown memo.md -UseBrowser        # HTML にしてブラウザで開く(未検証)
```

コードの部分は灰色の背景に黒っぽい文字で見にくい。`Set-MarkdownOption` で色を変えられる。

```powershell
Set-MarkdownOption -Code '[92m'                  # 背景なし、明るい緑の文字
Set-MarkdownOption -Code '[38;5;223;48;5;236m'   # 暗い灰色の背景、薄いベージュの文字
Get-MarkdownOption                                # 今の設定を確認
```

Claude Code の表示(ダークテーマ)に近づける例。背景はなく、コードは薄い青紫、見出しは太字になる。色は記憶をもとにした近似値で、Claude Code と同じかは未検証。

```powershell
Set-MarkdownOption -Code '[38;2;177;185;249m' -Header1Color '[1;3;4m' -Header2Color '[1m' -Header3Color '[1m'
```

- `38;2;<赤>;<緑>;<青>` で文字の色を RGB(各 0〜255)で指定できる。`1` は太字、`3` は斜体、`4` は下線。

- 値は先頭の ESC 文字を除いた色の指定(`[` で始まり `m` で終わる)。`92` は明るい緑、`93` は黄色、`96` は水色。`38;5;<番号>` が文字の色、`48;5;<番号>` が背景の色(番号は 256 色の番号)。
- 設定はその画面の中だけで有効。毎回使うなら PowerShell 7 のプロファイル(`edit $PROFILE`)に書いておく。
- `-Theme Light` / `-Theme Dark` に切り替えても、コードの色は変わらない。

- 長くて流れてしまうときは、最後に `| more` を付けると1画面ずつ表示できる(スペースで次へ、`q` で終了)。色付きの表示と組み合わせた場合の見え方は未検証。

PowerShell 5.1 では、記号を取って読みやすくしたテキスト版 [CommandList.txt](CommandList.txt) を使う(内容は README.md と同じ)。

```powershell
irm https://github.com/ToolShed47F/GeneralTools/raw/main/PowerShell/CommandList/CommandList.txt
```

- コードは `┌──` と `└──` の間に、字下げせずに書いてあるので、そのままコピーして貼り付けられる。
- README.md を更新したら、同じフォルダの [ConvertTo-CommandListText.ps1](ConvertTo-CommandListText.ps1) を実行して CommandList.txt を作り直す(5.1 / 7 どちらでも動く)。

5.1 で整えて読みたいときは、一時フォルダ(`$env:TEMP`)に `.md` で書き出してメモ帳で開く。メモ帳が Markdown として表示する。

```powershell
$f = "$env:TEMP\view.md"
Invoke-RestMethod https://raw.githubusercontent.com/ToolShed47F/GeneralTools/main/README.md | Set-Content $f -Encoding UTF8
notepad $f
```

- `Invoke-RestMethod ...` の部分を別の取得コマンド(`cmdlist ごみ箱` など)に変えれば、何でもメモ帳で開ける。
- 一時フォルダはちょっとの間だけ使うファイルの置き場所。毎回同じ名前で上書きされるので、ファイルが増えていくことはない。

## 検索結果のURLとWebページの中身を取得する

Google の検索結果はコマンドでは取れない(2026年12月時点)。

- `Invoke-WebRequest` で Google の検索ページを取ると、JavaScript を有効にするよう求めるページが返り、結果は入っていない。
- 公式の Custom Search JSON API は新規の受け付けを終了していて、2027年1月1日で提供終了。

検索結果をブラウザで開くだけなら:

```powershell
Start-Process "https://www.google.com/search?q=$([uri]::EscapeDataString('powershell 配列'))"
```

DuckDuckGo の HTML 版からなら、検索結果のタイトルと URL を取り出せる(5.1 / 7 で動作確認済み)。

```powershell
$q = 'powershell 配列'
$html = (Invoke-WebRequest "https://html.duckduckgo.com/html/?q=$([uri]::EscapeDataString($q))" -UseBasicParsing).Content
[regex]::Matches($html, '<a[^>]*class="result__a"[^>]*href="([^"]+)"[^>]*>(.*?)</a>') | ForEach-Object {
    $url = $_.Groups[1].Value
    if ($url -match 'uddg=([^&]+)') { $url = [uri]::UnescapeDataString($Matches[1]) }
    [pscustomobject]@{ Title = [Net.WebUtility]::HtmlDecode(($_.Groups[2].Value -replace '<[^>]+>', '')); Url = $url }
}
```

- 短い間に何回も実行するとロボット確認のページが返り、結果が0件になる(確認済み)。少し時間をおけば戻る。
- 0件のときは、`$html -match 'anomaly'` が True ならロボット確認のページになっている。
- ページの作りが変わると動かなくなる。自動で大量に取得するのは利用規約に反するおそれがあるので、手で少し調べる程度にとどめる。

URL がわかったら、そのページの文字だけを取り出す(5.1 で動作確認済み):

```powershell
$r = Invoke-WebRequest https://learn.microsoft.com/ja-jp/powershell/scripting/overview -UseBasicParsing
$html = [Text.Encoding]::UTF8.GetString($r.RawContentStream.ToArray())   # 5.1 で日本語が化けないよう UTF-8 として読む
$text = $html -replace '(?s)<(script|style)[^>]*>.*?</\1>', '' -replace '<[^>]+>', '' -replace '(\s*\n){2,}', "`n"
[Net.WebUtility]::HtmlDecode($text)
$r.Links.href        # ページ内のリンク先の一覧
```

- 文字コードが UTF-8 でないページ(古い Shift_JIS のページなど)は、`UTF8` を `GetEncoding('shift_jis')` に変える。
- JavaScript で中身を表示するページは、この方法では中身が取れない。

URL を打たずに済ませるなら、[Add-MyCommand](#自作コマンドをその場で登録するadd-mycommand) で次の2つを登録しておく(5.1 / 7 で動作確認済み)。`ddg` で検索すると番号付きで一覧が出て、`page 番号` でそのページの中身が出る。

```powershell
Add-MyCommand ddg {
    $q = $args -join ' '
    $html = (Invoke-WebRequest "https://html.duckduckgo.com/html/?q=$([uri]::EscapeDataString($q))" -UseBasicParsing).Content
    $i = 0
    $global:SearchResults = @([regex]::Matches($html, '<a[^>]*class="result__a"[^>]*href="([^"]+)"[^>]*>(.*?)</a>') | ForEach-Object {
        $url = $_.Groups[1].Value
        if ($url -match 'uddg=([^&]+)') { $url = [uri]::UnescapeDataString($Matches[1]) }
        $i++
        [pscustomobject]@{ No = $i; Title = [Net.WebUtility]::HtmlDecode(($_.Groups[2].Value -replace '<[^>]+>', '')); Url = $url }
    })
    if ($global:SearchResults.Count -eq 0) { Write-Warning '0件でした。続けて検索するとロボット確認になることがあるので、少し時間をおいてください。'; return }
    $global:SearchResults | Format-Table -AutoSize -Wrap
}

Add-MyCommand page {
    param([Parameter(Mandatory)]$Target)
    $url = if ("$Target" -match '^\d+$') { ($global:SearchResults | Where-Object No -eq ([int]$Target)).Url } else { "$Target" }
    if (-not $url) { Write-Warning 'その番号の検索結果がありません。先に ddg で検索してください。'; return }
    $r = Invoke-WebRequest $url -UseBasicParsing
    $html = [Text.Encoding]::UTF8.GetString($r.RawContentStream.ToArray())
    $text = $html -replace '(?s)<(script|style)[^>]*>.*?</\1>', '' -replace '<[^>]+>', '' -replace '(\s*\n){2,}', "`n"
    [Net.WebUtility]::HtmlDecode($text)
}
```

使い方:

```powershell
ddg powershell 配列      # 番号付きで一覧が出る(引用符はいらない)
page 3                   # 3番のページの中身
page 3 | more            # 長いときは1画面ずつ
page https://example.com # URL を直接渡してもよい
```

- 5.1 では日本語のタイトルがあると表の列が少しずれるが、内容は正しい。
- 検索結果は `$SearchResults` に残っているので、`$SearchResults[2].Url` のように URL だけ取り出すこともできる(0 から数えるので 3番は `[2]`)。

## MS-IMEに単語登録する

標準のコマンドはないので、自作スクリプト [ImeWord.ps1](../../IME/ImeWord/) を使う。

```powershell
. .\ImeWord.ps1
Add-ImeWord くろーど Claude
Add-ImeWord めあど example@example.com 短縮よみ
```

## キーの割り当てを変更する

ソフトを入れずに、あるキーを別のキーとして動かすにはレジストリ「Scancode Map」を使う。管理者権限と再起動が必要で、PCの全ユーザー・全キーボードに効く。

```powershell
# 管理者として実行した PowerShell で
# 例: CapsLock(英数キー)を 半角/全角 キーにする
$map = [byte[]](0,0,0,0, 0,0,0,0, 2,0,0,0, 0x29,0x00,0x3A,0x00, 0,0,0,0)
New-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Keyboard Layout' `
    -Name 'Scancode Map' -PropertyType Binary -Value $map -Force
# 再起動すると反映される
```

```powershell
# CapsLock と 半角/全角 を入れ替える(大文字固定も残したい場合)
$map = [byte[]](0,0,0,0, 0,0,0,0, 3,0,0,0, 0x29,0x00,0x3A,0x00, 0x3A,0x00,0x29,0x00, 0,0,0,0)

# CapsLock を左Ctrlにする
$map = [byte[]](0,0,0,0, 0,0,0,0, 2,0,0,0, 0x1D,0x00,0x3A,0x00, 0,0,0,0)
```

```powershell
# 元に戻す(再起動で反映)
Remove-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Keyboard Layout' -Name 'Scancode Map'
```

- 値の並び: 先頭8バイトが0 → 「置き換えの数+1」(4バイト) → 置き換えごとに「新しいキー(2バイト)+元のキー(2バイト)」 → 最後に0を4バイト。
- 主なスキャンコード: CapsLock `3A` / 半角全角 `29` / 左Ctrl `1D` / 左Alt `38` / 無変換 `7B` / 変換 `79` / カタカナひらがな `70`
- スキャンコードはキーの物理的な位置の番号。**英語配列のキーボードでは `29` は「`」キー**なので、上の例では CapsLock で「`」が入力される(英語配列で置き換えが効くことは確認済み。日本語配列での 半角/全角 の動作は未検証)。
- キー1つを別のキー1つに置き換えるだけ。ショートカット(Alt+` など)の割り当てやアプリごとの設定はできない。

標準の設定画面で変えられるもの:

- IME のオン/オフに使うキー: 設定 → 時刻と言語 → 言語と地域 → 日本語の「…」→ 言語のオプション → Microsoft IME → キーとタッチのカスタマイズ(無変換・変換・Ctrl+Space・Shift+Space に割り当て可能)
- Copilot キー: 設定 → 個人用設定 → テキスト入力
- PrintScreen キー: 設定 → アクセシビリティ → キーボード

それ以上の割り当てが必要なら PowerToys(Keyboard Manager)を使う。PowerToys は Windows 11 に標準では入っていない。

```powershell
winget install --id Microsoft.PowerToys --source winget
```

## マウスの左右ボタンを入れ替える

実行するたびに左右が入れ替わる(右手用 ⇔ 左手用)。管理者権限は不要。

```powershell
Add-Type -Name M -Namespace W -MemberDefinition '[DllImport("user32.dll")] public static extern bool SwapMouseButton(bool s); [DllImport("user32.dll")] public static extern int GetSystemMetrics(int i);'
[W.M]::SwapMouseButton([W.M]::GetSystemMetrics(23) -eq 0) | Out-Null
```

- `GetSystemMetrics(23)` で今の状態(0 = 右手用、それ以外 = 左手用)を調べ、逆にしている。
- `Add-Type` は Windows の機能(user32.dll)を PowerShell から呼べるように登録するコマンド。
- 再起動(サインインし直し)すると、設定画面で選んでいる状態に戻る。
- 言語モードが `ConstrainedLanguage` だと `Add-Type` が使えないので動かない([実行ポリシーと言語モードの確認](#実行ポリシーと言語モードの確認))。
- 設定画面で変えるなら: 設定 → Bluetooth とデバイス → マウス → マウスの主ボタン。

[Add-MyCommand](#自作コマンドをその場で登録するadd-mycommand) でコマンドにしておくと、`swapmouse` だけで切り替えられる。

```powershell
Add-MyCommand swapmouse {
    Add-Type -Name M -Namespace W -MemberDefinition '[DllImport("user32.dll")] public static extern bool SwapMouseButton(bool s); [DllImport("user32.dll")] public static extern int GetSystemMetrics(int i);'
    [W.M]::SwapMouseButton([W.M]::GetSystemMetrics(23) -eq 0) | Out-Null
}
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

## プロファイル

プロファイルは PowerShell の起動時に自動で読み込まれるスクリプト。初期状態では**ファイルは存在しない**(`$PROFILE` にパスが入っているだけ)。

```powershell
$PROFILE                # 保存場所のパス
Test-Path $PROFILE      # False なら、まだファイルがない
if (-not (Test-Path $PROFILE)) { New-Item $PROFILE -Force | Out-Null }   # 作成
edit $PROFILE           # 編集
. $PROFILE              # 編集後、今の画面に読み込み直す
$PROFILE | Select-Object *Host* | Format-List   # 全ユーザー共通用などを含めた一覧
```

| | プロファイルのパス |
|---|---|
| Windows PowerShell 5.1 | `ドキュメント\WindowsPowerShell\Microsoft.PowerShell_profile.ps1` |
| PowerShell 7 | `ドキュメント\PowerShell\Microsoft.PowerShell_profile.ps1` |

- 5.1 と 7 は別のファイル。両方で使うならそれぞれに書く。
- 「ドキュメント」を OneDrive でバックアップしていると `OneDrive\ドキュメント\...` の下になり、他のPCにも同期される。
- 読み込まれるには実行ポリシーが `RemoteSigned` などになっている必要がある(PowerShell 7 は最初から `RemoteSigned`)。
- 日本語を書くなら UTF-8(BOM付き)で保存する(BOM がないと 5.1 で文字化けする)。

## 自作コマンドをその場で登録する(Add-MyCommand)

`Set-Alias` は引数付きのコマンドを登録できないので、関数として登録する。
次の `Add-MyCommand` をプロファイルに入れておくと、登録したコマンドがすぐ使えて、プロファイルにも保存される(PowerShell 7 / 5.1 で動作確認済み)。

最初に1回だけ実行する(1行目の実行ポリシーの設定は**ユーザーごと**に必要。PowerShell 7 では不要):

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned   # 5.1 でプロファイルを読み込めるようにする
if (-not (Test-Path $PROFILE)) { New-Item $PROFILE -Force | Out-Null }
$enc = if ($PSVersionTable.PSVersion.Major -ge 6) { 'utf8BOM' } else { 'UTF8' }
Add-Content $PROFILE -Encoding $enc -Value @'

# 自作コマンドを今すぐ使えるようにし、プロファイルにも保存する
function Add-MyCommand {
    param(
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][scriptblock]$Body
    )
    if (Select-String -Path $PROFILE -Pattern "^function $([regex]::Escape($Name)) \{" -Quiet) {
        Write-Warning "$Name は登録済みです。変更するときは edit `$PROFILE で直接書き換えてください。"
        return
    }
    Set-Item -Path "function:global:$Name" -Value $Body
    $enc = if ($PSVersionTable.PSVersion.Major -ge 6) { 'utf8BOM' } else { 'UTF8' }
    Add-Content $PROFILE -Encoding $enc -Value "`nfunction $Name {$Body}"
    "$Name を登録しました"
}
'@
. $PROFILE
```

使い方:

```powershell
Add-MyCommand ll { Get-ChildItem -Force @args }     # @args で引数をそのまま渡す
Add-MyCommand gt { Set-Location "$HOME\Documents" }

# このコマンド一覧を取得する(キーワードを付けるとその節だけ表示)
Add-MyCommand cmdlist {
    param([string]$Keyword)
    $text = Invoke-RestMethod 'https://raw.githubusercontent.com/ToolShed47F/GeneralTools/main/PowerShell/CommandList/README.md'
    if (-not $Keyword) { return $text }
    ($text -split '(?m)^(?=## )') | Where-Object { $_ -match '^## ' -and $_ -notmatch '^## 目次' -and $_ -match [regex]::Escape($Keyword) }
}
cmdlist ごみ箱
```

- 「このシステムではスクリプトの実行が無効になっているため…」と出たら、そのユーザーで実行ポリシーを設定していない。`Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` を実行してから `. $PROFILE` だけやり直す(最初の手順を全部やり直すと `Add-MyCommand` が二重に書き込まれる)。
- 同じ名前を2回登録しようとすると警告を出して止まる。変更・削除は `edit $PROFILE` で直接書き換える。
- 貼り付けるときは `'@` が行の先頭にあることを確認する(ないと `>>` のまま終わらない)。
- raw の URL は GitHub 側のキャッシュで、更新直後の数分間は古い内容が返ることがある。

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

## Git の変更履歴を見る

Git は Windows 11 に最初からは入っていないので、インストールする。

```powershell
git --version                                         # 入っているか確認(バージョンが出れば入っている)
winget install --id Git.Git -e --source winget        # インストール
winget upgrade --id Git.Git -e --source winget        # 新しい版に更新
```

- インストールしたら PowerShell を開き直す(開き直さないと git が見つからない)。
- 最初に1回、コミットに記録する名前とメールアドレスを設定する: `git config --global user.name "名前"` / `git config --global user.email "メールアドレス"`。GitHub に公開するなら、メールアドレスは GitHub の noreply アドレスにしておくと、普段のアドレスが公開されない。
- インストールせずに履歴を見るだけなら、GitHub のサイト上(ファイルの「History」)で見られる。
Git はフォルダ単位で管理する。`git init` したフォルダと、その下のフォルダ全部が対象になる(親のフォルダや隣のフォルダは対象外)。履歴はそのフォルダの隠しフォルダ `.git` に保存される(動作確認済み)。

```powershell
git init                        # 今いるフォルダを Git の管理対象にする
git rev-parse --show-toplevel   # 今いる場所がどのフォルダの Git に入っているか(入っていなければエラー)
Get-ChildItem -Force            # .git は隠しフォルダなので -Force で見える
```

- `.git` を消すと履歴も全部消える(ファイル自体は残る)。
- 管理したくないファイルは、そのフォルダの `.gitignore` に名前を書く(例: `*.html` と書けば変換した HTML は入らない)。

Git で管理しているフォルダの中で実行する(動作確認済み)。
```powershell
git log --oneline               # 履歴の一覧(1行ずつ)
git log --oneline 手順書.md      # そのファイルの履歴だけ
git log -p 手順書.md             # そのファイルを、いつ・どこを変えたか(中身の差分付き)
git show f1872d5                # その版で何を変えたか(番号は git log で出る先頭の英数字)
git diff                        # まだ保存(コミット)していない変更
git diff HEAD~1 --stat          # 1つ前の版から、どのファイルが何行変わったか
git blame 手順書.md              # 行ごとに、最後に誰がいつ変えたか
```

- 差分は `-` で始まる行が消した行、`+` で始まる行が足した行。
- 長いときは1画面ずつ表示される。スペースで次へ、`q` で終了。
- 日本語のファイル名が `"\346\211..."` のように表示されるときは、`git config --global core.quotepath false` を1回実行する。

画面で見るなら:

- GitHub: ファイルを開いて右上の「History」。各版を押すと、変えたところが色付きで出る。
- VS Code: エクスプローラーの下の「タイムライン」にファイルの履歴が出る。左の「ソース管理」で、まだコミットしていない変更を見られる。

## GitHub Copilot CLI

Claude Code のようにターミナルで起動して使える Copilot。

```powershell
npm install -g @github/copilot   # Node.js 22 以上が必要
copilot                          # 起動(初回は GitHub ログイン)
```

古い `gh copilot suggest` / `gh copilot explain` は GitHub CLI の拡張機能で、コマンドの提案や説明だけをするもの。

## プロキシを使っているか確認する

プロキシの設定は2か所あり、片方だけ設定されていることもある。

設定アプリ(「ネットワークとインターネット」→「プロキシ」)のプロキシ。ログインしているユーザーごとの設定で、Edge や Chrome など普通のアプリが使う。
```powershell
Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings" | Select-Object ProxyEnable, ProxyServer, AutoConfigURL
```

- `ProxyEnable` が `1` なら手動のプロキシがオンで、`ProxyServer` にそのアドレスが入っている。
- `AutoConfigURL` に何か入っていれば、自動設定のスクリプトを使っている。

Windows Update など、裏で動くサービス用のプロキシ(WinHTTP)。PC全体の設定。
```powershell
netsh winhttp show proxy
```

## テスト用のユーザーを作る・消す

キッティングのスクリプトが「初めてログオンするユーザー」に効いたかを確かめるときなどに使う。管理者として実行した PowerShell で。

パスワードなしで作る(名前は毎回変える):

```powershell
New-LocalUser -Name kittest03 -NoPassword -AccountNeverExpires
Set-LocalUser -Name kittest03 -PasswordNeverExpires $true
Add-LocalGroupMember -Group Users -Member kittest03
Get-LocalUser kittest03

```

プロファイル(`C:\Users\kittest03`)ごと消す。そのユーザーはサインアウトしておく:

```powershell
Remove-LocalUser -Name kittest03
Get-CimInstance Win32_UserProfile | Where-Object { $_.LocalPath -like '*\kittest03' } | Remove-CimInstance

```

- 1行目だけだとアカウントが消えるだけで、ユーザーフォルダが残る。2行目でフォルダとレジストリの情報もまとめて消える。

## 共有フォルダにゲストでつなぐ(テスト用)

つなぐ側の PC で、管理者として実行した PowerShell で。Home エディションで gpedit がなくても使える。

許可する(グループポリシーの「安全でないゲスト ログオンを有効にする」と「SMB 署名を必須にする」のオフと同じ):

```powershell
Set-SmbClientConfiguration -EnableInsecureGuestLogons $true -RequireSecuritySignature $false -Force
Get-SmbClientConfiguration | Select-Object EnableInsecureGuestLogons, RequireSecuritySignature

```

元に戻す:

```powershell
Set-SmbClientConfiguration -EnableInsecureGuestLogons $false -RequireSecuritySignature $true -Force
Get-SmbClientConfiguration | Select-Object EnableInsecureGuestLogons, RequireSecuritySignature

```

- ゲストで入れるのは、次の全部がそろったときだけ(2026年12月、Windows 11 の2台で確認)。
  - 共有する側: パスワード保護共有がオフ(設定 → ネットワークとインターネット → ネットワークの詳細設定 → 共有の詳細設定)
  - つなぐ側: 上の「許可する」コマンドを実行済み
  - 共有する側のフォルダ: 共有タブ(詳細な共有 → アクセス許可)とセキュリティタブの両方に Everyone
- 共有する側に、つなぐ側と同じユーザー名・パスワードのユーザーがいると、ゲストではなくそのユーザーとして入れてしまう。ゲストを試すときは、共有する側にいない名前のユーザーでつなぐ側にサインインする。
- 設定を変えたあとは、つなぐ側でサインアウトしてからもう一度試す(前の接続の結果が残っているため)。
