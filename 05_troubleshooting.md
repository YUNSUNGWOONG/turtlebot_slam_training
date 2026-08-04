# 5부: 트러블슈팅 (15분)

## 🎯 목표

이 섹션에서는 실습 중 발생할 수 있는 일반적인 문제와 해결 방법을 제시합니다.

---

## 🔧 설치 관련 문제

### 문제 1: "ros2: command not found"

**증상**:
```
$ ros2 --version
-bash: ros2: command not found
```

**원인**: ROS 2 환경이 로드되지 않음

**해결**:
```bash
# 즉시 해결
source /opt/ros/humble/setup.bash

# 영구 해결
echo 'source /opt/ros/humble/setup.bash' >> ~/.bashrc
source ~/.bashrc
```

---

### 문제 2: "Package not found: turtlebot3"

**증상**:
```
$ ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py
[ERROR] [launch]: Caught exception in launch (see above): ...
Could not find the launch file named 'turtlebot3_world.launch.py'
```

**원인**: TurtleBot3 패키지가 설치되지 않음

**해결**:
```bash
# 패키지 설치
sudo apt-get install -y ros-humble-turtlebot3-simulations

# 설치 확인
ros2 pkg list | grep turtlebot3

# 예상 출력:
# turtlebot3_gazebo
# turtlebot3_msgs
# etc.
```

---

### 문제 3: "SLAM 패키지를 찾을 수 없음"

**증상**:
```
$ ros2 launch turtlebot3_slam slam.launch.py
[ERROR] Package 'turtlebot3_slam' not found
```

**원인**: SLAM 패키지 미설치

**해결**:
```bash
# SLAM Toolbox 설치
sudo apt-get install -y ros-humble-slam-toolbox

# 또는 GMapping 설치
sudo apt-get install -y ros-humble-gmapping

# 설치 확인
ros2 pkg list | grep slam
```

---

## 🖥️ Gazebo 관련 문제

### 문제 4: "Gazebo가 시작되지 않음"

**증상**:
```
Gazebo 창이 열리지 않음, 터미널에 오류 없음
```

**원인**: Gazebo 렌더링 문제

**해결**:
```bash
# 1. Gazebo 재설치
sudo apt-get remove gazebo* ros-humble-gazebo*
sudo apt-get install gazebo
sudo apt-get install ros-humble-gazebo-ros-pkg

# 2. GPU 드라이버 확인 (필요시)
nvidia-smi  # NVIDIA GPU 사용 시
lspci | grep -i vga  # 그래픽 카드 확인

# 3. 변수 설정
export LIBGL_ALWAYS_INDIRECT=0
```

---

### 문제 5: "로봇이 Gazebo에 보이지 않음"

**증상**:
```
Gazebo 창이 열리지만 TurtleBot이 없음
```

**원인**: 모델 파일 로드 실패

**해결**:
```bash
# 모델 변수 확인
echo $TURTLEBOT3_MODEL

# 변수가 비어있으면 설정
export TURTLEBOT3_MODEL=burger

# .bashrc에 추가
echo 'export TURTLEBOT3_MODEL=burger' >> ~/.bashrc
```

---

### 문제 6: "Gazebo가 매우 느림"

**증상**:
```
실시간 시뮬레이션이 아님, 프레임이 낮음
```

**원인**: 높은 그래픽 설정, 낮은 사양

**해결**:
```bash
# 간단한 모드로 실행
ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py headless:=true

# 또는 다른 월드 사용 (가벼움)
ros2 launch turtlebot3_gazebo turtlebot3_empty_world.launch.py

# 또는 리소스 정리
pkill gazebo
pkill gzserver
pkill gzclient
```

---

## 📡 SLAM 관련 문제

### 문제 7: "RVIZ에 맵이 표시되지 않음"

**증상**:
```
RVIZ 창은 열리지만 맵이 보이지 않음
```

**원인**: 여러 가지 (대부분 설정 문제)

**해결**:
```bash
# 1. Fixed Frame 확인
# RVIZ → Global Options → Fixed Frame: "map"으로 설정

# 2. 토픽 확인
ros2 topic list | grep map

# 예상:
# /map
# /map_metadata

# 3. 맵 데이터 확인
ros2 topic echo /map --once

# 데이터가 없으면 SLAM 노드 재시작
ros2 node kill /async_slam_toolbox_node
# 그 후 SLAM 재실행
```

**해결 과정**:
```
1. Fixed Frame → map 변경
2. Add → By topic → /map 선택
3. Add → By topic → /scan 선택 (LiDAR 센서 확인)
4. RVIZ 왼쪽 패널에서 Map을 활성화
```

