# 2부: 환경 설정 (15분)

## 🎯 학습 목표

- ROS 2 Humble 환경에서 TurtleBot3 패키지 설치
- Gazebo 시뮬레이션 환경 구성
- 모든 패키지가 정상 작동하는지 검증

---

## 📋 설치 전 확인

### 1️⃣ ROS 2 Humble 설치 확인

```bash
# ROS 2 설치 여부 확인
source /opt/ros/humble/setup.bash
ros2 --version
# 출력: ROS 2 Humble Hawksbill (릴리스 번호)
```

만약 ROS 2가 설치되지 않았다면:
```bash
# ROS 2 Humble 설치 (Ubuntu 22.04)
curl -sSL https://repo.ros2.org/ros.key | sudo apt-key add -
sudo apt-get update
sudo apt-get install ros-humble-desktop
```

### 2️⃣ 필수 도구 설치

```bash
# ROS 2 개발 도구 설치
sudo apt-get install -y \
  python3-rosdep \
  python3-rosinstall \
  python3-rosinstall-generator \
  python3-wstool \
  python3-colcon-common-extensions

# rosdep 초기화
sudo rosdep init
rosdep update
```

---

## 🚀 TurtleBot3 패키지 설치

### 1️⃣ 기본 패키지 설치

```bash
# TurtleBot3 메타 패키지
sudo apt-get install -y ros-humble-turtlebot3
sudo apt-get install -y ros-humble-turtlebot3-gazebo
sudo apt-get install -y ros-humble-turtlebot3-msgs
sudo apt-get install -y ros-humble-turtlebot3-simulations
```

### 2️⃣ SLAM 패키지 설치

```bash
# SLAM Toolbox (권장)
sudo apt-get install -y ros-humble-slam-toolbox

# 또는 GMapping (대안)
sudo apt-get install -y ros-humble-gmapping
```

### 3️⃣ 네비게이션 패키지 설치

```bash
# Nav2 (네비게이션 스택)
sudo apt-get install -y ros-humble-nav2-bringup
sudo apt-get install -y ros-humble-nav2-map-server
sudo apt-get install -y ros-humble-nav2-costmap-2d
```

### 4️⃣ 시각화 및 기타 도구

```bash
# RVIZ2, Gazebo, 기타 도구
sudo apt-get install -y ros-humble-rviz2
sudo apt-get install -y gazebo
sudo apt-get install -y ros-humble-gazebo-ros-pkg

# 맵 관리 도구
sudo apt-get install -y ros-humble-map-server
sudo apt-get install -y ros-humble-nav2-map-server
```

---

## ⚙️ 환경 변수 설정

### 1️⃣ TurtleBot3 모델 선택

이 강의에서는 **Burger 모델**을 사용합니다.

```bash
# .bashrc 파일에 추가
echo 'export TURTLEBOT3_MODEL=burger' >> ~/.bashrc
source ~/.bashrc

# 설정 확인
echo $TURTLEBOT3_MODEL
# 출력: burger
```

### 2️⃣ ROS 도메인 설정 (멀티 로봇 구분)

```bash
# 기본값은 0 (변경 불필요)
echo 'export ROS_DOMAIN_ID=0' >> ~/.bashrc
source ~/.bashrc
```

---

## ✅ 설치 검증

### 1️⃣ ROS 2 노드 확인

```bash
# 새 터미널에서 실행
source /opt/ros/humble/setup.bash
ros2 node list
# 처음에는 아무 노드도 없을 것 (정상)
```

### 2️⃣ TurtleBot3 Gazebo 실행 테스트

```bash
# 터미널 1: Gazebo + TurtleBot 시뮬레이션 실행
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger
ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py

# 터미널 2: 로봇 상태 확인
source /opt/ros/humble/setup.bash
ros2 topic list
# 다음과 유사한 토픽들이 보여야 함:
# /battery_state
# /cmd_vel
# /diagnostics
# /imu
# /joint_states
# /odom
# /scan
```

### 3️⃣ RVIZ 실행 테스트

