# Adobe Acrobat Reader のサイレントインストール(winget)

**状態: 一部検証**(自分のPCで実行し、途中までエラーなし。完了の確認はまだ)

PowerShellを **管理者として実行** で開いて実行します。インターネット接続が必要です。

## インストール

```powershell
winget install --id Adobe.Acrobat.Reader.64-bit -e --scope machine --silent --accept-package-agreements --accept-source-agreements

```

- `--id ... -e` … IDを完全一致で指定(似た名前の別アプリを入れない)
- `--scope machine` … PC全体(全ユーザー)に入れる
- `--silent` … 画面を出さずに入れる
- `--accept-...` … 規約への同意を自動で行う(初回の確認で止まらないようにする)

## 確認

```powershell
winget list --id Adobe.Acrobat.Reader.64-bit

```

## IDの調べ方

```powershell
winget search "Acrobat Reader"

```
