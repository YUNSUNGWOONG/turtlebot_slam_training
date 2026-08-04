#!/bin/bash

##############################################################################
#
# TurtleBot3 SLAM 한 줄 실행 스크립트
#
# 사용법:
#   ./run_slam.sh
#
# 이 스크립트는 다음을 자동으로 실행합니다:
#   1. Gazebo 시뮬레이션
#   2. SLAM Toolbox
#   3. RVIZ 시각화
#   4. Teleop (원격 제어)
#
##############################################################################

set -e  # 에러 발생 시 중단

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 함수: 메시지 출력
print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# ROS 2 환경 확인
print_info "ROS 2 환경 확인 중..."
if ! command -v ros2 &> /dev/null; then
    print_error "ROS 2가 설치되지 않았습니다."
    print_error "다음 명령을 실행하세요: source /opt/ros/humble/setup.bash"
    exit 1
fi

# TurtleBot3 모델 설정
export TURTLEBOT3_MODEL=burger
print_info "TurtleBot3 모델 설정: $TURTLEBOT3_MODEL"

# 필수 패키지 확인
print_info "필수 패키지 확인 중..."
for pkg in turtlebot3_gazebo slam_toolbox rviz2; do
    if ! ros2 pkg list | grep -q $pkg; then
        print_error "패키지 '$pkg'가 설치되지 않았습니다."
        exit 1
    fi
done

print_info "모든 패키지 확인 완료!"

# 기존 프로세스 정리
print_warning "기존 Gazebo/ROS 프로세스를 종료합니다..."
pkill -f gazebo || true
pkill -f gzserver || true
pkill -f gzclient || true
pkill -f ros2 || true
sleep 2

print_info "SLAM 실습을 시작합니다!"
print_warning "다음 4개의 터미널이 자동으로 열립니다:"
echo "  1. Gazebo 시뮬레이션"
echo "  2. SLAM Toolbox"
echo "  3. RVIZ 시각화"
echo "  4. Teleop (원격 제어) - 'w,a,s,d'로 조종"
echo ""
print_info "계속하려면 Enter를 누르세요..."
read

# 터미널 1: Gazebo
print_info "터미널 1: Gazebo 시뮬레이션 실행..."
gnome-terminal -- bash -c "
    source /opt/ros/humble/setup.bash
    export TURTLEBOT3_MODEL=burger
    echo '=== Gazebo 시뮬레이션 시작 ==='
    ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py
    read -p 'Enter to close...'
" &

sleep 3

# 터미널 2: SLAM
print_info "터미널 2: SLAM 실행..."
gnome-terminal -- bash -c "
    source /opt/ros/humble/setup.bash
    export TURTLEBOT3_MODEL=burger
    echo '=== SLAM Toolbox 시작 ==='
    sleep 5  # Gazebo가 완전히 로드될 때까지 대기
    ros2 launch turtlebot3_slam slam.launch.py slam_params_file:=slam_params.yaml
    read -p 'Enter to close...'
" &

sleep 2

# 터미널 3: RVIZ
print_info "터미널 3: RVIZ 시각화 실행..."
gnome-terminal -- bash -c "
    source /opt/ros/humble/setup.bash
    export TURTLEBOT3_MODEL=burger
    echo '=== RVIZ 시작 ==='
    sleep 7  # 다른 노드들이 준비될 때까지 대기
    rviz2 -d slam_config.rviz
    read -p 'Enter to close...'
" &

sleep 2

# 터미널 4: Teleop
print_info "터미널 4: Teleop (원격 제어) 실행..."
gnome-terminal -- bash -c "
    source /opt/ros/humble/setup.bash
    export TURTLEBOT3_MODEL=burger
    echo '=== Teleop 시작 ==='
    echo '제어 키:'
    echo '  w: 전진'
    echo '  s: 후진'
    echo '  a: 좌회전'
    echo '  d: 우회전'
    echo '  space: 정지'
    sleep 9
    ros2 run turtlebot3_teleop teleop_keyboard
    read -p 'Enter to close...'
" &

print_info ""
print_info "✅ SLAM 실습이 시작되었습니다!"
print_info ""
print_warning "다음 단계:"
print_warning "1. RVIZ에서 Fixed Frame을 'map'으로 변경"
print_warning "2. RVIZ에서 /scan과 /map 토픽 추가"
print_warning "3. Teleop으로 로봇을 움직여 맵 생성"
print_warning "4. 충분히 주행한 후, 맵 저장:"
print_warning "   ros2 run nav2_map_server map_saver_cli -f ~/my_map"
print_warning ""
print_warning "Ctrl+C를 누르면 모든 터미널이 종료됩니다."

# 백그라운드 프로세스 대기
wait
