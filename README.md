![Logo](assets/links_its.png)

# Workspace for out-of-the-box Helios 16 P Deploy

This project aims to integrate the Robosense Helios 16 P on a Go1 Unitree robot dog and to let it navigate through ROS 2 Humble.

§


---


# Content

This project borns as an applicative oriented project, here you will find ready for building containers workspaces related to Robosense Helios16p LIDAR and go1 unitree robot:

folder | runs on | what it does
-------|---------|-------------
helios16p_kiss-icp_cyclone | dog (Jetson Xavier) | LiDAR drivers, Kiss-ICP odometry, /scan, go1 MCU bridge (/cmd_vel)
zenoh_go1 | dog (rpi4) | Zenoh ros2 bridge router, sends the dog topics on wifi
.go1_rpi4_files | dog (rpi4) | systemd service and scripts that start / stop the containers at boot, wifi configuration
zenoh_client | laptop | Zenoh ros2 bridge client, receives the dog topics
go1_navigation (submodule) | laptop | Navigation 2 with upstream Humble components only: goal from Rviz, obstacle avoidance (MPPI), collision monitor, stops on cancel, unreachable goals, lost scan or lost link
go1_teach_repeat (submodule) | laptop | Teach & Repeat: the dog follows a recorded route

```
 DOG                                                     LAPTOP
 Jetson: helios16p_kiss-icp_cyclone  (domain 3)          go1_navigation / go1_teach_repeat  (domain 7)
   /scan, /tf, /tf_static, /kiss/odometry  ─┐                      ▲      │ /cmd_vel
   /cmd_vel ◄───────────────────────────────┼──┐                   │      ▼
 rpi4: zenoh_go1 router ◄───────────────────┘  └──── wifi ────► zenoh_client
```

Context:

- Working frequency: 10 Hz (Helios 16 P)

- Mainly indoor

- Main board: Nvidia Jetson Xavier NX (6-core NVIDIA Carmel Arm v8.2 64-bit, max 1.9 GHz)

- Odometry: LiDAR ICP odometry only (Kiss-ICP), go1's internal odometry is not used

- Environment: Ubuntu 22.04 LTS, ROS 2 Humble, every component in a docker container

The wifi setup: the dog (rpi4 with zenoh_go1, Jetson with the SLAM pipeline) and one or more client hosts (zenoh_client + go1_navigation, go1_teach_repeat or another ROS interfacer)
are connected to the same router.

  **NOTE:* ROS_DOMAIN_ID is 3 on the dog and 7 on the laptop, ROS_LOCALHOST_ONLY is 0 everywhere, RMW is Eclipse Cyclone DDS.
           Go1's boards have docker-compose 1.21, the compose files use the 2.4 syntax for this reason.


---

# § Helios16p Kiss-ICP 

The helios16p_kiss-icp_cyclone container workspace contains:

- The helios16p_ws ros2 humble workspace

- A passwd.txt for configuring your users passwords

- A build.sh script for building your container (native architecture, auto-detected)

- A run.sh script for running the container for debugging, it mounts helios16p_ws to /home/admin/debug_build

- An entrypoint.sh to let you tune the container's boot, actually it starts the main launch file

- An xml config file for Eclipse Cyclone DDS rmw (if you use Eprosima Fast DDS, comment the lines pointed out in the Dockerfile)

- The dockerfile needed for the build and a docker-compose.yaml file (restart: on-failure) to spin the container using compose

The wrapper (helios16p_cane_robot) ties together LiDAR SDK (decoder interface), Kiss-ICP (odometry), pointcloud_to_laserscan (planes projection to /scan),
cloudini (data compression for the transfer), unitree_legged_real (MCU bridge), unitree_nav (translation layer to HighCmd) and go1_description (model broadcasting).

---

## § Kiss-ICP pipeline 

Kiss-ICP computes the odometry from the LiDAR only, every frame goes through:

1. Deskewing: compensates the motion during the LiDAR sweep

2. Downsampling: voxel grid (voxel_size, max_points_per_voxel)

