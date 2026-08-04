# TurtleBot 3 SLAM 기초 실습 가이드

## 📌 강의 개요

이 강의는 **ROS 2 Humble** 환경에서 **TurtleBot 3**를 이용하여 SLAM(Simultaneous Localization and Mapping) 기초를 배우는 실습 과정입니다.

- **대상**: ROS 2 기초 이해자
- **예상 소요시간**: 120분
- **학습 환경**: Gazebo 시뮬레이션
- **사용 패키지**: slam_toolbox, turtlebot3

## ⏱️ 강의 구성

| 구간 | 내용 | 시간 |
|------|------|------|
| **1부** | SLAM 이론 기초 | 20분 |
| **2부** | 환경 설정 및 검증 | 15분 |
| **3부** | SLAM 실행 및 맵 생성 | 40분 |
| **4부** | 자율주행 네비게이션 | 30분 |
| **5부** | 트러블슈팅 | 15분 |

## 📚 학습 목표

이 강의를 마친 후 다음을 할 수 있습니다:

✅ SLAM의 개념 이해 (Localization, Mapping)  
✅ Gazebo에서 TurtleBot 시뮬레이션 실행  
✅ SLAM 패키지를 이용한 자동 맵 생성  
✅ 생성된 맵을 저장하고 관리  
✅ 네비게이션 스택으로 자율주행 구현  

## 🚀 빠른 시작 (Quick Start)

```bash
# 1. 환경 설정
source /opt/ros/humble/setup.bash

# 2. SLAM 실행
ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py
ros2 launch turtlebot3_slam slam.launch.py slam_params_file:=slam_params.yaml

# 3. RVIZ에서 맵 시각화
rviz2 -d slam_config.rviz

# 4. 맵 저장
ros2 run nav2_map_server map_saver_cli -f ~/map
```

## 📖 상세 가이드

각 섹션별 상세 가이드를 참고하세요:

- **[1부: SLAM 이론](01_theory.md)** - SLAM이 무엇인지, 왜 필요한지 이해
- **[2부: 환경 설정](02_setup_environment.md)** - ROS 2 Humble에서 TurtleBot 환경 구성
- **[3부: SLAM 실습](03_slam_practice.md)** - 직접 SLAM을 실행하고 맵 생성
- **[4부: 네비게이션](04_navigation.md)** - 생성된 맵으로 자율주행 구현
- **[5부: 트러블슈팅](05_troubleshooting.md)** - 문제 해결 방법

## 💡 필수 사전 지식

- ROS 2 기초 (노드, 토픽, 서비스)
- Linux 터미널 기본 사용
- 좌표계 개념 (base_link, odom, map)

## 🛠️ 시스템 요구사항

```
OS: Ubuntu 22.04 LTS
ROS 2: Humble
Gazebo: 11.0+
Python: 3.10+
메모리: 4GB 이상 권장
```

## 📝 실습 파일 구조

```
├── launch/          - ROS 2 launch 파일
├── worlds/          - Gazebo 월드 파일
├── rviz/            - RVIZ 설정 파일
├── scripts/         - 실행 스크립트
└── *.md             - 학습 가이드 문서
```

## ✨ 주요 학습 포인트

### SLAM이란?
자율주행 로봇이 **미지의 환경에서 자신의 위치를 파악(Localization)하면서 동시에 맵을 생성(Mapping)**하는 기술입니다.

### 왜 중요한가?
- 로봇이 외부 GPS 없이 독립적으로 주행 가능
- 새로운 환경에 적응 가능
- 자율주행, 드론, 청소 로봇 등에 필수 기술

### 실습 환경 구성
- **Gazebo**: 로봇 물리 시뮬레이션
- **SLAM Toolbox**: SLAM 알고리즘 구현
- **RVIZ**: 센서 데이터 및 맵 시각화
- **Nav2**: 네비게이션 스택

## 🎓 추가 학습 자료

- [ROS 2 공식 문서](https://docs.ros.org/en/humble/)
- [TurtleBot 3 공식 위키](https://emanual.robotis.com/docs/en/platform/turtlebot3/)
- [SLAM Toolbox GitHub](https://github.com/SteveMacenski/slam_toolbox)

## ❓ 자주 묻는 질문

**Q1: SLAM과 네비게이션의 차이는?**  
A: SLAM은 맵을 **생성**하는 것, 네비게이션은 생성된 맵에서 **이동**하는 것입니다.

**Q2: 실시간 SLAM이 필요한 이유는?**  
A: 미리 만들어진 맵이 없는 환경에서 로봇이 스스로 길을 찾아야 하기 때문입니다.

**Q3: LiDAR가 없으면 SLAM을 못 하나?**  
A: 아닙니다. 카메라 기반 Visual SLAM도 있지만, 이 강의에서는 LiDAR 기반 SLAM을 다룹니다.

## 🤝 피드백 및 질문

이 교육자료에 대한 의견이나 개선사항은 언제든지 제시해주세요!

---

**마지막 업데이트**: 2026년 8월  
**교육자**: 자율주행부트캠프
