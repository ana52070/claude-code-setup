---
title: 定位层深入理解：EKF + navsat_transform + TF树
date: 2026-06-22
lesson: lessons/0002-localization-layer.html
---

## 学到的内容

- navsat_transform 将 GPS 经纬度 → UTM 投影 → map 坐标系（第一次收到 GPS 的位置 = map 原点）
- EKF 维护 15 维状态向量：位置(3) + 姿态(3) + 速度(3) + 角速度(3) + 加速度(3)
- odom0_config/imu0_config/odom1_config 是 6×15 布尔矩阵，声明每个传感器观测哪些状态
- 协方差的含义：0 = "绝对精确"（错误！），小值 = 高信任，大值 = 低信任
- TF 分离设计：map→odom（EKF 修正） vs odom→base_link（里程计积分）
- use_odometry_yaw: false 是关键修复：从 GPS 双天线获取绝对航向
- 当前 costmap 旋转的 3 个假说：GPS 航向质量、EKF 初始化 yaw 跳变、odom 底板漂移

## 关键洞见

- EKF 的配置本质是"告诉滤波器如何信任每个传感器"——erring on 协方差要大不要小
- history_length 的 float/int 陷阱是 ROS2 Humble 的已知 bug
- 定位层问题排查要按"输入 → 处理 → 输出"的顺序：先确认传感器输入频率/质量，再看 EKF 日志，最后检查 TF 输出
