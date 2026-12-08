# GAF — Guild And Friends status frame

> **제작자**: Fryhgo · **인터페이스**: `16001` (WoW Forever) / `120100`, `120105` (Retail) · **CurseForge**: [GAF — Guild And Friends status frame](https://www.curseforge.com/wow/addons/gaf-guild-and-friends-status-frame)  
> [English](../README.md) | [Français](README.fr.md) | [Español](README.es.md) | [Deutsch](README.de.md) | [Português](README.pt.md) | [Italiano](README.it.md) | [Русский](README.ru.md) | **한국어** | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md)

편집 모드를 지원하는 가볍고 독립적인 **길드 & 친구** 상태 바입니다. **Blizzard 기본값**, **다크 스타일**, **다크 버튼** 테마와 `LibSharedMedia-3.0` 글꼴, 안전한 클릭 처리를 제공합니다.

## 주요 기능
- **표시 모드**: **둘 다 (길드 및 친구)**, **길드만**, **친구만** 선택 가능 (길드가 없으면 자동으로 **친구**만 중앙 표시).
- **편집 모드**: 바에서 `Ctrl + 우클릭` 시 GAF가 자동 선택된 상태로 편집 모드 열기; `Ctrl + 드래그`로 직접 이동.
- **메시지 카운터**: **둘 다 (빨강 + 주황)** *(기본값)*, **읽지 않음 (빨강)**, **내 마지막 메시지 이후 (주황)** 및 색상 커스텀, **모든 표시된 대화 탭 감지** (분리된 창 포함), **중복 필터** (`1분` 기본), **내 메시지 후 도배 방지** (`5초`~`60초`), **장기 미접속 알림** (`30분`~`48시간+`).
- **5가지 은은한 알림 애니메이션 & 투명도 필터**: **하단 발광**, **내부 발광**, **무지개빛 쉬머**, **테두리 맥박**, **부드러운 호흡** 스타일 및 최대 투명도(`10%`~`100%`), **페이드 부드러움 필터** (`빠름` / `부드럽게` / `매우 부드럽게`).
- **은은한 알림 사운드**: 내장 `SoundKit` 알림음 12종(및 `LibSharedMedia-3.0`)과 채널 필터(`둘 다` / `길드만` / `친구만`).
- **4개 기본 옵션 탭**: `/gaf` 설정창이 10개 언어의 Blizzard 4개 탭(**일반**, **프레임 및 색상**, **메시지 및 탭**, **소리**)으로 깔끔하게 구성되었습니다.
- **상세 툴팁**: 메시지 수 및 접속 중인 길드원 목록(`없음` / `5` / `10` / `20`, **직업 색상**, **레벨**, **자리 비움/다른 용무 중 아이콘**).
- **프로필 및 저장**: 캐릭터별 프로필(`이름-서버`), 프로필 복사 및 **저장** / **불러오기**.

## 명령어 및 단축키
- `/gaf` 또는 **`Ctrl + Shift + 클릭`** — 옵션 열기
- `/gaf edit` 또는 **`Ctrl + 우클릭`** — 편집 모드 열기
- `/gaf on` / `off`, `blizz`, `test`, `testreset`, `save`, `recall`, `reset`
- **`Shift + 우클릭`** — 카운터 `0`으로 초기화
- **`Alt + 좌/우클릭` (길드)** — 길드 인사 전송 (옵션에서 비활성화 가능)

## 연동 플러그인
- `GuildAndFriendsStatusFrame_EllesmereUI` · `GuildAndFriendsStatusFrame_DaylightUI` · `GuildAndFriendsStatusFrame_PrettyTooltip`

## 스크린샷

| Blizzard 기본값 | 다크 스타일 | 다크 버튼 |
| :---: | :---: | :---: |
| ![Blizzard](screenshots/blizzard-frame.png) | ![다크 스타일](screenshots/dark-style.png) | ![다크 버튼](screenshots/dark-button.png) |

| 카운터 및 툴팁 | 편집 모드 | 옵션 패널 (`/gaf`) |
| :---: | :---: | :---: |
| ![카운터](screenshots/unread-since-last-sent.png) | ![편집 모드](screenshots/edit-mode.png) | ![옵션](screenshots/option-panel-1.png) |
