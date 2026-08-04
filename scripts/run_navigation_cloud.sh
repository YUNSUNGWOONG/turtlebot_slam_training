#!/bin/bash
# Construct.ai 클라우드 환경용 네비게이션 실행 스크립트
#
# 사용법:
#   ./run_navigation_cloud.sh
#
# 전제 조건:
#   - ~/my_map.pgm와 ~/my_map.yaml이 있어야 함
#   - 먼저 run_slam_cloud.sh로 맵을 생성해야 함
#
# 이 스크립트가 하는 일:
#   1. Gazebo 시뮬레이션 (SLAM 없이)
#   2. 맵 서버 (저장된 맵 로드)
#   3. AMCL (로봇 위치 추정)
#   4. Nav2 (네비게이션 스택)
#   5. RVIZ 시각화
#   모두 백그라운드에서 동시 실행

set -e

# ROS 2 환경 설정
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger

# 메인 출력
echo "=== TurtleBot 네비게이션 시작 (Construct.ai) ==="
echo ""

# 맵 파일 확인
if [ ! -f ~/my_map.pgm ] || [ ! -f ~/my_map.yaml ]; then
    echo "❌ 에러: 맵 파일이 없습니다"
    echo ""
    echo "다음과 같이 먼저 맵을 생성하세요:"
    echo "  1. ./run_slam_cloud.sh 실행"
    echo "  2. 다른 터미널에서 로봇 제어: ros2 run turtlebot3_teleop teleop_keyboard"
    echo "  3. 맵 저장: ros2 run nav2_map_server map_saver_cli -f ~/my_map"
    echo ""
    exit 1
fi

echo "✅ 맵 파일 확인됨"
echo ""

# 배경 실행
echo "[1/5] Gazebo 시뮬레이션 시작 중..."
ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py &
sleep 5

echo "[2/5] 맵 서버 시작 중..."
ros2 run nav2_map_server map_server --ros-args -p yaml_filename:=~/my_map.yaml &
sleep 3

echo "[3/5] AMCL (위치 추정) 시작 중..."
ros2 run nav2_amcl amcl --ros-args -p use_sim_time:=true &
sleep 3

echo "[4/5] Nav2 (네비게이션 스택) 시작 중..."
ros2 launch nav2_bringup navigation_launch.py use_sim_time:=true map:=~/my_map.yaml &
sleep 5

echo "[5/5] RVIZ 시각화 시작 중..."
rviz2 &

# 완료 메시지
echo ""
echo "✅ 모든 노드가 시작되었습니다"
echo ""
echo "📋 다음 단계:"
echo "  1. RVIZ에서 Fixed Frame을 'map'으로 변경"
echo "  2. Add → By topic → /map (Map) 추가"
echo "  3. Add → By topic → /scan (LaserScan) 추가"
echo "  4. RVIZ 메뉴에서 '2D Pose Estimate' 클릭"
echo "  5. 맵에서 로봇의 현재 위치 클릭 (화살표로 방향 표시)"
echo "  6. RVIZ 메뉴에서 'Nav2 Goal' 클릭"
echo "  7. 맵에서 목표 위치 클릭 (로봇이 자동 주행)"
echo ""
echo "⚠️  Ctrl+C를 누르면 모든 노드가 종료됩니다"
echo ""

# 모든 백그라운드 프로세스 대기
wait
