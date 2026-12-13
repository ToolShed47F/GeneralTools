# ImeWord.ps1

PowerShell から MS-IME のユーザー辞書に単語を登録するスクリプトです。
思いついたときに、辞書ツールを開かずにコマンド1行で単語を登録できます。

## できること

- `Add-ImeWord よみ 単語` で登録
- `Remove-ImeWord よみ 単語` で削除
- `Test-ImeWord よみ 単語` で登録済みか確認(True / False)
- `Get-ImePos` で品詞の一覧を表示
- 品詞は名前(`短縮よみ` など)か番号で指定。省略すると `名詞`

## 動作確認環境

- Windows 11(仮想マシン)
- Windows PowerShell 5.1
- Microsoft IME(日本語)

PowerShell 7(`pwsh`)では COM の呼び出しが失敗することがあるため、Windows PowerShell 5.1 で使ってください。

## 使い方

### その場で試す

```powershell
Set-ExecutionPolicy -Scope Process Bypass   # この画面だけ一時的に実行を許可
. .\ImeWord.ps1                            # 先頭の「. 」(ドットとスペース)が必要

Add-ImeWord くろーど Claude
Add-ImeWord めあど example@example.com 短縮よみ
Test-ImeWord くろーど Claude               # True
Remove-ImeWord くろーど Claude
```

削除するときは、登録時と同じ品詞を指定してください。

### 毎回使えるようにする

`ImeWord.ps1` を `ドキュメント` フォルダに置いた場合の例です。

```powershell
if (-not (Test-Path $PROFILE)) { New-Item $PROFILE -Force | Out-Null }
Add-Content $PROFILE '. "$HOME\Documents\ImeWord.ps1"'
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

次に PowerShell を開いたときから `Add-ImeWord` が使えます。

## 品詞の選び方

| 登録したいもの | 品詞 |
|---|---|
| 普通の単語・専門用語 | 名詞(省略時) |
| メールアドレスや定型文を短い読みで呼び出す | 短縮よみ |
| 人の名前 | 姓 / 名 / 人名 |
| 地名・会社名 | 地名 / 固有名詞 |
| 顔文字 | 顔文字 |

「て」のような短くてよく使う読みを `名詞` で登録すると、普通の文の変換に割り込みやすくなります。短い読みには `短縮よみ` を使ってください。

## 注意

- ファイルは **UTF-8(BOM付き)** で保存してください。BOM がないと Windows PowerShell 5.1 が日本語を文字化けして読み込み、構文エラーになります。
- コードを貼り付けて使う場合、`'@` が行の先頭にないと入力待ち(`>>`)のまま終わりません。ファイルに保存してから読み込む方法をおすすめします。
- スクリプトを修正したときは、PowerShell を開き直してから読み込み直してください(読み込み済みの型は同じ画面では置き換えられません)。
