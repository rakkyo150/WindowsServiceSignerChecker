# Windows Service Signer Checker

> [!WARNING]
> ほぼAIで生成されています。変な処理はしてなさそうですが、実際の使用前にコードを確認し、必要に応じて修正してください。

Windows サービスの実行ファイルパスを解析し、Authenticode 署名者ごとにサービス一覧を表示する PowerShell スクリプトです。必要に応じて CSV 出力もできます。

## ファイル構成

- `Get-ServiceSignerReport.ps1`: サービス情報を収集し、署名者ごとに集計して表示。`-OutputCsv` 指定時は CSV を出力。

## 動作要件

- Windows 環境
- PowerShell 5.1 以降（PowerShell 7 でも動作）
- `Get-CimInstance` と `Get-AuthenticodeSignature` が利用可能であること

## 使い方

リポジトリのルートで実行してください。

```powershell
./Get-ServiceSignerReport.ps1
```

CSV に出力する場合:

```powershell
./Get-ServiceSignerReport.ps1 -OutputCsv .\service-signers.csv
```

実行ポリシーによりブロックされる場合:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Get-ServiceSignerReport.ps1
```

## 出力内容

画面出力は署名者（Signer）単位でグループ化され、各グループ内でサービス名順に表示されます。

- `ServiceName`
- `DisplayName`
- `State`
- `StartMode`
- `ExecutablePath`

CSV 出力時には以下の列を含みます。

- `Signer`
- `ServiceName`
- `DisplayName`
- `State`
- `StartMode`
- `ExecutablePath`
- `RawCommandLine`

## 補足

- 実行ファイルが見つからない場合は `Signer` に `(Executable Not Found)` が入ります。
- 署名が存在しない、または取得できない場合は `(Unsigned or Unknown Signer)` などの値が入ります。
- サービスの `PathName` を解析できない場合は `(Executable Path Not Parsed)` になります。
- 取得結果は `Signer`、`ServiceName` の順でソートされます。
