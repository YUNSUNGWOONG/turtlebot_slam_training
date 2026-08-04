# 🚀 TurtleBot SLAM 실습 - 빠른 시작 가이드

## ⏱️ 소요 시간: 120분

---

## 📌 1단계: 환경 설정 (15분)

### 1.1 ROS 2 Humble 환경 로드
```bash
# 터미널에서 실행
source /opt/ros/humble/setup.bash

# 영구 설정 (선택)
echo 'source /opt/ros/humble/setup.bash' >> ~/.bashrc
echo 'export TURTLEBOT3_MODEL=burger' >> ~/.bashrc
source ~/.bashrc
```

### 1.2 필수 패키지 설치
```bash
# TurtleBot3 및 SLAM 패키지
sudo apt-get install -y \
  ros-humble-turtlebot3-simulations \
  ros-humble-slam-toolbox \
  ros-humble-nav2-bringup

# 설치 확인
ros2 pkg list | grep turtlebot3
ros2 pkg list | grep slam
```

### 1.3 TurtleBot3 모델 확인
```bash
echo $TURTLEBOT3_MODEL
# 출력: burger
```

---

## 🎯 2단계: SLAM 실습 (40분)

### 방법 A: 자동 실행 (권장)
```bash
# 실행 스크립트에 권한 부여
chmod +x scripts/run_slam.sh

# 실행
./scripts/run_slam.sh
```

**자동으로 열리는 것**:
1. ✅ Gazebo 시뮬레이션
2. ✅ SLAM Toolbox
3. ✅ RVIZ 시각화
4. ✅ Teleop (원격 제어)

### 방법 B: 수동 실행

**터미널 1: Gazebo**
```bash
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger
ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py
```

**터미널 2: SLAM**
```bash
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger
ros2 launch turtlebot3_slam slam.launch.py slam_params_file:=slam_params.yaml
```

**터미널 3: RVIZ**
```bash
source /opt/ros/humble/setup.bash
rviz2
```

**RVIZ 설정**:
- Global Options → Fixed Frame: `map`
- Add → By topic → `/scan` (LaserScan)
- Add → By topic → `/map` (Map)
- Add → By topic → `/tf` (TF)

**터미널 4: Teleop**
```bash
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger
ros2 run turtlebot3_teleop teleop_keyboard
```

### 2.1 로봇 제어 (20분)

```
키보드 제어:
  w: 전진
  s: 후진
  a: 좌회전
  d: 우회전
  space: 정지
```

**효과적인 맵 생성 패턴** (20분):
```
1️⃣ 직진 (3분): w를 여러 번 눌러 앞으로 이동
2️⃣ 회전 (3분): a, d를 번갈아 눌러 360도 회전
3️⃣ 탐사 (10분): 전체 환경 탐사하기
4️⃣ 루프 폐쇠 (4분): 같은 장소로 돌아오기
```

### 2.2 맵 저장 (5분)

**터미널 5: 맵 저장**
```bash
source /opt/ros/humble/setup.bash
ros2 run nav2_map_server map_saver_cli -f ~/my_map
```

**저장 확인**:
```bash
ls -la ~/my_map.*
# my_map.pgm (이미지)
# my_map.yaml (설정)
```

---

## 🗺️ 3단계: 네비게이션 (30분)

### 3.1 네비게이션 시작

**자동 실행** (권장):
```bash
chmod +x scripts/run_navigation.sh
./scripts/run_navigation.sh
```

**수동 실행**:

**터미널 1: Gazebo** (SLAM 없이)
```bash
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger
ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py
```

**터미널 2: 맵 서버**
```bash
source /opt/ros/humble/setup.bash
ros2 run nav2_map_server map_server --ros-args -p yaml_filename:=~/my_map.yaml
```

**터미널 3: AMCL**
```bash
source /opt/ros/humble/setup.bash
ros2 run nav2_amcl amcl --ros-args -p use_sim_time:=true
```

**터미널 4: Nav2**
```bash
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger
ros2 launch nav2_bringup navigation_launch.py use_sim_time:=true map:=~/my_map.yaml
```

**터미널 5: RVIZ**
```bash
source /opt/ros/humble/setup.bash
rviz2
```

### 3.2 자율주행 제어 (25분)

