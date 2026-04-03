# FC Online Data Center (Flutter)

FC Online **구단주 닉네임 기반 전적/경기/선수 스탯 분석 앱**  
Nexon Open API로 유저 ID → 매치 목록 → 매치 상세를 수집하고, 승/패 비교, 선수 스탯(단일 경기/평균), 유저 간 스탯 비교까지 제공합니다.

---

## 주요 기능

### 1) 조회 조건 입력 (lib/main.dart)
- 닉네임 최대 4명 입력
- 경기 종류(matchType) 선택(공식경기/감독모드 등)
- 경기 결과 필터(모든 경기/승/패)
- 경기 수 입력
- **최근 조회 닉네임 저장/불러오기(SharedPreferences)** + 메모리 초기화

### 2) 경기 데이터 수집/요약 (lib/secondScreen.dart)
- 닉네임 → **ouid 조회**
- ouid → **matchId 리스트 수집**
- matchId → **match-detail 조회**
- 조회 결과 기반 **승/패/지표 계산** 및 화면 제공
- 닉네임별 matchId/상세 데이터 캐싱(Map)

### 3) 선수 스탯 (단일 경기) (lib/playersStats.dart)
- 특정 경기 선택(시간/상대/결과 정보 기반)
- 포지션 버튼 UI로 선수 선택
- 골/어시/슛/패스/드리블/수비 등 지표 + 성공률 계산

### 4) 선수 스탯 (평균) (lib/StatsofMatches.dart)
- 여러 경기에서 선수별 스탯 누적 → **평균/성공률 계산**
- 평균 평점 기준 정렬 등 요약 제공

### 5) 유저 간 스탯 비교 (lib/value_compare.dart)
- 유저 2명 선택 → 주요 지표 차이 계산/표시(색상으로 차이 강조)

### 6) 승 vs 패 비교 (lib/comparison.dart)
- 한 유저의 승리 경기 vs 패배 경기 평균 지표 비교

### 7) 공통/광고/유틸 (lib/function.dart)
- spid/포지션 메타 데이터 로딩(getName, getPosition)
- 로딩 다이얼로그/텍스트 처리 등 유틸
- Google Mobile Ads 배너(FullWidthBannerAd, AdManager)

---

## 사용 API
- 유저 ID: `https://open.api.nexon.com/fconline/v1/id?nickname=...`
- 유저 매치 목록: `https://open.api.nexon.com/fconline/v1/user/match?ouid=...`
- 매치 상세: `https://open.api.nexon.com/fconline/v1/match-detail?matchid=...`
- 메타:
    - spid: `https://open.api.nexon.com/static/fconline/meta/spid.json`
    - 포지션: `https://open.api.nexon.com/static/fconline/meta/spposition.json`

헤더:
- `x-nxopen-api-key: <API_KEY>`

---

## 실행

```bash
flutter pub get
cp .env.example .env
flutter run --dart-define-from-file=.env
```

## 환경 변수 (필수)

앱은 컴파일 타임 `API_KEY`를 사용합니다. 다음 중 하나를 사용하세요.

```bash
# 1) 개별 define
flutter run --dart-define=API_KEY=your_nexon_api_key

# 2) 파일 기반 define
cp .env.example .env
flutter run --dart-define-from-file=.env
```

`.env`는 로컬 전용 파일로 유지하고 커밋하지 않습니다.
