# 3부: SLAM 실습 (40분)

## 🎯 학습 목표

- SLAM 패키지 설정 및 실행
- 실제 로봇의 움직임을 통한 맵 생성
- 생성된 맵 저장 및 검증
- SLAM 파라미터 이해 및 튜닝

---

## 📋 SLAM 실습 개요

이 섹션에서는 **SLAM Toolbox**를 이용하여 TurtleBot이 Gazebo 환경에서 맵을 생성하는 실습을 합니다.

### 실습 구성
1. Gazebo에서 TurtleBot 시뮬레이션 실행
2. SLAM 노드 실행
3. RVIZ에서 실시간 맵 시각화
4. 로봇을 수동으로 제어하여 맵 생성
5. 생성된 맵 저장

### 소요 시간
약 40분 (실습 30분 + 분석 10분)

---

## 🚀 Step 1: Gazebo 시뮬레이션 시작 (5분)

### 1️⃣ 터미널 1 열기
```bash
# 새 터미널을 열고 다음 명령 실행
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger

# Gazebo에서 TurtleBot 월드 시뮬레이션 시작
ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py
```

**예상 출력**:
```
[INFO] [launch]: All log files can be found below /home/user/.ros/log/...
[INFO] [gazebo_ros_init-1]: process started with pid [1234]
...
[gazebo_gui-1] [INFO] [gazebo_gui]: Loaded plugin with name "CameraPlugin"
[gazebo_gui-1] [INFO] [gazebo_gui]: Loaded plugin with name "UserCameraPlugin"
```

### ✅ 확인 사항
- [ ] Gazebo 창이 열림
- [ ] TurtleBot3(작은 빨간 로봇)이 보임
- [ ] 사각형 월드가 표시됨

---

## 🚀 Step 2: SLAM 노드 실행 (5분)

### 1️⃣ 터미널 2 열기
```bash
# 새 터미널을 열고 다음 명령 실행
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger

# SLAM Toolbox 실행
ros2 launch turtlebot3_slam slam.launch.py slam_params_file:=slam_params.yaml
```

**SLAM 패키지에 포함된 파라미터 파일**:
```bash
# 기본 파라미터 파일 위치
/opt/ros/humble/share/turtlebot3_slam/config/slam_params.yaml
```

### 예상 출력
```
[INFO] [launch]: All log files can be found below...
[INFO] [async_slam_toolbox_node-1]: process started with pid [2345]
[async_slam_toolbox_node-1] [INFO] [slam_toolbox]: Initializing SLAM Toolbox in ASYNC mode
[async_slam_toolbox_node-1] [INFO] [slam_toolbox]: Solver plugins to load: solver_plugins
```

### ✅ 확인 사항
- [ ] SLAM Toolbox가 시작됨
- [ ] 오류 메시지가 없음

---

## 🚀 Step 3: RVIZ 시각화 실행 (5분)

### 1️⃣ 터미널 3 열기
```bash
# 새 터미널을 열고 다음 명령 실행
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger

# RVIZ 실행
rviz2
```

### 2️⃣ RVIZ 설정

RVIZ 창이 열리면:

**① Global Options 설정**
- Left Panel → "Global Options"
- Fixed Frame: `map`으로 변경
  - (드롭다운을 `base_footprint`에서 `map`으로 변경)

**② 데이터 표시 추가**

`Add` 버튼을 클릭하고 다음을 추가:

1. **By topic → /scan → LaserScan**
   - 설명: 로봇의 LiDAR 센서 데이터
   - 색상: 흰색 점으로 표시됨

2. **By topic → /map → Map**
   - 설명: SLAM이 생성한 맵
   - 색상: 흑백 격자로 표시됨

3. **By topic → /tf → TF**
   - 설명: 로봇의 위치와 자세
   - 색상: 빨간색(X), 초록색(Y), 파란색(Z) 축

**③ Display 설정**
- Left Panel에서 각 Display의 설정 조정:
  - **Map**: Size (1.0으로 유지)
  - **LaserScan**: Size (0.05로 설정하여 선명하게)
  - **TF**: Show Names 체크

### 최종 RVIZ 화면
```
┌─────────────────────────────────┐
│        RVIZ 메인 뷰             │
│                                 │
│      [맵이 여기 표시됨]          │
│    [로봇 위치: 화살표로 표시]    │
│    [LiDAR 스캔: 흰색 점들]       │
│                                 │
└─────────────────────────────────┘

왼쪽 패널:
  ✓ Global Options (Fixed Frame: map)
  ✓ LaserScan
  ✓ Map
  ✓ TF
```

