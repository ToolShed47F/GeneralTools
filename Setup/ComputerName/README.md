# PC名の変更

**状態: 検証済み**(VirtualBox上の検証用PCで実行確認)

PowerShellを **管理者として実行** で開いて実行します。

## 1. 今のPC名を確認

```powershell
$env:COMPUTERNAME

```

## 2. 変更する

ドメインに参加していないPC:

```powershell
Rename-Computer -NewName "PC02" -Restart

```

ドメインに参加しているPC(AD上のコンピューター名も変わるので、ドメイン管理者の資格情報が必要):

```powershell
Rename-Computer -NewName "PC02" -DomainCredential (Get-Credential) -Restart

```

- 資格情報のユーザー名は `LAB\Administrator` のようにドメイン名付きで入力する
- `-Restart` を付けると自動で再起動する。再起動しないと新しい名前は反映されない

## 3. 再起動後に確認

```powershell
hostname          # ホスト名(DNS名)
$env:COMPUTERNAME # NetBIOS名

```

## 注意

- PC名は **15文字以内**、英数字とハイフンのみにする
- 16文字以上にすると、ホスト名(最大63文字)は全部入るが、NetBIOS名(最大15文字)は先頭15文字で切られ、名前が2つにずれる
- NetBIOS名は `\\PC02` での共有フォルダアクセスや、`LAB\tanaka` の「LAB」部分などで今も使われている
- ドメイン参加中のPCでPC名を変えた後、ローカルユーザーでサインインするときは `.\kanri` または `PC02\kanri` と入力する(既定ではドメインのユーザーとして扱われる)