#### RVIZ 설정
1. Fixed Frame: `map`으로 변경
2. Add → By topic → `/map` (지도)
3. Add → By topic → `/scan` (센서)
4. Add → By topic → `/tf` (로봇 위치)

#### 1️⃣ 초기 위치 설정 (5분)
```
RVIZ 메뉴 → "2D Pose Estimate" 선택
→ 맵에서 로봇의 현재 위치 클릭
→ 화살표로 로봇 방향 표시
```

#### 2️⃣ 목표 지점 설정 (20분)
```
RVIZ 메뉴 → "Nav2 Goal" 선택
→ 맵에서 목표 위치 클릭
→ 화살표로 최종 방향 표시
→ 로봇 자동 주행!
```

**관찰 포인트**:
- 회색/초록 경로: 전체 경로 계획
- 빨간 경로: 현재 실행 중인 경로
- 터미널 로그: 진행 상황 표시

#### 3️⃣ 여러 목표 연속 설정
```
목표1 도달 → 목표2 설정 → 주행
목표2 도달 → 목표3 설정 → 주행
(반복)
```

---

## 📊 예상 시간표

| 구간 | 시간 | 활동 |
|------|------|------|
| 1부 | 15분 | 환경 설정 + 패키지 설치 |
| 2부 | 40분 | SLAM 실행, 로봇 제어, 맵 생성 |
| 3부 | 30분 | 네비게이션, 자율주행 |
| 4부 | 15분 | 복습 및 Q&A |
| **총** | **120분** | |

---

## ✅ 체크리스트

### 환경 설정 완료
- [ ] ROS 2 설치 및 로드
- [ ] TurtleBot3 패키지 설치
- [ ] SLAM 패키지 설치
- [ ] TURTLEBOT3_MODEL=burger 설정

### SLAM 실습 완료
- [ ] Gazebo에 로봇이 보임
- [ ] SLAM이 실행 중
- [ ] RVIZ에 맵이 표시됨
- [ ] 로봇 제어 (Teleop)로 주행 가능
- [ ] 맵 저장 성공

### 네비게이션 완료
- [ ] 맵 서버 실행 성공
- [ ] AMCL이 로봇 위치 추정
- [ ] 2D Pose Estimate로 초기 위치 설정 가능
- [ ] Nav2 Goal로 자동 주행 가능
- [ ] 로봇이 목표까지 안전하게 이동

---

## 🆘 문제 해결

### "ros2: command not found"
```bash
source /opt/ros/humble/setup.bash
```

### "Package not found"
```bash
sudo apt-get install ros-humble-turtlebot3-simulations
```

### Gazebo가 안 열림
```bash
sudo apt-get install gazebo
```

### RVIZ에 맵이 안 보임
1. Global Options → Fixed Frame: `map` 확인
2. Add → By topic → `/map` 추가
3. SLAM이 실행 중인지 확인

### 로봇이 네비게이션 목표로 안 가
1. 초기 위치를 다시 설정 (2D Pose Estimate)
2. 네비게이션 스택이 모두 실행 중인지 확인
3. 목표 위치가 맵 내에 있는지 확인

더 자세한 트러블슈팅은 [05_troubleshooting.md](05_troubleshooting.md)를 참고하세요.

---

## 📚 추가 학습 자료

- **[01_theory.md](01_theory.md)** - SLAM 이론
- **[02_setup_environment.md](02_setup_environment.md)** - 환경 설정 상세
- **[03_slam_practice.md](03_slam_practice.md)** - SLAM 실습 상세
- **[04_navigation.md](04_navigation.md)** - 네비게이션 상세
- **[05_troubleshooting.md](05_troubleshooting.md)** - 문제 해결

---

## 🎓 학습 완료 후

축하합니다! 이제 당신은:
- ✅ SLAM의 기초 이해
- ✅ 실제 로봇 시뮬레이션 경험
- ✅ 맵 생성 및 저장 가능
- ✅ 자율주행 네비게이션 구현

**다음 단계**:
1. 실제 TurtleBot3 하드웨어로 실습
2. 다른 환경(Turtlebot House, Small House 등)에서 SLAM 실습
3. SLAM 파라미터 튜닝으로 성능 개선
4. Visual SLAM (카메라 기반) 학습

---

**질문이나 피드백은 언제든지!** 🚀