---

## 🕹️ Step 4: 로봇 제어 및 맵 생성 (20분)

### 1️⃣ 로봇 이동 명령 보내기

터미널 4를 새로 열어서 다음을 실행:

```bash
# 새 터미널 4 열기
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger

# Teleop (원격 제어) 노드 실행
ros2 run turtlebot3_teleop teleop_keyboard
```

### 2️⃣ 키보드로 로봇 제어

```
제어 안내:
  w: 전진
  s: 후진
  a: 좌회전
  d: 우회전
  space: 정지

예시:
  w w w (3초 전진)
  a a a a (좌회전)
  w w (전진)
  d d d d (우회전)
  w w w (전진)
```

### 3️⃣ 효과적인 맵 생성 전략

**최적의 주행 패턴**:
```
1️⃣ 직진: 로봇을 직선으로 이동 (왕복)
   - 효과: 맵의 길이 확장
   - 시간: 20초

2️⃣ 회전: 로봇을 회전시키며 주변 스캔 (360도)
   - 효과: 맵의 상세도 증가
   - 시간: 15초

3️⃣ 나선형: 점진적으로 원을 그리며 이동
   - 효과: 전체 환경 커버
   - 시간: 15초

4️⃣ 루프: 같은 장소로 돌아오기
   - 효과: 루프 폐쇠 감지 및 맵 보정
   - 시간: 10초
```

### 4️⃣ 실제 실습 시나리오 (20분)

**시나리오**: 로봇을 제어하여 Gazebo 환경 전체를 탐사

```
Phase 1: 기본 직진 (3분)
  - w를 여러 번 눌러 앞으로 이동
  - RVIZ에서 맵이 점진적으로 확장되는 것을 관찰
  - 장애물(벽) 주변에 검은색 영역이 나타남

Phase 2: 회전 및 상세 스캔 (3분)
  - space를 눌러 정지
  - a와 d를 번갈아 눌러 로봇 회전
  - 맵의 디테일이 증가하는 것을 확인

Phase 3: 전체 탐사 (10분)
  - 위의 패턴을 조합하여 전체 월드 탐사
  - 특히 각 모서리와 모든 벽을 방문하도록 주의
  - RVIZ의 맵이 점점 완성되는 것을 관찰

Phase 4: 루프 폐쇠 (4분)
  - 같은 장소로 돌아오기
  - SLAM이 이전 스캔과 비교하여 맵 자동 보정
  - 맵이 갑자기 "뛰어"보일 수 있음 (정상)
```

### 📊 RVIZ 실시간 변화 관찰

```
초기 상태 (0초):
├─ 맵: 비어있음 (검은색)
├─ 로봇: 중앙에 표시
└─ LiDAR: 주변만 스캔

진행 중 (5분):
├─ 맵: 부분적으로 채워짐
├─ 로봇 궤적: 경로가 표시됨 (선)
└─ LiDAR: 새로운 영역의 장애물 탐지

완성 (15분):
├─ 맵: 전체 환경이 상세하게 표시됨
├─ 로봇 궤적: 복잡한 경로 표시
└─ LiDAR: 모든 벽과 장애물 포함
```

---

## 💾 Step 5: 맵 저장하기 (5분)

로봇이 충분한 맵을 생성했으면, 맵을 저장합니다.

### 1️⃣ 터미널 5 열기
```bash
# 새 터미널을 열고 다음 명령 실행
source /opt/ros/humble/setup.bash

# 맵 저장 명령
ros2 run nav2_map_server map_saver_cli -f ~/my_map
```

### 예상 출력
```
[INFO] [map_saver]: Saving map from 'map' topic to 'map_name' file
[INFO] [map_saver]: Map saved!
```

### 2️⃣ 저장된 파일 확인
```bash
# 홈 디렉토리에서 맵 파일 확인
ls ~/*.pgm ~/*.yaml

# 예상:
# /home/user/my_map.pgm  (이미지 파일)
# /home/user/my_map.yaml (설정 파일)
```

### 3️⃣ 저장된 맵 파일 설명

**my_map.pgm** (이미지 파일):
```
흰색(255): 자유 공간 (로봇이 지나갈 수 있음)
검은색(0): 장애물 (로봇이 지나갈 수 없음)
회색(128): 미탐사 영역 (센서 데이터 없음)
```

