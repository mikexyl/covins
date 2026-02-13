#!/bin/bash
set -e

CATKIN_WS=/root/covins_ws
NR_JOBS=${1:-}

cd $CATKIN_WS

# Initialize catkin workspace
catkin init
catkin config \
  --extend /opt/ros/melodic \
  --merge-devel \
  --cmake-args -DCMAKE_BUILD_TYPE=RelWithDebInfo

# Build covins and dependencies
chmod +x src/covins/install_file.sh
./src/covins/install_file.sh $NR_JOBS

# Source the workspace
source devel/setup.bash

# Add source to entrypoint
grep -q "source.*covins_ws.*setup.bash" /ros_entrypoint.sh || \
  sed -i '/exec "$@"/i \
          source "${CATKIN_WS}/devel/setup.bash"' /ros_entrypoint.sh

# Build cv_bridge with correct OpenCV dependency
cd src
if [ ! -d "vision_opencv" ]; then
  git clone https://github.com/ros-perception/vision_opencv.git
  cd vision_opencv
  git checkout melodic
  cd cv_bridge
  sed -i '4d' CMakeLists.txt
  sed -i '3afind_package(catkin REQUIRED COMPONENTS rosconsole sensor_msgs opencv3_catkin)' CMakeLists.txt
else
  cd vision_opencv/cv_bridge
fi

cd $CATKIN_WS
catkin build ${NR_JOBS:+-j$NR_JOBS} cv_bridge
ldd devel/lib/libcv_bridge.so | grep opencv_core

# Build ORB_SLAM3 ROS node
catkin build ${NR_JOBS:+-j$NR_JOBS} ORB_SLAM3

echo "Build complete."
