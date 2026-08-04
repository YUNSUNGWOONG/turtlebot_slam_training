# 4부: 자율주행 네비게이션 (30분)

## 🎯 학습 목표

- Nav2 (Navigation 2) 스택 이해
- 저장된 맵을 이용한 자율주행 구현
- 목표 지점 설정 및 자동 주행
- 경로 계획 알고리즘 이해

---

## 📋 네비게이션 vs SLAM

### 핵심 차이

| 항목 | SLAM | Navigation |
|------|------|-----------|
| **목표** | 맵 생성 | 목표 지점까지 이동 |
| **입력** | 센서 데이터 | 맵 + 목표 좌표 |
| **출력** | 맵 파일 | 이동 경로 |
| **필수 조건** | 없음 (미지 환경) | 사전 맵 필요 |
| **사용 시기** | 새로운 환경 탐사 | 알려진 환경 주행 |

### 실제 로봇 응용
```
1️⃣ 첫 방문
   SLAM 실행 → 맵 생성 → 저장

2️⃣ 이후 방문
   저장된 맵 로드 → Navigation 실행 → 자율주행
```

---

## 🚀 네비게이션 구성 요소

### Nav2 스택의 주요 모듈

```
┌─────────────────────────────────────┐
│      사용자 (목표 지점 설정)          │
└────────────────┬────────────────────┘
                 │
         ┌───────▼────────┐
         │   Nav Manager  │ ← 전체 조율
         └───────┬────────┘
                 │
    ┌────────────┼────────────┐
    │            │            │
    ▼            ▼            ▼
┌───────┐   ┌────────┐   ┌───────────┐
│Planner│   │Smoother│   │Controller │
│(경로) │   │(부드러움)│  │(조향)     │
└───────┘   └────────┘   └───────────┘
    │            │            │
    └────────────┼────────────┘
                 │
         ┌───────▼────────┐
         │  TurtleBot3    │
         │ (모터 제어)    │
         └────────────────┘
```

### 각 모듈의 역할

**1. Planner (경로 계획)**
- 시작점 → 목표점까지의 경로 계산
- 알고리즘: Dijkstra, A*, RRT 등
- 장애물 회피 고려

**2. Smoother (경로 부드러움)**
- 꺾인 경로를 부드럽게 정제
- 로봇이 부드럽게 주행하도록 함

**3. Controller (속도 제어)**
- 계획된 경로를 따라 로봇 제어
- 속도와 방향 조정
- 로컬 장애물 회피

---

## 📂 Step 1: 네비게이션 파일 준비 (5분)

### 1️⃣ 이전 단계에서 저장된 맵 확인

```bash
# 저장된 맵 파일 확인
ls -la ~/my_map.*

# 예상:
# my_map.pgm  (맵 이미지)
# my_map.yaml (맵 메타데이터)
```

### 2️⃣ 네비게이션 설정 파일 준비

**nav_params.yaml** 파일 생성:

