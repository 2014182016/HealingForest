# 2026-10-26 pull 및 로컬 작업 보존

- 사용자 요청: origin의 변경을 받고 pull을 막는 충돌 상태 해결.
- 시작: main `5e8d886`, origin/main보다 1커밋 뒤. 기존 merge conflict와 staged 변경 없음.
- 차단 파일: Base.unity와 GameFrameworkPackingConfig.asset. 두 파일의 Git 정규화 해시는 HEAD와 같았으나 작업 트리에 수정으로 표시되어 pull이 차단됨.
- 조치: 수정·미추적 파일 75개를 ZIP과 SHA-256 manifest로 백업. `sites/forest-codex/`의 별도 저장소는 조작하지 않음. 추적 중인 변경만 임시 stash에 저장한 뒤 `git pull --ff-only origin main`, 이어서 stash apply 수행.
- 결과: HEAD와 origin/main 모두 `7b65f265a4bc57c05826e68a39748666eb8ed7ac`, ahead/behind 0/0. 미해결 충돌·staged 변경 0. 새 commit·push 없음.
- 보존 검증: 백업 중 67개 파일 바이트 동일, 6개 줄바꿈만 CRLF로 변환, Base와 패키징 설정 2개는 원격 변경 수신. 예상하지 못한 변경 없음. CampingRestaurant Scene·프레임워크·기획서 보존.
- Editor 확인: CampingRestaurant만 열림, dirty false, Play/compile/import 상태 아님, Console Error 0.
- 수신된 Lua 6개: Editor syntax 검사 성공, 오류 0. 기존 분석 경고·힌트는 유지. 실제 플레이 검증은 수행하지 않음.
- 복원 확인 후 이번 작업의 임시 stash는 제거. 아래 ZIP 백업은 유지.

[로컬 변경 백업](20261026-before-pull/local-changes.zip) · [백업 목록](20261026-before-pull/manifest.json) · [보존 검증](verification.json) · [Lua 진단](lua-diagnostics.json)
