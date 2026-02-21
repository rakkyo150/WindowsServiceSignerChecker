# Repository Guidelines

## Project Structure & Module Organization
This repository currently contains a single PowerShell script: `Get-ServiceSignerReport.ps1`.
- `Get-ServiceSignerReport.ps1`: Queries Windows services, resolves executable paths, checks Authenticode signer names, prints grouped output, and can export CSV.

When extending the project, keep reusable logic in functions near the top of the script and place execution flow in a clear main section near the bottom.

## Build, Test, and Development Commands
No build step is required. Run commands from PowerShell in the repository root.
- `./Get-ServiceSignerReport.ps1`: Run and print signer-grouped service results.
- `./Get-ServiceSignerReport.ps1 -OutputCsv .\service-signers.csv`: Run and export sorted results to CSV.
- `powershell -NoProfile -ExecutionPolicy Bypass -File .\Get-ServiceSignerReport.ps1`: Run when local execution policy blocks scripts.

## Coding Style & Naming Conventions
Use standard PowerShell style and keep scripts strict and predictable.
- Indentation: 4 spaces, no tabs.
- Functions: `Verb-Noun` naming (for example, `Get-SignerName`).
- Variables: descriptive camelCase (for example, `$exePath`, `$outputCsv`).
- Error handling: prefer `try/catch` around external calls and keep `$ErrorActionPreference = 'Stop'`.
- Output objects: use `[PSCustomObject]` with stable property names.

## Testing Guidelines
There is no automated test suite yet.
- Validate changes by running the script on a Windows machine with services installed.
- Verify edge cases: quoted/unquoted `PathName`, missing executables, unsigned binaries, and CSV export.
- If tests are added, use Pester and place files under `tests/` with names like `Get-ServiceSignerReport.Tests.ps1`.

## Commit & Pull Request Guidelines
Git history is not available in this workspace, so use the following convention.
- Commits: imperative, scoped messages such as `feat: add CSV export switch` or `fix: handle empty service PathName`.
- PRs: include purpose, behavior changes, sample command/output, and any environment assumptions (Windows version, privileges).
- Keep PRs focused and small; update this guide when contributor workflow changes.
