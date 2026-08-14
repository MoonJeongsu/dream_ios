# 달빛 비결 iOS (MoonlightSecret)

Android `moons-dream` 앱의 iOS SwiftUI 네이티브 버전입니다.

## 요구 사항

- macOS + Xcode 15+
- iOS 16.0+
- (선택) [XcodeGen](https://github.com/yonaskolb/XcodeGen)

## 프로젝트 생성 (Mac)

```bash
cd moons-dream-ios
brew install xcodegen   # 미설치 시
xcodegen generate
open MoonlightSecret.xcodeproj
```

XcodeGen 없이 사용하려면 Xcode에서 **App** 프로젝트를 새로 만들고 `MoonlightSecret/` 폴더의 Swift 파일·Resources·Assets.xcassets를 추가하세요.

- **Bundle ID:** `com.moons.dream`
- **Display Name:** 달빛 비결

## 기능

| 탭 | 설명 |
|----|------|
| 꿈해몽 | SQLite 로컬 DB + 키워드 부분 검색 (~4,689건) |
| 손금 | 135개 목록 + JPG 상세 (117장) |
| 토정비결 | 생년월일 입력 → 현재 연도 기준 운세 (코드 미표시) |

## 데이터

Android와 동일한 JSON·이미지를 `MoonlightSecret/Resources/`에 포함합니다.

```
Resources/Data/          dreams.json, lines.json, tojeong_*.json
Resources/LineImages/    line_*.jpg
```

## 개인정보처리방침

`../privacy-ios.html` (Android: `../privacy.html`)

## Android 대비

| 항목 | Android | iOS |
|------|---------|-----|
| UI | Jetpack Compose | SwiftUI |
| DB | Room | SQLite3 |
| 설정 | SharedPreferences | UserDefaults |
| 로직 | TojeongCalculator.kt | TojeongCalculator.swift |

서버·광고·로그인 없음. 모든 처리는 기기 내에서만 수행됩니다.