---

### 문제 8: "맵이 뒤틀려 있음"

**증상**:
```
맵의 벽들이 휘어있거나 겹쳐있음
```

**원인**: 
- 스캔 매칭 실패
- 루프 폐쇠 미감지
- 로봇 이동 속도가 빠름

**해결**:
```bash
# 1. 로봇을 더 천천히 이동
# teleop에서 천천히 "w" 입력

# 2. 루프 폐쇠를 기다림
# 같은 장소로 돌아가서 맵이 자동 보정되도록

# 3. SLAM 파라미터 튜닝
# slam_params.yaml의 다음 항목 수정:
#   - max_beams: 300 → 500 (정확성 증대)
#   - max_iterations: 20 → 40 (최적화 강화)

# 4. SLAM 재시작 및 재수집
ros2 launch turtlebot3_slam slam.launch.py slam_params_file:=slam_params.yaml
```

---

### 문제 9: "LiDAR 스캔이 보이지 않음"

**증상**:
```
/scan 토픽이 없거나 RVIZ에서 점이 안 보임
```

**원인**: LiDAR 센서 플러그인 오류

**해결**:
```bash
# 1. 센서 데이터 확인
ros2 topic echo /scan --once

# 데이터가 없으면:
# 2. Gazebo 재시작
pkill gazebo
pkill gzserver
sleep 2
ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py

# 3. 센서 발행자 확인
ros2 node list | grep gazebo

# 4. 센서 플러그인 로드 확인 (Gazebo 터미널에서)
# [gazebo_ros_init-1] [INFO] [gazebo]: ... loaded plugin
```

---

## 🗺️ 맵 저장 관련 문제

### 문제 10: "맵 저장이 안 됨"

**증상**:
```
map_saver_cli 실행 후 파일이 생성되지 않음
```

**원인**: 디렉토리 권한 또는 토픽 문제

**해결**:
```bash
# 1. 저장 경로 권한 확인
chmod 755 ~/
ls -la ~/

# 2. 맵 토픽 확인
ros2 topic echo /map --once

# 데이터가 없으면 SLAM이 아직 실행 중이어야 함

# 3. 올바른 명령으로 저장
ros2 run nav2_map_server map_saver_cli -f ~/my_map

# 4. 저장 파일 확인
ls -la ~/my_map.*
```

---

### 문제 11: "저장된 맵 파일이 손상됨"

**증상**:
```
my_map.pgm이 열리지 않거나 이미지가 깨짐
```

**원인**: 부분 저장, 권한 문제

**해결**:
```bash
# 1. 파일 크기 확인
ls -lh ~/my_map.*

# 파일 크기가 0이면 저장 실패

# 2. 맵 재생성
# SLAM을 다시 실행하고 충분히 주행 후 저장

# 3. 권한 확인
chmod 644 ~/my_map.*

# 4. 이미지 뷰어로 확인
file ~/my_map.pgm  # 파일 타입 확인
display ~/my_map.pgm  # ImageMagick으로 열기
```

---

## 🤖 네비게이션 관련 문제

### 문제 12: "네비게이션이 시작되지 않음"

**증상**:
```
Nav2 노드가 실행되지 않거나 에러 발생
```

**원인**: 맵 로드 실패, 의존성 미충족

**해결**:
```bash
# 1. 필수 패키지 설치
sudo apt-get install -y ros-humble-nav2-bringup
sudo apt-get install -y ros-humble-navigation2

# 2. 맵 파일 경로 확인
ls -la ~/my_map.*

# 파일이 없으면 SLAM으로 맵 생성

# 3. 맵 서버 단계적 시작
# 터미널 1: Gazebo
# 터미널 2: 맵 서버
ros2 run nav2_map_server map_server --ros-args -p yaml_filename:=~/my_map.yaml
# 터미널 3: AMCL
ros2 run nav2_amcl amcl --ros-args -p use_sim_time:=true
```

---

### 문제 13: "로봇이 목표로 이동하지 않음"

**증상**:
```
RVIZ에서 목표 설정 후 로봇이 움직이지 않음
```

**원인**: 초기 위치 오류, 경로 계획 실패

**해결**:
```bash
# 1. 초기 위치 재설정 (매우 중요)
# RVIZ → 2D Pose Estimate
# 로봇의 실제 위치를 맵에서 클릭

# 2. 토픽 확인
ros2 topic list | grep goal

# /goal_pose 토픽이 있어야 함

# 3. 노드 상태 확인
ros2 node list | grep nav

# 예상:
# /amcl
# /map_server
# /planner_server
# /controller_server

# 4. 간단한 좌표로 시도
# 먼저 가까운 곳으로 목표 설정 후 테스트
```

