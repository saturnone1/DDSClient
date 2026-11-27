구성요소별 반입 안내

일반 반입: signal-forge + ddsclient + prepare-sources.ps1
자동 빌드 장비를 새로 준비할 때만: runner 추가
기존 GitLab·Harbor를 사용할 때: gitlab과 harbor 폴더는 반입하지 않음

폴더 역할
  signal-forge  앱 소스, Dockerfile, 앱 CI 설정, 앱 Kubernetes 배포 파일, NuGet 피드
  ddsclient     C#·C++ 라이브러리 소스, 메시지 XML, 생성기, 빌드 스크립트
  runner        공식 실행 파일(원본이 있을 때), 로컬 등록·권한 설정 참고 자료
  gitlab        이 PC의 로컬 GitLab 설치·초기화 참고 자료
  harbor        이 PC의 로컬 Harbor 설치·초기화 참고 자료

첫 빌드
1. 같은 상위 폴더에 signal-forge와 ddsclient를 둔다.
2. PowerShell 7에서 ./prepare-sources.ps1을 실행한다.
3. 필요한 SDK·RTI 라이선스·Docker 환경을 준비한다.
4. signal-forge에서 ./eng/prepare-ddsclient.ps1 실행 후 기존 앱 빌드 절차를 따른다.

주의
이 폴더는 소스 복사본이며 Git 이력과 실행 중인 서비스는 포함하지 않는다.
DDSClient를 갱신하면 앱 내부 복사본도 갱신해야 한다. 준비 스크립트는 기존 파일을 덮어쓰지 않는다.
GitLab에서 새 프로젝트를 만들 때는 아래 저장소 연결을 별도로 복원한다.
  signal-forge → dependencies/DDSClient 하위 저장소
  ddsclient → DDSCPP·DDS_Nuget 하위 저장소
현재 .gitmodules의 상대 주소를 사용하려면 같은 GitLab 그룹에 각 저장소를 만든다.
소스 복사본을 git init하는 것만으로 하위 저장소 연결이 자동 복원되지는 않는다.

GitLab·Harbor 설치 파일은 로컬 검증 참고용이며 운영 환경 자동 설치본이 아니다.
토큰, 개인키, 실제 라이선스, 사용자 데이터, Runner config.toml은 포함하지 않는다.
대형 Rocky 빌드 이미지 tar, Windows 설치 프로그램, 실행 이미지 tar는 별도 반입한다.
따라서 이것만으로 모든 신규 PC의 완전 폐쇄망 빌드를 보장하는 전체 번들은 아니다.