3. ICP: point to point registration against the local map, with an adaptive threshold

4. Map: the registered frame updates the local voxel map

Build requirements (already handled by the Dockerfile): cmake from pip (4.3.2), CMAKE_POLICY_VERSION_MINIMUM=3.10, native build on the target architecture.

Strengths: plug-and-play, easy integration.

Critical aspects: CPU overhead and throttling on the Jetson, possible overfit of the configurations, low customization, divergence on some trajectories (see the benchmarks).

---

## § Helios16p Kiss-ICP Workspace structure 

In the helios16p_ws workspace there are the following packages:

package | origin | function
--------|--------|---------
rslidar_msg | https://github.com/RoboSense-LiDAR/rslidar_msg | msg structure expected by rslidar_sdk
rslidar_sdk | https://github.com/RoboSense-LiDAR/rslidar_sdk | Helios 16 P drivers (rslidar_sdk_node)
kiss_icp | https://github.com/PRBonn/kiss-icp | LiDAR odometry pipeline, odom -> base_link tf
helios16p_cane_robot | custom wrapper package | launch files, Kiss-ICP and LiDAR configs, urdf (xacro)
pointcloud_to_laserscan | fork of https://gitlab.epfl.ch/create-lab/robocup_at_home/epfl-robocup/-/tree/v1.0/pointcloud_to_laserscan | /rslidar_points -> /scan for Navigation 2
go1_description | https://github.com/unitreerobotics/unitree_ros/tree/master/robots/go1_description | go1 model, demo launch file
vicon_receiver | https://github.com/OPT4SMART/ros2-vicon-receiver | vicon trajectory recording
ros2_unitree_legged_msgs | https://github.com/unitreerobotics/unitree_ros_to_real/tree/master/unitree_legged_msgs | unitree legged messages
unitree_legged_real | fork of https://github.com/unitreerobotics/unitree_ros_to_real/tree/master/unitree_legged_real | bridge with go1's MCU, internal odom and imu
unitree_nav_interfaces | https://github.com/ngmor/unitree_nav/tree/main/unitree_nav_interfaces | interfaces of unitree_nav
unitree_nav | fork of https://github.com/ngmor/unitree_nav | Twist -> HighCmd, /cmd_vel to the dog (cmd_processor)
cloudini_ros | https://github.com/facontidavide/cloudini/tree/main/cloudini_ros | about 50% compression of /rslidar_points for the wifi

For bare deployment go1_description and vicon_receiver are not needed, they are used by the demo and vicon launch files.

---


## § Launch file parameters 

helios16p_cane_robot.launch.py is the main launch file, the one to run on the go1. Its parameters:

- simulate:=True/False -> plays a ros bag instead of using the LiDAR, by default its False.

- bagfile:='<your/bag/path>' -> the bag played with simulate:=True.

- setrange:='<yaml file in helios16p_cane_robot/configs>' -> Kiss-ICP configuration, by default its mrange100.yaml (the container starts with test_mrange8_vs0.2_5pt.yaml).

- lidar_config:='<yaml file>' -> LiDAR driver configuration.

- topic:='<topic>' -> input pointcloud, by default its /rslidar_points.

- nomap:=True/False -> disables the static map -> odom tf, by default its True (Navigation 2 provides it).

- nolidar / nokiss / nolegged / noscan:=True/False -> disable LiDAR driver, Kiss-ICP, unitree_legged nodes or pointcloud_to_laserscan, by default they are False.

- state_publisher:=True/False -> robot_state_publisher, by default its False.

- compressed_clouds:=True/False -> cloudini_ros compression, by default its True.

- visualize:=True/False -> Rviz, by default its False (recommended for performances).

- visualize_clouds:=True/False -> Kiss-ICP debug clouds, by default its True.

- base_frame / odom_frame:=<str> -> frames names, by default base_link and odom.

- publish_odom_tf / invert_odom_tf:=True/False -> odometry tf publishing and inversion, by default True and False.

- enable_internal_publish:=True/False -> publishes go1's internal odom and imu (internal_odom_go1, internal_imu_go1 frames and topics), by default its False.