**my_map.yaml** (메타데이터):
```yaml
image: my_map.pgm           # 맵 이미지 파일명
mode: trinary              # 맵 모드
resolution: 0.05           # 1픽셀 = 5cm
origin: [-10.0, -10.0, 0.0] # 맵의 원점 좌표
negate: 0                  # 색상 반전 여부
thresh_free: 196           # 자유 공간 임계값
thresh_occupied: 65        # 장애물 임계값
```

---

## 🔍 Step 6: 생성된 맵 분석 (5분)

### 1️⃣ 맵 시각화
```bash
# GIMP이나 eog로 맵 이미지 열기
eog ~/my_map.pgm

# 또는
display ~/my_map.pgm  # ImageMagick
```

### 2️⃣ 맵 품질 평가

생성된 맵을 다음 기준으로 평가:

| 평가 항목 | 좋음 | 보통 | 나쁨 |
|---------|------|------|------|
| **완성도** | 환경의 80% 이상 | 60-80% | 60% 미만 |
| **정렬성** | 벽이 정렬됨 | 약간 휜 부분 | 매우 휨 |
| **일관성** | 겹침 없음 | 약간의 겹침 | 심각한 겹침 |
| **노이즈** | 없음 | 약간 | 많음 |

### 3️⃣ 맵 개선 방법

**만약 맵이 좋지 않다면**:
1. **더 천천히 이동**: 빠른 움직임은 센서 데이터 손실 야기
2. **더 많이 회전**: 360도 회전으로 상세도 증가
3. **루프 폐쇠 충분히**: 같은 장소를 여러 번 방문
4. **SLAM 파라미터 조정**: 다음 섹션 참고

---

## ⚙️ SLAM 파라미터 이해

### slam_params.yaml 파일 위치
```bash
/opt/ros/humble/share/turtlebot3_slam/config/slam_params.yaml
```

### 주요 파라미터

```yaml
# 1. 스캔 매칭
scan_matching:
  max_beams: 300              # LiDAR 빔 수 (적을수록 빠름)
  max_range: 35.0             # LiDAR 최대 거리 (m)
  
# 2. 루프 폐쇄
loop_closure:
  loop_search_max_distance: 3.0  # 루프 폐쇠 감지 거리 (m)
  
# 3. 최적화
optimizer:
  max_iterations: 20          # 반복 횟수 (많을수록 정확)
  
# 4. 필터링
filters:
  max_voxels: 10000           # 포인트 클라우드 최대 포인트
```

### 성능 조정

**빠른 SLAM 원할 때**:
```yaml
max_beams: 150
max_iterations: 5
```

**정확한 SLAM 원할 때**:
```yaml
max_beams: 500
max_iterations: 40
```

---

## ✨ 핵심 정리

| 단계 | 설명 | 확인 사항 |
|------|------|---------|
| 1️⃣ Gazebo 실행 | 시뮬레이션 환경 시작 | 로봇이 보이는가? |
| 2️⃣ SLAM 시작 | SLAM Toolbox 활성화 | 오류 없는가? |
| 3️⃣ RVIZ 시작 | 시각화 도구 실행 | 맵이 표시되는가? |
| 4️⃣ 로봇 제어 | 키보드로 로봇 이동 | 맵이 증가하는가? |
| 5️⃣ 맵 저장 | 생성된 맵 파일 저장 | .pgm 파일이 생성되었는가? |

---

## ❓ FAQ

**Q1: RVIZ에 맵이 안 보여요**
```
A: 1. Fixed Frame을 'map'으로 확인
   2. Display의 Map이 활성화되었는지 확인
   3. SLAM 노드가 실행 중인지 확인 (ros2 topic echo /map)
```

**Q2: 맵이 뒤틀려 보여요**
```
A: 1. 루프 폐쇠를 기다리세요 (같은 장소 재방문)
   2. 로봇 이동 속도를 줄이세요
   3. LiDAR 데이터가 정상인지 확인하세요
```

**Q3: 맵 저장이 안 돼요**
```
A: 1. 저장 경로 권한 확인: chmod 755 ~/
   2. SLAM이 여전히 실행 중인지 확인
   3. 명령: map_saver_cli의 경로 확인
```

**Q4: RVIZ가 느려요**
```
A: 1. Display 개수 줄이기
   2. 다른 무거운 프로그램 종료
   3. LaserScan의 "decay time" 설정으로 점 개수 제한
```

---

**다음**: [4부: 네비게이션](04_navigation.md)
