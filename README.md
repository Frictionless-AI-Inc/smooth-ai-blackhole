# smooth-ai-blackhole

Smooth AI에서 번들링하는 **BlackHole 가상 오디오 드라이버의 fork**.

GPL-3.0 컴플라이언스를 위해 별도 public git repo로 분리 관리한다.
이 폴더는 향후 `github.com/<org>/smooth-ai-blackhole` 같은 public repo로 push됨.

## Upstream
- 원본: https://github.com/ExistentialAudio/BlackHole
- 라이선스: GPL-3.0
- Fork 베이스 버전: TBD (예: v0.6.1)

## 변경 사항 (예정)
- `kDriver_Name`: "SmoothAI Microphone"
- `kPlugIn_BundleID`: `com.smoothai.driver.mic`
- `kPlugIn_Icon`: SmoothAI 아이콘
- 기타 브랜딩 상수

## 빌드 산출물 사용처
빌드한 `.driver` 번들은 `smooth-ai-electron`의 인스톨러에서 osascript로 `/Library/Audio/Plug-Ins/HAL/` 에 설치된다.

상세 통합 계획: `smooth-ai-electron/plans/blackhole.md`
# smooth-ai-blackhole
