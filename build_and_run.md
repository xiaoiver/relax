# 构建和运行指南

## 项目结构

```
MeditationApp/
├── MeditationApp.xcodeproj/          # Xcode项目文件
│   └── project.pbxproj
├── MeditationApp/                    # 主应用代码
│   ├── MeditationAppApp.swift        # 应用入口
│   ├── ContentView.swift             # 主视图
│   ├── MeditationFormView.swift      # 表单视图
│   ├── AudioPlayerView.swift         # 播放器视图
│   ├── AudioManager.swift            # 音频管理器
│   ├── MeditationData.swift          # 数据模型
│   ├── Assets.xcassets/              # 资源文件
│   └── Preview Content/              # 预览资源
├── README.md                         # 项目说明
└── build_and_run.md                  # 本文件
```

## 构建步骤

### 1. 环境要求

- macOS 13.0+
- Xcode 15.0+
- iOS 16.0+ (目标设备)

### 2. 打开项目

```bash
# 进入项目目录
cd MeditationApp

# 使用Xcode打开项目
open MeditationApp.xcodeproj
```

### 3. 配置签名

1. 在 Xcode 中选择项目根节点
2. 选择"MeditationApp" target
3. 在"Signing & Capabilities"标签页中
4. 选择你的开发团队
5. 确保 Bundle Identifier 是唯一的

### 4. 运行项目

1. 选择目标设备 (iPhone 模拟器或真机)
2. 点击运行按钮 (⌘+R)
3. 等待构建完成并启动应用

## 功能测试

### 模拟器测试

- ✅ 界面布局和交互
- ✅ 表单选择功能
- ✅ 音频生成模拟
- ✅ 播放器界面
- ❌ 相机功能 (模拟器不支持)
- ⚠️ 音频播放 (可能有限制)

### 真机测试

- ✅ 所有功能完整支持
- ✅ 相机拍照
- ✅ 相册选择
- ✅ 音频播放
- ✅ 后台播放

## 常见问题

### Q: 构建失败怎么办？

A: 检查以下几点：

1. Xcode 版本是否满足要求
2. iOS 部署目标是否设置为 16.0+
3. 开发者证书是否配置正确

### Q: 相机权限被拒绝？

A: 确保在项目设置中添加了相机和相册访问权限描述

### Q: 音频播放没有声音？

A: 检查设备是否静音，音量是否调节正确

### Q: 应用在真机上崩溃？

A: 查看 Xcode 控制台日志，检查权限配置和代码逻辑

## 调试提示

1. **使用 Xcode 调试器**: 设置断点调试音频管理逻辑
2. **查看控制台日志**: 观察音频生成和播放状态
3. **测试不同配置**: 尝试各种环境、音色和时长组合
4. **检查内存使用**: 监控应用内存占用情况

## 部署注意事项

1. **App Store 部署**:

   - 需要添加隐私政策
   - 完善应用描述和截图
   - 测试所有功能

2. **企业部署**:

   - 配置企业证书
   - 设置分发渠道

3. **TestFlight 测试**:
   - 邀请测试用户
   - 收集反馈意见
