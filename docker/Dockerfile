# This is an auto generated Dockerfile for ros:desktop-full
# generated from docker_images/create_ros_image.Dockerfile.em
FROM osrf/ros:melodic-desktop-bionic

ENV CATKIN_WS=/root/covins_ws

# fix keys see (https://github.com/googlecartographer/cartographer_ros/issues/1323)
RUN apt-key adv --keyserver 'hkp://keyserver.ubuntu.com:80' --recv-key C1CF6E31E6BADE8868B172B4F42ED6FBAB17C654
RUN apt-key del 421C365BD9FF1F717815A3895523BAEEB01FA116

# install ros packages
RUN apt-get update && apt-get install -y \
                      wget \
                      ros-melodic-desktop-full \
                      ros-melodic-serial \
					  ros-melodic-pcl-ros\
                      software-properties-common\
                      python3-catkin-tools \
                      python3-wstool \
                      vim \
                      sudo \
					  net-tools\
                      autoconf \
                      mesa-utils\
	        	      gedit \
                      gdb \
                      cgdb \
                      && rm -rf /var/lib/apt/lists/*

RUN apt-get update && apt-get upgrade -y

# -------------------------------------------
# Libraries for building COVINS
# -------------------------------------------
RUN apt-get update && apt-get install -y \
                      cmake \
					  doxygen \
                      libgoogle-glog-dev \
                      libatlas-base-dev \
                      libsuitesparse-dev \
					  libyaml-cpp-dev \
					  libvtk6-dev \
					  libv4l-dev \
                      libomp-dev \
                      libglew-dev \
                      tmux

WORKDIR $CATKIN_WS
ENV TERM xterm
ENV PYTHONIOENCODING UTF-8