```bash
# 파일 생성
mkdir -p ~/nav_config
cat > ~/nav_config/nav_params.yaml << 'EOF'
amcl:
  ros__parameters:
    use_sim_time: true
    alpha1: 0.2
    alpha2: 0.2
    alpha3: 0.2
    alpha4: 0.2
    alpha5: 0.2
    base_frame_id: "base_footprint"
    beam_search_increment: 0.05
    global_frame_id: "map"
    lambda_short: 0.1
    laser_likelihood_max_dist: 2.0
    laser_max_range: 100.0
    laser_min_range: -1.0
    laser_model_type: "likelihood_field"
    max_beams: 60
    max_particles: 2000
    min_particles: 500
    odom_frame_id: "odom"
    pf_err: 0.05
    pf_z: 0.99
    recovery_alpha_fast: 0.0
    recovery_alpha_slow: 0.99
    resample_interval: 1
    robot_model_type: "differential"
    save_pose_rate: 0.5
    sigma_hit: 0.2
    sigma_short: 0.05
    tf_broadcast: true
    transform_tolerance: 1.0
    update_min_a: 0.2
    update_min_d: 0.25
    z_hit: 0.5
    z_max: 0.05
    z_rand: 0.5
    z_short: 0.05

bt_navigator:
  ros__parameters:
    use_sim_time: true
    global_frame: map
    robot_base_frame: base_footprint
    odom_topic: /odom
    bt_loop_duration: 10
    default_server_timeout: 20
    enable_groot_monitoring: true
    groot_zmq_publisher_port: 1666
    groot_zmq_server_port: 1667
    default_nav_through_poses_bt_xml: nav2_multirobot_params/behavior_trees/navigate_through_poses.xml
    default_nav_to_pose_bt_xml: nav2_multirobot_params/behavior_trees/navigate_to_pose.xml
    plugin_lib_names:
      - nav2_compute_path_to_pose_action_bt_node
      - nav2_compute_path_through_poses_action_bt_node
      - nav2_follow_path_action_bt_node
      - nav2_spin_action_bt_node
      - nav2_wait_action_bt_node

controller_server:
  ros__parameters:
    use_sim_time: true
    controller_frequency: 20.0
    min_x_velocity_threshold: 0.001
    min_y_velocity_threshold: 0.5
    min_theta_velocity_threshold: 0.001
    failure_tolerance: 0.3
    progress_checker_plugin: "progress_checker"
    goal_checker_plugins: ["general_goal_checker"]
    controller_plugins: ["FollowPath"]
    progress_checker:
      plugin: "nav2_controller::SimpleProgressChecker"
      required_movement_radius: 0.5
      movement_time_allowance: 10.0
    general_goal_checker:
      stateful: True
      plugin: "nav2_controller::SimpleGoalChecker"
      xy_goal_tolerance: 0.25
      yaw_goal_tolerance: 0.25
    FollowPath:
      plugin: "nav2_rotation_shim_controller::RotationShimController"
      primary_controller: "dwb_local_planner::DWBLocalPlanner"
      angular_dist_threshold: 0.785
      forward_sampling_distance: 0.5
      rotate_to_heading_angular_vel: 1.8
      max_angular_accel: 3.2

local_costmap:
  local_costmap:
    ros__parameters:
      update_frequency: 10.0
      publish_frequency: 2.0
      global_frame: odom
      robot_base_frame: base_footprint
      use_sim_time: true
      rolling_window: true
      width: 3
      height: 3
      resolution: 0.05
      robot_radius: 0.105
      plugins: ["obstacle_layer", "inflation_layer"]
      obstacle_layer:
        plugin: "nav2_costmap_2d::ObstacleLayer"
        enabled: True
        observation_sources: scan
        scan:
          topic: /scan
          max_obstacle_height: 2.0
          clearing: True
          marking: True
          data_type: "LaserScan"
      inflation_layer:
        plugin: "nav2_costmap_2d::InflationLayer"
        cost_scaling_factor: 3.0
        inflation_radius: 0.55
      always_send_full_costmap: True

global_costmap:
  global_costmap:
    ros__parameters:
      update_frequency: 1.0
      publish_frequency: 1.0
      global_frame: map
      robot_base_frame: base_footprint
      use_sim_time: true
      robot_radius: 0.105
      resolution: 0.05
      plugins: ["static_layer", "obstacle_layer", "inflation_layer"]
      static_layer:
        plugin: "nav2_costmap_2d::StaticLayer"
        map_subscribe_transient_local: True
      obstacle_layer:
        plugin: "nav2_costmap_2d::ObstacleLayer"
        enabled: True
        observation_sources: scan
        scan:
          topic: /scan
          max_obstacle_height: 2.0
          clearing: True
          marking: True
          data_type: "LaserScan"
      inflation_layer:
        plugin: "nav2_costmap_2d::InflationLayer"
        cost_scaling_factor: 3.0
        inflation_radius: 0.55
      always_send_full_costmap: True

planner_server:
  ros__parameters:
    expected_planner_frequency: 20.0
    use_sim_time: true
    planner_plugins: ["GridBased"]
    GridBased:
      plugin: "nav2_navfn_planner::NavfnPlanner"
      tolerance: 0.5
      use_astar: false
      allow_unknown: false
EOF
```