---

### 문제 14: "로봇이 충돌함"

**증상**:
```
Gazebo에서 로봇이 벽이나 장애물과 충돌
```

**원인**: 충돌 회피 파라미터 오류

**해결**:
```bash
# 1. 속도 제한 감소
# nav_params.yaml의 다음 값 감소:
#   - max_vel_x: 0.2 → 0.1
#   - max_vel_theta: 1.0 → 0.5

# 2. 안전 여유 증가
# costmap의 inflation_radius 증가:
#   - inflation_radius: 0.55 → 0.8

# 3. 센서 노이즈 확인
ros2 topic echo /scan --once | head -20

# 4. 수동 제어로 센서 검증
# teleop으로 로봇을 움직여 LiDAR가 제대로 감지하는지 확인
```

---

## 💻 시스템 리소스 문제

### 문제 15: "전체 시스템이 느림"

**증상**:
```
모든 프로세스가 느림, CPU/메모리 사용량 높음
```

**원인**: 너무 많은 ROS 노드 실행

**해결**:
```bash
# 1. 현재 실행 중인 노드 확인
ros2 node list

# 2. 불필요한 프로세스 종료
ps aux | grep ros2

# 3. 메모리 사용량 확인
free -h

# 4. 불필요한 노드 종료
ros2 node kill /node_name

# 5. RVIZ 최적화 (많은 Display 제거)
# 필수 것만 유지:
# - Map
# - LaserScan (또는 TF)
# - Robot Model (선택)
```

---

## 🔍 디버깅 팁

### 토픽 데이터 확인

```bash
# 토픽 목록 확인
ros2 topic list

# 특정 토픽의 메시지 타입 확인
ros2 topic info /scan

# 실시간 데이터 확인
ros2 topic echo /scan

# 한 번만 확인 (데이터양이 많을 때)
ros2 topic echo /map --once
```

### 서비스 호출

```bash
# 사용 가능한 서비스 확인
ros2 service list

# 서비스 호출 (예: 맵 저장)
ros2 service call /trigger_save_map std_srvs/srv/Empty
```

### 로그 확인

```bash
# 최근 로그 파일 확인
ls -ltr /home/user/.ros/log/

# 최신 로그 열기
tail -f /home/user/.ros/log/*/*/rosout.log
```

---

## 🎯 일반적인 실습 확인 체크리스트

전체 실습이 제대로 진행되는지 확인:

### ✅ 설치 단계
- [ ] ROS 2 Humble 설치 완료
- [ ] TurtleBot3 패키지 설치 완료
- [ ] SLAM 패키지 설치 완료
- [ ] 환경 변수 설정 완료 (TURTLEBOT3_MODEL=burger)

### ✅ SLAM 단계
- [ ] Gazebo에서 로봇이 보임
- [ ] SLAM 노드가 실행됨
- [ ] RVIZ에 맵이 표시됨
- [ ] 맵이 점진적으로 증가함
- [ ] 맵 파일 저장 성공 (my_map.pgm, my_map.yaml)

### ✅ 네비게이션 단계
- [ ] 맵 서버 실행 성공
- [ ] AMCL이 로봇 위치 추정함
- [ ] RVIZ에서 초기 위치 설정 가능
- [ ] 목표 지점 설정 후 로봇이 이동함
- [ ] 로봇이 안전하게 주행함

---

## 📞 추가 지원

### 온라인 리소스

- [ROS 2 공식 문서](https://docs.ros.org/en/humble/)
- [TurtleBot 3 위키](https://emanual.robotis.com/docs/en/platform/turtlebot3/)
- [SLAM Toolbox GitHub](https://github.com/SteveMacenski/slam_toolbox)
- [Nav2 공식 문서](https://navigation.ros.org/)

### 커뮤니티

- ROS Discourse: https://discourse.ros.org/
- ROS 한글 커뮤니티: 온라인 검색

---

**축하합니다! 모든 섹션을 완료했습니다! 🎉**

이제 당신은:
- ✅ SLAM의 기초를 이해
- ✅ 실제 로봇 시뮬레이션 경험
- ✅ 맵 생성 및 저장
- ✅ 자율주행 네비게이션 구현

다음 단계는 실제 TurtleBot3 하드웨어를 사용하거나, 더 복잡한 환경에서 실습하는 것입니다!
