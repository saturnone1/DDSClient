# DDSClient

[한국어](README.ko.md) · **English**

> Typed DDS client libraries for C# (.NET 9) and C++20 on RTI Connext DDS 7.3.1, plus a CLI. Message types are generated from XML definitions into independent modules, so adding a schema never requires rebuilding the core.

![.NET](https://img.shields.io/badge/.NET-9-512BD4)
![C++](https://img.shields.io/badge/C%2B%2B-20-00599C)
![RTI Connext DDS](https://img.shields.io/badge/RTI%20Connext%20DDS-7.3.1-0F6CBD)
![Build](https://img.shields.io/badge/build-Windows%20%7C%20Rocky%209.7%20%7C%2010.0-lightgrey)

This is the parent repository. It owns the shared XML definitions, code generators, CLI, offline tooling and all detailed documentation; the C# and C++ libraries live in the `DDS_Nuget/` and `DDSCPP/` submodules.

## Features

- Common core with message modules (`DDSSim`, `Telemetry`, `Diagnostics`, `NetworkA`, `NetworkB`); each connection chooses modules, topics, domain and QoS.
- Drop an XML file into `definitions/` and the C# and C++ modules and packages are generated automatically ([input rules](docs/build.md)).
- Several independent connections per process, with bounded shutdown cleanup.
- CLI (`cli/csharp`, `cli/cpp`) for manual publish/subscribe checks of DDSSim messages.
- Offline build packaging for air-gapped networks: source ZIP, offline tools and a Rocky Linux builder image.

## Architecture

```mermaid
flowchart LR
  XML[definitions/*.xml<br/>messages + qos_profiles.xml] --> GEN[tools/codegen]
  GEN --> CS[DDS_Nuget<br/>C# core + modules]
  GEN --> CPP[DDSCPP<br/>C++ core + modules]
  CS --> RTI[(RTI Connext DDS 7.3.1)]
  CPP --> RTI
  CLI[cli/csharp · cli/cpp] --> CS
  CLI --> CPP
```

| Path | Purpose |
|---|---|
| `definitions/` | Message schemas and shared `qos_profiles.xml` |
| `DDS_Nuget/`, `DDSCPP/` | C# and C++ libraries and tests (submodules) |
| `cli/` | CLIs and cross-language send/receive tests |
| `tools/codegen/` | Shared XML discovery, validation and code generation |
| `tools/build/`, `tools/docker/` | Build implementation and Docker verification |
| `offline-tools/` | Air-gapped installers, images and NuGet dependencies |
| `docs/` | All detailed guides (Korean) |

## Quick start

On Windows use PowerShell 7 (`pwsh`):

```powershell
git clone --recurse-submodules https://github.com/saturnone1/DDSClient.git
cd DDSClient
.\build.ps1 -Doctor                              # check prerequisites
.\build.ps1 -Target Windows
.\build.ps1 -Target Linux -RockyVersion 9.7      # needs Docker
```

If you already cloned, run `git submodule update --init --recursive`. For air-gapped hosts use the source ZIP (`./create-source-package.ps1`): installers and builder images are not stored in Git. The default connection targets domain 0 on real RTI; discovery is configured in the QoS XML.

Guides (Korean): [build and offline](docs/build.md) · [configuration](docs/configuration.md) · [C#](docs/csharp.md) · [C++](docs/cpp.md) · [CLI and Kubernetes](docs/cli.md) · [architecture](docs/architecture.md) · [third-party notices](THIRD-PARTY-NOTICES.md).

## Requirements

- PowerShell 7, Visual Studio x64 C++ tools (Windows), .NET 9 SDK, CMake, Python
- RTI Connext DDS 7.3.1 with its own license, supplied separately (not bundled)
- Docker for the Windows-hosted Linux build

## License

No license file is present in this repository, so all rights are reserved by the owner by default. RTI Connext DDS and the offline installers (.NET, CMake, Python, Rocky Linux image) are third-party software under their own terms; see [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md) before redistributing the offline package.
