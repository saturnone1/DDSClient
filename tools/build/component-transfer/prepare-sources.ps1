# 분리된 DDSClient를 앱의 기존 내부 참조 위치에 복사한다. 원본은 유지한다.
$ErrorActionPreference = 'Stop'
$source = Join-Path $PSScriptRoot 'ddsclient'
$target = Join-Path $PSScriptRoot 'signal-forge/dependencies/DDSClient'
if (-not (Test-Path -LiteralPath (Join-Path $source 'tools/codegen/schema_modules.py'))) { throw 'ddsclient 폴더를 함께 반입하세요.' }
if (Test-Path -LiteralPath $target) { throw '기존 DDSClient를 덮어쓰지 않습니다. 새 반입 폴더에서 실행하세요.' }
New-Item -ItemType Directory -Path (Split-Path $target) -Force | Out-Null
Copy-Item -LiteralPath $source -Destination $target -Recurse
Write-Host 'Signal Forge의 내부 DDSClient 소스가 준비되었습니다. RTI 환경 설정 후 eng/prepare-ddsclient.ps1을 실행하세요.'