```bash
# 터미널 3: RVIZ 실행
source /opt/ros/humble/setup.bash
rviz2

# RVIZ가 열리면:
# - Add → By topic → /scan 선택
# - Add → By topic → /tf 선택
# - 왼쪽 Global Options에서 Fixed Frame을 "base_footprint"로 변경
# → Gazebo의 로봇이 보여야 함
```

---

## 📂 작업 공간 구조

SLAM 실습을 위한 작업 공간 구성:

```bash
# 작업 폴더 생성
mkdir -p ~/turtlebot_ws/src
cd ~/turtlebot_ws

# ROS 2 빌드
colcon build --symlink-install

# 작업 공간 활성화
source install/setup.bash
```

---

## 🔧 트러블슈팅

### 문제 1: "command not found: ros2"
```bash
# 해결
source /opt/ros/humble/setup.bash
# 또는 ~/.bashrc에 추가하여 자동 로드
```

### 문제 2: Gazebo가 실행되지 않음
```bash
# 해결
sudo apt-get install -y gazebo
# 또는 이전 버전 제거
sudo apt-get remove gazebo*
sudo apt-get install gazebo
```

### 문제 3: "TurtleBot3 파일을 찾을 수 없음" 에러
```bash
# 해결
sudo apt-get install -y ros-humble-turtlebot3-simulations
export TURTLEBOT3_MODEL=burger
ros2 pkg list | grep turtlebot3
# turtlebot3로 시작하는 패키지들이 보여야 함
```

### 문제 4: 센서 데이터가 안 나옴
```bash
# LiDAR가 작동하는지 확인
ros2 topic echo /scan --once

# LiDAR 데이터가 없으면 Gazebo 플러그인 문제
# → 해결: Gazebo 재시작 또는 ros2 node kill gazebo
```

---

## 📊 설치 확인 체크리스트

터미널을 **3개** 열고 다음을 실행하세요:

### 터미널 1: Gazebo 시뮬레이션
```bash
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger
ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py
```

**확인사항**:
- [ ] Gazebo 창이 열리고 TurtleBot이 보임
- [ ] 터미널에 에러 메시지가 없음

### 터미널 2: ROS 2 토픽 확인
```bash
source /opt/ros/humble/setup.bash
ros2 topic list
```

**확인사항**:
- [ ] 다음 토픽들이 보임:
  - /scan (LiDAR)
  - /odom (오도메트리)
  - /imu (관성 측정)
  - /cmd_vel (속도 명령)

### 터미널 3: RVIZ 시각화
```bash
source /opt/ros/humble/setup.bash
rviz2
```

**확인사항**:
- [ ] RVIZ 창이 열림
- [ ] 토픽 구독 후 데이터 표시됨

---

## 📝 환경 설정 요약

```bash
# 매번 터미널을 열 때 실행해야 하는 명령
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger
```

**팁**: ~/.bashrc에 추가하여 자동 실행
```bash
echo 'source /opt/ros/humble/setup.bash' >> ~/.bashrc
echo 'export TURTLEBOT3_MODEL=burger' >> ~/.bashrc
source ~/.bashrc
```

---

## ⚡ 핵심 패키지 요약

| 패키지 | 역할 |
|--------|------|
| **turtlebot3** | TurtleBot3 기본 패키지 |
| **turtlebot3-gazebo** | Gazebo 시뮬레이터 |
| **slam-toolbox** | SLAM 구현체 |
| **nav2-bringup** | 네비게이션 스택 |
| **rviz2** | 데이터 시각화 |
| **gazebo-ros-pkg** | ROS-Gazebo 인터페이스 |

---

## ✨ 다음 단계

환경 설정이 완료되었습니다! 이제:

1. 터미널 3개를 열어 Gazebo, ROS 토픽, RVIZ를 실행
2. 모든 것이 정상 작동하는지 확인
3. 준비 완료되면 다음 섹션으로 진행

---

**다음**: [3부: SLAM 실습](03_slam_practice.md)
