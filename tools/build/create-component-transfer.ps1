# 소스와 로컬 검증 인프라를 선택 반입 가능한 다섯 폴더로 복사한다.
param(
    [string]$SignalForgeRoot = (Join-Path $PSScriptRoot '../../../Signal-Forge'),
    [string]$Destination = (Join-Path $PSScriptRoot '../../artifacts/transfer/20261013-components'),
    [string]$RunnerBinary = 'F:/SignalForge-CI-20261012/gitlab-runner.exe'
)
$ErrorActionPreference = 'Stop'
$ddsRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))
$SignalForgeRoot = [IO.Path]::GetFullPath($SignalForgeRoot)
$Destination = [IO.Path]::GetFullPath($Destination)
# 기존 반입 폴더와 사용자 파일은 덮어쓰지 않는다. 재생성 시 새 목적지를 지정한다.
if (Test-Path -LiteralPath $Destination) { throw '목적지가 이미 있습니다. 새 폴더를 지정하세요.' }
foreach ($source in @($ddsRoot, $SignalForgeRoot)) {
    & git -C $source rev-parse --show-toplevel | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Git 저장소를 확인하세요: $source" }
    if ($Destination.StartsWith($source + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase) -and
        -not $Destination.StartsWith((Join-Path $source 'artifacts') + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
        throw '소스 내부에 출력할 때는 artifacts 하위만 사용할 수 있습니다.'
    }
}
function Copy-TrackedSource([string]$Source, [string]$Target, [switch]$SplitInfrastructure) {
    # 추적 파일만 복사하므로 토큰, 개인키, 데이터, 빌드 캐시가 섞이지 않는다.
    $paths = @(& git -C $Source -c core.quotepath=false ls-files)
    if ($LASTEXITCODE -ne 0) { throw "소스 목록 조회 실패: $Source" }
    foreach ($relative in $paths) {
        $inputPath = Join-Path $Source $relative
        if (-not (Test-Path -LiteralPath $inputPath -PathType Leaf)) { continue }
        $component = $Target
        if ($SplitInfrastructure) {
            if ($relative -match '^eng/(install-local-gitlab|prepare-local-gitlab-projects|push-local-gitlab-repositories)\.ps1$' -or
                $relative -match '^k8s/infrastructure/gitlab-') { $component = Join-Path $Destination 'gitlab' }
            elseif ($relative -match '^eng/(install-local-harbor|prepare-local-harbor-project)\.ps1$' -or
                    $relative -match '^k8s/infrastructure/(harbor-|inspect-node-)') { $component = Join-Path $Destination 'harbor' }
            elseif ($relative -match '^eng/(register-local-windows-runner|configure-local-ci-variables|local-infrastructure-api)\.ps1$' -or
                    $relative -eq 'k8s/infrastructure/ci-rbac.yaml') { $component = Join-Path $Destination 'runner' }
            elseif ($relative -eq 'repair-docker-desktop-k8s.ps1') { $component = Join-Path $Destination 'runner' }
        }
        $output = Join-Path $component $relative
        New-Item -ItemType Directory -Path (Split-Path $output) -Force | Out-Null
        Copy-Item -LiteralPath $inputPath -Destination $output
    }
}
foreach ($name in @('signal-forge','ddsclient','runner','gitlab','harbor')) {
    New-Item -ItemType Directory -Path (Join-Path $Destination $name) -Force | Out-Null
}
Copy-TrackedSource $ddsRoot (Join-Path $Destination 'ddsclient')
# 아직 커밋하지 않은 현재 분리 도구도 재사용할 수 있도록 포함한다.
$exportTools = Join-Path $Destination 'ddsclient/tools/build'
Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $exportTools 'create-component-transfer.ps1')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'component-transfer') -Destination $exportTools -Recurse
# Git의 하위 저장소 항목에는 파일이 없으므로 실제 소스를 별도로 복사한다.
foreach ($name in @('DDSCPP','DDS_Nuget')) {
    Copy-TrackedSource (Join-Path $ddsRoot $name) (Join-Path $Destination "ddsclient/$name")
}
Copy-TrackedSource $SignalForgeRoot (Join-Path $Destination 'signal-forge') -SplitInfrastructure
# API 공통 도우미는 로컬 검증 참고 스크립트가 있는 두 폴더에도 제공한다.
foreach ($name in @('gitlab','harbor')) {
    Copy-Item -LiteralPath (Join-Path $SignalForgeRoot 'eng/local-infrastructure-api.ps1') -Destination (Join-Path $Destination "$name/eng/local-infrastructure-api.ps1")
}
# RTI NuGet는 SDK나 라이선스와 구분한다. 기존 로컬 피드의 패키지만 제공한다.
$rtiPackages = @(Get-ChildItem -LiteralPath (Join-Path $SignalForgeRoot 'rti/nupkg') -Filter '*.nupkg' -File)
foreach ($package in $rtiPackages) {
    Copy-Item -LiteralPath $package.FullName -Destination (Join-Path $Destination 'signal-forge/rti/nupkg')
}
if (Test-Path -LiteralPath $RunnerBinary -PathType Leaf) {
    Copy-Item -LiteralPath $RunnerBinary -Destination (Join-Path $Destination 'runner/gitlab-runner.exe')
}
Copy-Item -Path (Join-Path $PSScriptRoot 'component-transfer/README.txt') -Destination $Destination
Copy-Item -Path (Join-Path $PSScriptRoot 'component-transfer/prepare-sources.ps1') -Destination $Destination
foreach ($name in @('signal-forge','ddsclient','runner','gitlab','harbor')) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot "component-transfer/$name.txt") -Destination (Join-Path $Destination "$name/반입안내.txt")
}
$versions = foreach ($source in @($ddsRoot, $SignalForgeRoot, (Join-Path $ddsRoot 'DDSCPP'), (Join-Path $ddsRoot 'DDS_Nuget'))) {
    $commit = & git -C $source rev-parse HEAD
    if ($LASTEXITCODE -ne 0) { throw '소스 버전 조회 실패' }
    "$([IO.Path]::GetFileName($source)): $commit"
}
$versions | Set-Content -LiteralPath (Join-Path $Destination '소스버전.txt') -Encoding utf8BOM
Write-Host "구성요소 분리 완료: $Destination"
Write-Host '빌드·배포·서비스 재시작은 실행하지 않았습니다. 대형 오프라인 빌드 이미지와 설치 프로그램은 별도 반입입니다.'
