#!/bin/bash

# Usage: ./run_campus_experiment.sh <bag_file> [<bag_file> ...]
#
# Launches a tmux session with all COVINS components:
#   - roscore
#   - COVINS backend
#   - Per agent: image republish (left+right) + ORB-SLAM3 (stereo-inertial) + rosbag play
#
# Example (single agent):
#   ./run_campus_experiment.sh /data2/campus/10_14_thoth.bag
#
# Example (multi-agent):
#   ./run_campus_experiment.sh /data2/campus/10_14_thoth.bag /data2/campus/10_14_hathor.bag
#
# Robot names are auto-detected from bag filenames:
#   10_14_acl_jackal.bag -> acl_jackal
#   10_14_thoth.bag      -> thoth
#
# Inside tmux: Ctrl-b + n/p to switch windows, Ctrl-b + d to detach

CATKIN_WS=/root/covins_ws
SESSION="covins"

SOURCE_CMD="source /opt/ros/melodic/setup.bash && source $CATKIN_WS/devel/setup.bash 2>/dev/null; "

get_robot_name() {
    local basename=$(basename "$1" .bag)
    echo "$basename" | sed 's/^[0-9]\+_[0-9]\+_//'
}

if [ "$#" -lt 1 ]; then
    echo "Usage: $0 <bag_file> [<bag_file> ...]"
    echo ""
    echo "Available bags in /data2/campus/:"
    ls -1 /data2/campus/*.bag 2>/dev/null || echo "  (none found)"
    exit 1
fi

# Set server IP to localhost
sed -i 's/^sys\.server_ip:.*/sys.server_ip: "127.0.0.1"/' \
    "$CATKIN_WS/src/covins/covins_comm/config/config_comm.yaml"

# Kill existing session if any
tmux kill-session -t "$SESSION" 2>/dev/null || true

# Window 0: roscore
tmux new-session -d -s "$SESSION" -n "roscore"
tmux send-keys -t "$SESSION:roscore" "${SOURCE_CMD} roscore" Enter

sleep 2

# Window 1: backend
tmux new-window -t "$SESSION" -n "backend"
tmux send-keys -t "$SESSION:backend" "${SOURCE_CMD} rosrun covins_backend covins_backend_node" Enter

# Wait for backend to be ready (listening on port 9033)
echo "Waiting for backend to start on port 9033..."
while ! netstat -tln 2>/dev/null | grep -q ':9033 '; do
    sleep 1
done
echo "Backend is ready."

# Per-agent windows
AG_N=0
for BAG_FILE in "$@"; do
    ROBOT_NAME=$(get_robot_name "$BAG_FILE")

    # Window: republish left (infra1)
    tmux new-window -t "$SESSION" -n "repub_L${AG_N}"
    tmux send-keys -t "$SESSION:repub_L${AG_N}" \
        "${SOURCE_CMD} rosrun image_transport republish compressed in:=/${ROBOT_NAME}/forward/infra1/image_rect_raw raw out:=/realsense/infra1/image_rect_raw${AG_N}" Enter

    # Window: republish right (infra2)
    tmux new-window -t "$SESSION" -n "repub_R${AG_N}"
    tmux send-keys -t "$SESSION:repub_R${AG_N}" \
        "${SOURCE_CMD} rosrun image_transport republish compressed in:=/${ROBOT_NAME}/forward/infra2/image_rect_raw raw out:=/realsense/infra2/image_rect_raw${AG_N}" Enter

    # Window: ORB-SLAM3 (stereo-inertial with COVINS integration)
    tmux new-window -t "$SESSION" -n "orbslam_${AG_N}"
    tmux send-keys -t "$SESSION:orbslam_${AG_N}" \
        "${SOURCE_CMD} roslaunch ORB_SLAM3 launch_ros_d455_stereo.launch ag_n:=${AG_N} robot_name:=${ROBOT_NAME}" Enter

    # Window: rosbag play
    tmux new-window -t "$SESSION" -n "rosbag_${AG_N}"
    tmux send-keys -t "$SESSION:rosbag_${AG_N}" \
        "${SOURCE_CMD} sleep 5 && rosbag play ${BAG_FILE} --clock -s 30" Enter

    AG_N=$((AG_N + 1))
done

# Attach to tmux session
tmux select-window -t "$SESSION:backend"
tmux attach-session -t "$SESSION"
