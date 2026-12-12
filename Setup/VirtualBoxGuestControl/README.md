# ホストPCからVirtualBoxのVMにコマンドを送る(guestcontrol)

**状態: 検証済み**(ホスト: Windows / VirtualBox、ゲスト: Windows 11、Guest Additions 7.2.18)

VMの中に何も入れずに、ホストPCからVMの中でコマンドを実行する方法です。キッティングスクリプトを「外から流す」練習に使います。

## 仕組み

- ネットワークは使わない。ホストのVirtualBoxと、VM内のGuest Additions(VBoxService)が、VirtualBox内部の専用の経路でやり取りする
- そのため、VMのネットワークが内部ネットワークでも、切断していても動く。ファイアウォールも関係ない
- 必要なもの: VMが起動していること、Guest Additionsが動いていること、VM内のユーザー名とパスワードでログオンできること
- コマンドは画面の裏の別セッションで動く。画面には何も出ない。スタートメニューの再起動など、サインイン中の画面に関わる操作は効かない

## 1. 確認(読み取りのみ)

```bat
"C:\Program Files\Oracle\VirtualBox\VBoxManage.exe" list runningvms
"C:\Program Files\Oracle\VirtualBox\VBoxManage.exe" guestproperty get "Windows11 Target" /VirtualBox/GuestAdd/Version
"C:\Program Files\Oracle\VirtualBox\VBoxManage.exe" guestproperty get "Windows11 Target" /VirtualBox/GuestInfo/OS/LoggedInUsersList

```

## 2. VMの中でコマンドを実行する

```bash
"/c/Program Files/Oracle/VirtualBox/VBoxManage.exe" guestcontrol "Windows11 Target" run \
  --username tanaka --password "" \
  --exe "C:\Windows\System32\whoami.exe" --wait-stdout

```

結果に `pc02\tanaka` のように表示されれば成功。

## 空パスワードのユーザーで使う場合

VM内の管理者PowerShellで、空パスワードの制限を外す(セキュリティが下がるので検証用VMのみ。戻すときは 1)。

```powershell
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Lsa" -Name LimitBlankPasswordUse -Value 0 -Type DWord

```

## つまずいた点

- **ホストの Windows PowerShell 5.1 から実行すると、空パスワードでログオンに失敗する**(`The specified user was not able to logon on guest`)。PowerShell 5.1 は外部コマンドに `""` を渡すと引数ごと消してしまうため、空パスワードがVMに届かない。Git Bash や cmd から実行すると成功した
- `LimitBlankPasswordUse` が 1 のままだと、空パスワードのユーザーでは同じエラーになる
