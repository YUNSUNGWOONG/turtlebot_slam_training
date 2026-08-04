#!/bin/bash

##############################################################################
#
# TurtleBot3 네비게이션 한 줄 실행 스크립트
#
# 사용법:
#   ./run_navigation.sh
#
# 전제 조건:
#   - ~/my_map.pgm 및 ~/my_map.yaml이 존재해야 함
#   - 먼저 run_slam.sh로 맵을 생성했어야 함
#
# 이 스크립트는 다음을 자동으로 실행합니다:
#   1. Gazebo 시뮬레이션
#   2. 맵 서버 (저장된 맵 로드)
#   3. AMCL (로봇 위치 추정)
#   4. Nav2 (네비게이션 스택)
#   5. RVIZ 시각화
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

# 맵 파일 확인
print_info "저장된 맵 파일 확인 중..."
if [ ! -f ~/my_map.pgm ] || [ ! -f ~/my_map.yaml ]; then
    print_error "맵 파일을 찾을 수 없습니다."
    print_error "먼저 run_slam.sh로 맵을 생성하세요:"
    print_error "  ./run_slam.sh"
    exit 1
fi

print_info "맵 파일 확인 완료: ~/my_map.pgm, ~/my_map.yaml"

# TurtleBot3 모델 설정
export TURTLEBOT3_MODEL=burger
print_info "TurtleBot3 모델 설정: $TURTLEBOT3_MODEL"

# 필수 패키지 확인
print_info "필수 패키지 확인 중..."
for pkg in turtlebot3_gazebo nav2_bringup nav2_map_server rviz2; do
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

print_info "네비게이션 실습을 시작합니다!"
print_warning "다음 5개의 터미널이 자동으로 열립니다:"
echo "  1. Gazebo 시뮬레이션"
echo "  2. 맵 서버 (저장된 맵 로드)"
echo "  3. AMCL (로봇 위치 추정)"
echo "  4. Nav2 (네비게이션 스택)"
echo "  5. RVIZ 시각화"
echo ""
print_info "계속하려면 Enter를 누르세요..."
read

# 터미널 1: Gazebo
print_info "터미널 1: Gazebo 시뮬레이션 실행..."
gnome-terminal -- bash -c "
    source /opt/ros/humble/setup.bash
    export TURTLEBOT3_MODEL=burger
    echo '=== Gazebo 시뮬레이션 시작 (SLAM 없이) ==='
    ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py
    read -p 'Enter to close...'
" &

sleep 3

# 터미널 2: 맵 서버
print_info "터미널 2: 맵 서버 실행..."
gnome-terminal -- bash -c "
    source /opt/ros/humble/setup.bash
    export TURTLEBOT3_MODEL=burger
    echo '=== 맵 서버 시작 ==='
    sleep 5
    ros2 run nav2_map_server map_server --ros-args -p yaml_filename:=~/my_map.yaml
    read -p 'Enter to close...'
" &

sleep 2

# 터미널 3: AMCL
print_info "터미널 3: AMCL (위치 추정) 실행..."
gnome-terminal -- bash -c "
    source /opt/ros/humble/setup.bash
    export TURTLEBOT3_MODEL=burger
    echo '=== AMCL 시작 ==='
    sleep 7
    ros2 run nav2_amcl amcl --ros-args -p use_sim_time:=true
    read -p 'Enter to close...'
" &

sleep 2

# 터미널 4: Nav2
print_info "터미널 4: Nav2 네비게이션 스택 실행..."
gnome-terminal -- bash -c "
    source /opt/ros/humble/setup.bash
    export TURTLEBOT3_MODEL=burger
    echo '=== Nav2 네비게이션 스택 시작 ==='
    sleep 9
    ros2 launch nav2_bringup navigation_launch.py use_sim_time:=true map:=~/my_map.yaml
    read -p 'Enter to close...'
" &

sleep 2

# 터미널 5: RVIZ
print_info "터미널 5: RVIZ 시각화 실행..."
gnome-terminal -- bash -c "
    source /opt/ros/humble/setup.bash
    export TURTLEBOT3_MODEL=burger
    echo '=== RVIZ 시작 ==='
    sleep 11
    rviz2 -d nav_config.rviz
    read -p 'Enter to close...'
" &

print_info ""
print_info "✅ 네비게이션 실습이 시작되었습니다!"
print_info ""
print_warning "다음 단계:"
print_warning "1. RVIZ에서 Fixed Frame을 'map'으로 변경"
print_warning "2. RVIZ에서 /map과 /scan 토픽 추가"
print_warning "3. 2D Pose Estimate로 로봇의 초기 위치 설정"
print_warning "   (로봇이 있는 위치를 맵에서 클릭)"
print_warning "4. Nav2 Goal로 목표 지점 설정"
print_warning "   (도착하고 싶은 위치를 맵에서 클릭)"
print_warning "5. 로봇이 자동으로 주행합니다!"
print_warning ""
print_warning "Ctrl+C를 누르면 모든 터미널이 종료됩니다."

# 백그라운드 프로세스 대기
wait
