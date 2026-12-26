# DDSClient

**한국어** · [English](README.md)

> RTI Connext DDS 7.3.1 기반 C#(.NET 9)·C++20 DDS 클라이언트 라이브러리와 CLI입니다. 메시지 타입은 XML 정의에서 독립 모듈로 생성되어, 스키마를 추가해도 코어를 다시 빌드할 필요가 없습니다.

![.NET](https://img.shields.io/badge/.NET-9-512BD4)
![C++](https://img.shields.io/badge/C%2B%2B-20-00599C)
![RTI Connext DDS](https://img.shields.io/badge/RTI%20Connext%20DDS-7.3.1-0F6CBD)
![Build](https://img.shields.io/badge/build-Windows%20%7C%20Rocky%209.7%20%7C%2010.0-lightgrey)

이 저장소는 상위(parent) 저장소로, 공통 XML 정의·코드 생성기·CLI·폐쇄망 도구와 모든 상세 문서를 관리합니다. C#·C++ 라이브러리는 `DDS_Nuget/`, `DDSCPP/` 하위 모듈에 있습니다.

## 주요 기능

- 공통 코어와 메시지 모듈(`DDSSim`, `Telemetry`, `Diagnostics`, `NetworkA`, `NetworkB`). 연결마다 모듈·토픽·Domain·QoS를 선택합니다.
- `definitions/`에 메시지 XML을 추가하면 C#·C++ 모듈과 패키지를 자동 생성합니다([입력 규칙](docs/build.md#xml-추가로-메시지-패키지-만들기)).
- 한 프로세스에서 여러 연결을 독립적으로 사용하며 종료 시 정리는 시간 제한이 있습니다.
- DDSSim 메시지 수동 송수신 확인용 CLI(`cli/csharp`, `cli/cpp`).
- 폐쇄망용 오프라인 빌드 패키징: 소스 ZIP, 오프라인 도구, Rocky Linux 빌더 이미지.

## 구조

```mermaid
flowchart LR
  XML[definitions/*.xml<br/>메시지 + qos_profiles.xml] --> GEN[tools/codegen]
  GEN --> CS[DDS_Nuget<br/>C# 코어 + 모듈]
  GEN --> CPP[DDSCPP<br/>C++ 코어 + 모듈]
  CS --> RTI[(RTI Connext DDS 7.3.1)]
  CPP --> RTI
  CLI[cli/csharp · cli/cpp] --> CS
  CLI --> CPP
```

| 경로 | 설명 |
|---|---|
| `definitions/` | 메시지 스키마와 공통 `qos_profiles.xml` |
| `DDS_Nuget/`, `DDSCPP/` | C#·C++ 라이브러리와 테스트(하위 모듈) |
| `cli/` | CLI와 상호 송수신 검증 |
| `tools/codegen/` | 공통 XML 탐색·검증·코드 생성 |
| `tools/build/`, `tools/docker/` | 빌드 구현과 Docker 검증 |
| `offline-tools/` | 폐쇄망 설치 도구·이미지·NuGet 의존성 |
| `docs/` | 모든 상세 안내서 |

## 빠른 시작

Windows에서는 PowerShell 7(`pwsh`)을 사용하십시오.

```powershell
git clone --recurse-submodules https://github.com/saturnone1/DDSClient.git
cd DDSClient
.\build.ps1 -Doctor                              # 준비 상태 점검
.\build.ps1 -Target Windows
.\build.ps1 -Target Linux -RockyVersion 9.7      # Docker 필요
```

이미 clone했다면 `git submodule update --init --recursive`로 하위 저장소를 받으십시오. 폐쇄망에는 소스 ZIP(`./create-source-package.ps1`)을 사용합니다. 설치 파일·빌더 이미지는 Git에 포함되지 않습니다. 기본 연결은 domain 0의 실제 RTI이며 Discovery는 QoS XML에서 설정합니다.

문서: [빌드·폐쇄망 배포](docs/build.md) · [연결·송수신 설정](docs/configuration.md) · [C# 사용법](docs/csharp.md) · [C++ 사용법](docs/cpp.md) · [CLI·Kubernetes](docs/cli.md) · [구조·API 대응](docs/architecture.md) · [외부 구성요소 고지](THIRD-PARTY-NOTICES.md)

## 요구 환경

- PowerShell 7, Visual Studio x64 C++ 도구(Windows), .NET 9 SDK, CMake, Python
- 별도 라이선스의 RTI Connext DDS 7.3.1(포함되지 않음)
- Windows에서 Linux 빌드 시 Docker

## 라이선스

저장소에 라이선스 파일이 없어 기본적으로 모든 권리가 소유자에게 있습니다. RTI Connext DDS와 오프라인 설치 파일(.NET, CMake, Python, Rocky Linux 이미지)은 각자의 약관을 따르는 서드파티 소프트웨어이며, 오프라인 패키지를 재배포하기 전에 [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md)를 확인하십시오.