---

## 🚀 Step 2: 네비게이션 시작 (10분)

네비게이션을 시작하기 위해 **5개의 터미널**을 준비합니다.

### 터미널 1: Gazebo (SLAM 없이 순수 네비게이션)

```bash
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger

# Gazebo 실행 (주의: SLAM 없이)
ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py
```

### 터미널 2: 맵 서버 (저장된 맵 로드)

```bash
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger

# 맵 서버 실행 (이전에 저장한 맵 로드)
ros2 run nav2_map_server map_server --ros-args -p yaml_filename:=~/my_map.yaml
```

### 터미널 3: AMCL 노드 (로봇 위치 추정)

```bash
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger

# AMCL (Adaptive Monte Carlo Localization) 실행
ros2 run nav2_amcl amcl --ros-args -p use_sim_time:=true
```

**AMCL이란?**
- 알려진 맵에서 로봇의 위치를 추정
- 각 센서 판독값을 비교하여 정확한 위치 파악
- SLAM과 달리, 맵 생성 없이 위치만 파악

### 터미널 4: Behavior Tree Navigator (경로 계획)

```bash
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger

# 네비게이션 스택 실행
ros2 launch nav2_bringup navigation_launch.py use_sim_time:=true map:=~/my_map.yaml
```

### 터미널 5: RVIZ 시각화

```bash
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger

# RVIZ 실행
rviz2
```

**RVIZ 설정**:
- Fixed Frame: `map`
- Add → By topic → `/map` (지도 표시)
- Add → By topic → `/scan` (LiDAR 표시)
- Add → By topic → `/tf` (로봇 위치 표시)

---

## 🗺️ Step 3: 목표 지점 설정 및 자율주행 (10분)

### 1️⃣ 초기 위치 설정

RVIZ에서:
1. 상단 메뉴 → "2D Pose Estimate" 클릭
2. RVIZ 맵에서 **로봇의 실제 위치** 클릭 및 드래그
   - 화살표 방향이 로봇의 향하는 방향

```
예시:
  맵의 시작 위치에서:
  ① 2D Pose Estimate 선택
  ② 로봇이 있는 위치 클릭
  ③ 화살표를 로봇이 향하는 방향으로 드래그
```

**확인**:
- RVIZ의 `/map` 과 `/tf`가 정렬되는지 확인
- 로봇이 맵에 올바르게 위치했는지 확인

### 2️⃣ 목표 지점 설정 및 주행

RVIZ에서:
1. 상단 메뉴 → "Nav2 Goal" 클릭
2. RVIZ 맵에서 **도착하고 싶은 위치** 클릭
3. 화살표 방향: 로봇이 도착했을 때의 방향

```
예시:
  다른 방 끝으로 이동:
  ① Nav2 Goal 선택
  ② 목표 위치 클릭
  ③ 화살표로 최종 자세 표시
  ④ 자동 주행 시작!
```

### 3️⃣ 자율주행 실시간 모니터링

RVIZ에서 다음을 관찰:

**경로 계획 표시**:
- 회색/초록 경로: Planner가 계산한 전체 경로
- 빨간 경로: Controller가 실행 중인 로컬 경로

**로봇 이동**:
- Gazebo에서 로봇이 자동으로 이동
- LiDAR: 주변 장애물 실시간 감지
- 예상 경로에서 벗어나면 자동 조정

**진행 상황**:
- 터미널에 로그 출력
- 목표 도달 시 "Goal succeeded!" 메시지

---

## 📊 Step 4: 여러 목표 지점 연속 주행 (5분)

