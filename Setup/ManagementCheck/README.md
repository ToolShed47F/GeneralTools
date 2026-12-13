# PCが何で管理されているかを調べる

**状態: 検証済み**(VirtualBox上の検証用PCで実行確認)

普通のPowerShellで実行できます(`gpresult` で PC 側の結果も見る場合は管理者)。

## 1. AD参加 / Entra ID参加 / Intune登録

```powershell
dsregcmd /status

```

| 項目 | 意味 |
|---|---|
| `AzureAdJoined : YES` | Entra ID(旧Azure AD)に参加 |
| `DomainJoined : YES` | オンプレのADに参加(`DomainName` にドメイン名) |
| `WorkplaceJoined : YES` | 職場アカウントを追加しただけ(個人PCなど) |
| `MDMUrl` | Intuneなどの MDM の登録先 |

## 2. MDM(Intuneなど)への登録の記録

```powershell
Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\Enrollments' | ForEach-Object { Get-ItemProperty $_.PSPath } | Where-Object ProviderID | Select-Object PSChildName, ProviderID, UPN

```

- `ProviderID` が `MS DM Server` なら Intune

## 3. 適用されているグループポリシー

```powershell
gpresult /r

```

## 4. 管理ソフトのエージェントが入っているか

```powershell
Get-Service | Where-Object { $_.DisplayName -match 'SKYSEA|LanScope|Intune|ConfigMgr|SCCM|Tanium|Defender|AssetView' } | Select-Object Status, Name, DisplayName

```

- 名前に当たりがなければ、`Get-Service | Sort-Object DisplayName` で一覧を見て探す

## 5. ドメイン / ワークグループ

```powershell
Get-CimInstance Win32_ComputerSystem | Select-Object Name, PartOfDomain, Domain, Workgroup

```

- `PartOfDomain` が `False` ならワークグループ(何も設定していなければ `WORKGROUP`)

## 6. 自分の権限と、このPCの管理者

```powershell
whoami /groups                    # 自分が入っているグループ
net localgroup administrators     # このPCの管理者グループのメンバー

```

- `whoami /groups` に `BUILTIN\Administrators` があれば管理者。一般ユーザーでも両方実行できる

## 7. PowerShell の実行ポリシー

```powershell
Get-ExecutionPolicy -List

```

- `MachinePolicy` / `UserPolicy` が `Undefined` 以外なら、グループポリシー(ADやローカルグループポリシー)で固定されている

※ 5〜7 は後から追記した分で、検証用PCでの実行確認はまだ。