For granular tuning (movement thresholds, deskew, voxel size) use the yaml config files.

---


## § Configuration files 

The folder "configs" of helios16p_cane_robot holds the Kiss-ICP configurations (mrange<N>.yaml), the matching LiDAR configurations (lidar_config_mr<N>.yaml),
the test_mrange8_* configurations used for tuning and the Rviz sessions.

[STABLE]
mrange 5, 6, 7, 8, 9, 10, 15, 20, 25, 30 and the base 100 config [m]

The configuration in use is **test_mrange8_vs0.2_5pt.yaml** (set in entrypoint.sh, with lidar_config_mr8.yaml), chosen with the benchmarks below:

section | parameter | value
--------|-----------|------
data | deskew | True
data | max_range / min_range | 8.0 / 0.35 m (the LiDAR blind range)
mapping | voxel_size | 0.2 m
mapping | max_points_per_voxel | 5
adaptive_threshold | initial_threshold | 2.0
adaptive_threshold | min_motion_th | 0.1
registration | max_num_iterations | 100
registration | convergence_criterion | 0.0001
registration | max_num_threads | 0 (all the cores)

Keep in mind that if you change the Kiss-ICP max range you might want to change the LiDAR one too, reducing only the pipeline threshold could burden your maps.

The configurations were first tuned on an AMD Ryzen 5 3450U (4 cores, 8 threads, 2.1 GHz): those said stable could be otherwise with your hardware, on the Jetson the CPU is the bottleneck.

---

## § Launch description 
 
**NODE** | robot_state_publisher: Displays the urdf, accordingly to frames (state_publisher:=True).

**NODE** | static_transform_map_to_odom: map -> odom static tf (nomap:=False).

**NODE** | static_transform_base_frame_to_rslidar: base_link -> rslidar static tf.

**PROCESS** | bag_start_process: Plays the bag with the correct clock (simulate:=True).

**LAUNCH** | unitree_legged_real_launch: udp_high, jsp_high and cmd_processor nodes, bridge with go1's MCU.

**NODE** | rslidar_sdk: LiDAR driver, publishes /rslidar_points (simulate:=False).

**NODE** | cloudini_ros: /rslidar_points -> /rslidar_points/compressed (compressed_clouds:=True).

**LAUNCH** | pointcloud_to_laserscan_launch: /rslidar_points -> /scan.

**NODE** | kiss_icp: LiDAR odometry, /kiss/odometry and odom -> base_link tf.

**NODE** | rviz2: Preconfigured session with raw data, odometry and map (visualize:=True).

Other launch files of helios16p_cane_robot:

- helios16p_cane_robot_demo.launch.py: visualization on a remote client, on_wifi:=True decompresses /rslidar_points/compressed.

- helios16p_cane_robot_vicon_track.launch.py: records vicon trajectory and pointclouds for benchmarks (vicon_host:=<vicon server ip>).

- helios16p_cane_robot_vicon_track_visualizer.launch.py: vicon tracking visualizer.

- helios16p_cane_robot_benchmark.launch.py: tests Kiss-ICP configurations (setrange) on a bag file.

---

## § Building 

```bash
cd helios16p_kiss-icp_cyclone
./build.sh                   # needs passwd.txt
docker-compose up -d         # or ./run.sh for debugging
```

If building from scratch outside the container, build first rslidar_msg, ros2_unitree_legged_msgs and unitree_nav_interfaces, they are required by the other packages.

---

# § Zenoh client and Zenoh router 

Two containers preconfigured to let you plug-and-play the data-sending setup between the dog and the laptop, based on Zenoh's Ros2 bridge (eclipse/zenoh-bridge-ros2dds:1.8.0).
They need no build: docker-compose.yaml (or run.sh for debugging) runs the official image and mounts entrypoint.sh, the Cyclone DDS config and the zenoh json configs.