### 1️⃣ 순차 목표 설정

같은 방식으로 여러 목표를 연속 설정:

```
Step 1: 첫 번째 목표 설정 → 주행 → 도달
Step 2: 두 번째 목표 설정 → 주행 → 도달
Step 3: 세 번째 목표 설정 → 주행 → 도달
```

### 2️⃣ 프로그래머틱 목표 설정 (선택)

Python 코드로 목표 지점 자동 설정:

```bash
# 파일 생성
cat > ~/send_goal.py << 'EOF'
import rclpy
from geometry_msgs.msg import PoseStamped
from nav2_simple_commander.robot_navigator import BasicNavigator

def main():
    rclpy.init()
    nav = BasicNavigator()
    
    # 목표 좌표 (x, y, theta)
    goal_pose = PoseStamped()
    goal_pose.header.frame_id = 'map'
    goal_pose.pose.position.x = 1.0
    goal_pose.pose.position.y = 1.0
    goal_pose.pose.orientation.w = 1.0
    
    # 네비게이션 시작
    nav.goToPose(goal_pose)
    
    while not nav.isTaskComplete():
        pass
    
    print("Goal reached!")
    rclpy.shutdown()

if __name__ == '__main__':
    main()
EOF

# 실행
python3 ~/send_goal.py
```

---

## 🔍 네비게이션 파라미터 이해

### 경로 계획 파라미터

| 파라미터 | 범위 | 설명 |
|---------|------|------|
| **tolerance** | 0.1~1.0 | 목표까지의 허용 거리 |
| **allow_unknown** | true/false | 미탐사 영역 통과 허용 |
| **use_astar** | true/false | A* 알고리즘 사용 |

### 속도 제어 파라미터

| 파라미터 | 범위 | 설명 |
|---------|------|------|
| **max_vel_x** | 0.1~1.0 | 최대 직진 속도 |
| **max_vel_theta** | 0.5~2.0 | 최대 회전 속도 |
| **accel_x** | 0.1~1.0 | 가속도 |

### 안전 파라미터

| 파라미터 | 범위 | 설명 |
|---------|------|------|
| **inflation_radius** | 0.1~1.0 | 장애물 버퍼 거리 |
| **robot_radius** | 0.05~0.2 | 로봇 크기 |

---

## ⚡ 핵심 정리

### 네비게이션 시스템 구성
```
저장된 맵 → AMCL (위치 추정) → Planner (경로 계획)
                                    ↓
                            Smoother (부드러움)
                                    ↓
                            Controller (속도 제어)
                                    ↓
                                로봇 이동
```

### 주요 차이점
- **SLAM**: 맵 생성 (미지 환경)
- **Navigation**: 주행 제어 (알려진 환경)

### 실제 응용
```
1️⃣ 새로운 건물 진입 → SLAM으로 맵 생성
2️⃣ 같은 건물 재방문 → Navigation으로 자율주행
```

---

## ❓ FAQ

**Q1: 로봇이 목표로 이동하지 않아요**
```
A: 1. 초기 위치가 올바르게 설정되었는지 확인
   2. 맵 로드가 완료되었는지 확인 (topic echo /map)
   3. 네비게이션 스택이 모두 실행 중인지 확인
```

**Q2: 경로가 이상하게 계획돼요**
```
A: 1. Costmap을 시각화하여 장애물 인식 확인
   2. inflation_radius 값 조정
   3. 예상치 못한 장애물이 있는지 확인
```

**Q3: 로봇이 충돌해요**
```
A: 1. 로컬 플래너의 속도 제한 (max_vel_x) 감소
   2. inflation_radius 증가
   3. 센서 캘리브레이션 확인
```

**Q4: AMCL이 수렴하지 않아요**
```
A: 1. 초기 위치 재설정
   2. 파티클 개수 증가 (max_particles)
   3. 센서 노이즈 확인
```

---

**다음**: [5부: 트러블슈팅](05_troubleshooting.md)
