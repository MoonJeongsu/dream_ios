# 코드 리뷰 노트 — 달빛 비결 iOS (2026-08-15)

TestFlight 1.0.0 (1) 업로드 시점 기준. 수정은 아직 반영하지 않았고, 다음 빌드 전 반영 권장 순서로 정리.

## 심각 — 다음 빌드 전 수정 권장

### 1. 개발 지역이 ko → en으로 바뀜
`xcodegen generate`가 Info.plist를 재생성하면서 `CFBundleDevelopmentRegion`이 하드코딩 `ko`에서
`$(DEVELOPMENT_LANGUAGE)`로 바뀌었는데, `project.yml`에 `developmentLanguage` 설정이 없어 기본값 **en**이 된다.

- 영향: 시스템 UI(권한 알림, 편집 메뉴 등)가 영어로 폴백. App Store Connect가 첫 바이너리에서
  기본 언어를 영어로 추론할 수 있어 스토어 메타데이터 수동 교정 필요.
- 수정: `project.yml`의 `options:`에 `developmentLanguage: ko` 추가.

### 2. `LSRequiresIPhoneOS` 키 유실
plist 재생성 과정에서 삭제됐고 저장소 어디에서도 다시 설정되지 않는다. iOS 앱 필수 문서화 키.

- 영향: 업로드 검증에서 IPA가 거부될 수 있음 (이번 업로드는 통과했지만 필수 키가 빠진 상태).
- 수정: `project.yml`의 `info.properties`에 `LSRequiresIPhoneOS: true` 추가.

### 3. 커밋된 Info.plist가 project.yml과 불일치
orientation 키가 `project.yml`에는 있지만 재생성된 plist는 워킹트리에만 있고 커밋되지 않았다.
xcodegen이 매 실행마다 이 추적 파일을 덮어쓴다.

- 영향: fresh clone에서 빌드 스크립트 실행 시마다 추적 파일이 dirty해지고,
  커밋된 plist만 읽으면 orientation 미설정으로 오판.
- 수정: plist를 project.yml 변경과 함께 커밋하거나, 생성 산출물로 보고 gitignore 처리.

### 4. `UIApplicationSupportsIndirectInputEvents` 키 유실
plist 재생성으로 삭제됨. iPad 트랙패드/마우스의 네이티브 포인터 입력 옵트인.

- 영향: 포인터 스크롤이 터치 호환 모드(시뮬레이트된 드래그)로 처리되어 동작 저하.
- 수정: `info.properties`에 `UIApplicationSupportsIndirectInputEvents: true` 추가.

## 개선 — 여유 있을 때

### 5. 업로드 시 불필요한 이중 export
`--upload` 경로에서 같은 아카이브로 `exportArchive`를 두 번(export → upload) 실행하는데,
upload 경로는 첫 export 산출물을 전혀 쓰지 않는다. (ebook_ios 스크립트에도 동일 패턴)

- 영향: 릴리즈마다 재서명·패키징 2회. 불필요한 첫 패스의 일시적 실패가 `set -e`로 릴리즈 중단.
- 수정: `--upload`일 때 export 패스 생략.

### 6. 죽은 `INFOPLIST_KEY_*` 설정 잔존
`INFOPLIST_FILE` 지정 상태에서는 `INFOPLIST_KEY_*` 빌드 설정 5줄이 적용되지 않는다
(이번 orientation 버그의 원인). 값만 `info.properties`로 복제되고 원본은 남아 있다.

- 영향: 향후 이 설정을 수정하면 조용히 무시되어 같은 부류의 버그 재발.
- 수정: `project.yml` settings의 `INFOPLIST_KEY_*` 5줄 삭제, `info.properties`로 일원화.

### 7. ExportOptions plist 중복
`ExportOptions.plist`와 `ExportOptions-upload.plist`가 destination 한 줄만 다른 사본.
(ebook_ios에도 동일 페어 존재 — 합계 4벌)

- 수정: 단일 템플릿 유지, 스크립트에서 `plutil -replace destination`으로 파생.

### 8. ASC 인증 정보 하드코딩 중복
API 키 ID·Issuer·경로가 dream/ebook 두 저장소 스크립트에 동일하게 하드코딩.

- 영향: 키 회전 시 두 저장소를 모두 갱신해야 하며 누락 시 업로드 시점에 인증 실패.
- 수정: `~/.appstoreconnect/` 아래 공유 설정 파일에서 읽도록 통합.

### 9. .gitignore 중복 항목
`build-archive/`가 두 번, `build/`는 기존 규칙과 중복. 런타임 영향 없음. 정리만 필요.