container | ROS domain | zenoh mode | config in use (entrypoint.sh) | other configs
----------|------------|------------|-------------------------------|--------------
zenoh_go1 | 3 | router, listens on tcp/7447 on wlan0, restart: on-failure | zenoh_config_router_demo.json | zenoh_config_router_zep.json
zenoh_client | 7 | client, connects to the router and retries forever | zenoh_config_demo.json | zenoh_config_zeppelin.json, zenoh_config_links_guest.json

Bridged topics: /scan, /tf, /tf_static, /kiss/odometry from the dog, /cmd_vel to the dog (plus the Kiss-ICP clouds and /rslidar_points/compressed on the router side).

On the dog, .go1_rpi4_files/zenoh_UP.service starts the router at boot (custom_scripts/zenoh_UP.sh) and the Kiss-ICP container on the Jetson (zenoh_AFTER.sh),
zenoh_REBOOT.sh restarts both.

**Note:* at the moment Zenoh's Ros2 bridge peer-to-peer configuration has some criticalities on Ros2 Humble, so only the router / client setup is included.

---

# § Go1 Navigation and Go1 Teach & Repeat (submodules)

The laptop side navigation workspaces are separate repositories, included here as git submodules, each one with its own README:

- go1_navigation (https://github.com/Rovarcore/go1_navigation): Navigation 2 on ROS 2 Humble with upstream components only, the dog reaches a goal set in Rviz avoiding static and dynamic obstacles (MPPI, collision monitor),
  stops on cancel, unreachable goals, lost scan or lost link; behaviour and known limits in its README.

- go1_teach_repeat (https://github.com/Rovarcore/go1_teach_repeat): Teach & Repeat, records a route by driving the dog and makes it follow it faithfully, stopping and waiting in front of obstacles.

To clone this workspace with the submodules:

```bash
git clone --recurse-submodules <this repository url>
```

or, if already cloned:

```bash
git submodule update --init
```

---

## § Benchmark for Kiss-icp

The cinematic curves have been compared with EVO (RPE: relative pose error, APE: absolute pose error) using the vicon tracking of the dog as ground truth,
the datasets have been produced for this purpose and will be accessible in the future.

*Benchmark I* - max range [m] (5 to 10, the most affected by the reduced max_range and so the most prone to angular error, and the base 100), translational RPE / APE:

trajectory | duration (s) | nr. of poses | path length (m)
-----------|--------------|--------------|----------------
Linear (L) | 73.40 | 3816 | 24.5491
Inclinations (I) | 77.04 | 5064 | 8.4849
Rotations (R) | 44.16 | 2782 | 6.8828
Inclinations and Rotations (Ir) | 130.85 | 8235 | 13.7381
Snake-like (S) | 141.80 | 9018 | 47.4038
Variety (V) | 219.22 | 13978 | 40.2368

-----| *(L)* | *(L)* | *(I)* | *(I)* | *(R)* | *(R)* | *(Ir)*| *(Ir)*| *(S)* | *(S)* | *(V)* | *(V)*
-----|-------|-------|-------|-------|-------|-------|-------|-------|-------|-------|-------|-------
-----| RPE % | APE % | RPE % | APE % | RPE % | APE % | RPE % | APE % | RPE % | APE % | RPE % | APE % 
 5   | 0.181 | 0.435 | 0.523 | 1.258 | 0.427 | 0.947 | 0.180 | 0.716 | 0.121 | 1.245 | 0.142 | 2.489 
 6   | 0.213 | 2.937 | 0.566 | 1.319 | 0.395 | 0.916 | 0.350 | 0.815 | 0.119 | 1.211 | 0.174 | 0.931 
 7   | 0.216 | 2.947 | 0.573 | 1.287 | 0.384 | 0.938 | 0.264 | 0.600 | 0.128 | 1.222 | 0.176 | 0.912 
 8   | 0.215 | 2.947 | 0.572 | 1.307 | 0.379 | 0.935 | 0.253 | 0.597 | 0.143 | 1.214 | 0.186 | 1.056 
 9   | 0.215 | 2.951 | 0.606 | 1.636 | 0.367 | 0.942 | 0.248 | 0.607 | 0.144 | 1.204 | 0.096 | 2.527 
 10  | 0.214 | 2.961 | 0.534 | 1.288 | 0.326 | 0.949 | 0.139 | 0.779 | 0.140 | 1.473 | 0.142 | 2.328 
 100 | 0.224 | 2.955 | 0.630 | 1.597 | 0.353 | 0.982 | 0.259 | 0.665 | 0.177 | 1.223 | 0.237 | 0.887

Candidate: 8 m (5 m and 9 m show a possible overfit on some trajectories).

*Benchmark II* - points per voxel with max range 8 m and voxel size 0.2 m, translational RPE / APE, on longer trajectories (L 587.6770 m, Ir 171.0419 m, V 279.4183 m):

points/voxel | (L) RPE % | (L) APE % | (L) frames | (Ir) RPE % | (Ir) APE % | (Ir) frames | (V) RPE % | (V) APE % | (V) frames
-------------|-----------|-----------|------------|------------|------------|-------------|-----------|-----------|-----------
3  | 0.0269 | 0.1663 | 8798 | 0.0218 | 0.1694 | 9281 | 0.0204 | 0.3928 | 9145
4  | 0.0274 | 0.1799 | 8799 | 0.0412 | 0.1742 | 6724 | 0.0217 | 0.4008 | 8825
5  | 0.0165 | 0.0462 | 8787 | 0.0259 | 0.1734 | 6814 | 0.0221 | 0.3983 | 8470
6  | 0.0258 | 0.1227 | 8796 | 0.0286 | 0.1789 | 5726 | 0.0237 | 0.3872 | 8019
7  | 0.0273 | 0.1458 | 8797 | 0.0313 | 0.1685 | 5503 | 0.0243 | 0.3781 | 7747
8  | 0.0134 | 0.0182 | 8778 | 0.0350 | 0.1854 | 4903 | 0.0244 | 0.3768 | 7379
9  | 0.0244 | 0.1258 | 8788 | 0.0628 | 0.1689 | 4484 | 0.0261 | 0.3965 | 7101
10 | 0.0274 | 0.1799 | 8766 | 0.0461 | 0.1754 | 4325 | 0.0283 | 0.3962 | 6670

*Benchmark III* - points per voxel, rotational RPE / APE on the same trajectories:

points/voxel | (L) RPE [deg/m] | (L) APE [deg] | (Ir) RPE [deg/m] | (Ir) APE [deg] | (V) RPE [deg/m] | (V) APE [deg]
-------------|-----------------|---------------|------------------|----------------|-----------------|--------------
3  | 0.0038 | 5.5167 | 0.1401 | 161.1433 | 0.0172 | 64.2219
4  | 0.0037 | 5.3634 | 0.3470 | 170.8456 | 0.0253 | 58.8009
5  | 0.0034 | 5.2058 | 0.3078 | 161.9873 | 0.0163 | 32.6582
6  | 0.0036 | 5.7397 | 0.3263 | 93.9499 | 0.0267 | 60.8281
7  | 0.0036 | 5.1389 | 0.2675 | 165.5774 | 0.0159 | 59.4804
8  | 0.0026 | 4.8538 | 0.3488 | 96.9034 | 0.0150 | 48.0801
9  | 0.0036 | 5.3521 | 0.4755 | 104.3573 | 0.0150 | 176.6876
10 | 0.0036 | 5.1726 | 0.4857 | 161.0113 | 0.0212 | 47.7692

Chosen: 5 points per voxel. The frames number falls with more points per voxel (CPU overhead, frames dropped), with 9 points the variety trajectory diverges,
the rotations (Ir) are the hardest case for the rotational error.

---

## § Next steps 

Soon there will be:

- Better kiss-icp configurations with more detailed values for different borderline config sets on Jetson Xavier board.

- Low obstacles detection, lowering min_height of pointcloud_to_laserscan (actually only obstacles from the LiDAR height upwards are seen).

---

## § Infos on the project 

This project is currently a cooperational project led by Links Foundation and ITS Meccatronica e Aerospazio Piemonte (MAP).
