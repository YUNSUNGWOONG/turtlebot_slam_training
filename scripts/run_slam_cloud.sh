#!/bin/bash
# Construct.ai 클라우드 환경용 SLAM 실행 스크립트
#
# 사용법:
#   ./run_slam_cloud.sh
#
# 이 스크립트가 하는 일:
#   1. Gazebo 시뮬레이션 시작
#   2. SLAM Toolbox 시작
#   3. RVIZ 시각화 시작
#   모두 백그라운드에서 동시 실행

set -e

# ROS 2 환경 설정
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger

# 메인 출력
echo "=== TurtleBot SLAM 시작 (Construct.ai) ==="
echo ""

# 배경 실행
echo "[1/3] Gazebo 시뮬레이션 시작 중..."
ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py &
sleep 5

echo "[2/3] SLAM Toolbox 시작 중..."
ros2 launch turtlebot3_slam slam.launch.py slam_params_file:=slam_params.yaml &
sleep 5

echo "[3/3] RVIZ 시각화 시작 중..."
rviz2 &

# 완료 메시지
echo ""
echo "✅ 모든 노드가 시작되었습니다"
echo ""
echo "📋 다음 단계:"
echo "  1. RVIZ에서 Fixed Frame을 'map'으로 변경"
echo "  2. Add → By topic → /scan (LaserScan) 추가"
echo "  3. Add → By topic → /map (Map) 추가"
echo "  4. 다른 터미널에서 로봇 제어:"
echo "     ros2 run turtlebot3_teleop teleop_keyboard"
echo "  5. 충분히 주행 후 맵 저장:"
echo "     ros2 run nav2_map_server map_saver_cli -f ~/my_map"
echo ""
echo "⚠️  Ctrl+C를 누르면 모든 노드가 종료됩니다"
echo ""

# 모든 백그라운드 프로세스 대기
wait
