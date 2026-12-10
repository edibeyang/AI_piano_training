# AI Piano Training — 智能钢琴私教

> 从节拍器进化为全方位 AI 私教：实时纠错 × 智能辅助 × 创作分析

---

## 项目简介

本项目利用 AI 技术将传统钢琴练习升级为沉浸式智能训练体验，功能对标虫虫钢琴并加入全面的 AI 能力。**主要目标平台为 iPad（iPadOS）**，充分利用大屏幕的空间优势实现乐谱与反馈面板的并排布局，并支持 Apple Pencil 手动标注指法。支持麦克风、蓝牙 MIDI、有线 MIDI 三种输入方式，覆盖从基础技巧纠错到辅助创作的完整学习闭环。

---

## 输入方式

| 输入方式 | 精度 | 延迟 | 适用场景 |
|----------|------|------|----------|
| 麦克风采集 | 中（受环境噪音影响） | 低 | 无 MIDI 设备时的通用方案 |
| 蓝牙 MIDI（BLE-MIDI） | 高 | 约 3–10 ms | 电钢琴无线连接，主要输入方式 |
| 有线 MIDI（USB-C OTG） | 高 | 极低 | 追求零延迟的固定桌面方案 |

---

## 三大核心维度

### 1. 实时纠错

| 功能 | 说明 |
|------|------|
| 音符实时追踪 | 弹奏位置实时高亮，谱面自动滚动跟随 |
| 错音标注 | 弹错时立即在谱面标红，结束后汇总错误统计 |
| 节奏偏差检测 | 检测抢拍 / 拖拍，时间轴可视化展示节奏波动 |
| 力度分析 | 显示每个音符触键力度，与乐谱强弱标记对比 |
| 连音 / 断音检测 | 识别 legato / staccato 的执行质量 |
| 踏板使用评估 | 通过 MIDI 信号检测延音踏板踩踏时机是否合理 |
| 即时语音反馈 | 每段练习结束后 Claude 生成自然语言点评 |

### 2. 智能辅助工具

| 功能 | 说明 |
|------|------|
| 乐谱库 | 内置精选曲目，支持按风格、难度、作曲家筛选搜索；MIDI 合成试听 |
| 乐谱导入 | 上传 PDF（Audiveris OMR 识别）或 MIDI 文件，加入个人曲库 |
| 乐谱渲染 | App 内五线谱高质量渲染，支持缩放、翻页、自动滚谱 |
| 智能指法编配 | 导入乐谱后自动生成最优指法（1–5 指标注于谱面），考虑手型、跨度、声部连接 |
| 指法说明与调整 | 点击任意标注显示选择理由；支持手动覆盖并保存个人版本 |
| 自适应节拍器 | 错误密集区自动降速，熟练后逐步回升至目标速度 |
| 分段循环练习 | 框选任意小节 A-B 循环，自动标记高错误率小节生成专项计划 |
| 分手练习 | 单独练左手 / 右手，MIDI 可区分左右手声部 |
| 难度自适应 | 根据历史表现动态调整推荐曲目难度 |
| 个性化训练计划 | AI 生成每日 / 每周练习路线，结合目标与薄弱环节 |
| 进步可视化 | 练习日历热力图 + 音准率、节奏稳定性、力度控制成长曲线 |

### 3. 创作与分析

| 功能 | 说明 |
|------|------|
| 演奏风格分析 | 对比多次演奏，提炼个人风格特征（力度倾向、速度习惯等） |
| 名家演奏对比 | 选取大师录音，逐小节对比弹奏差异 |
| 即兴伴奏生成 | 根据用户弹奏的旋律实时生成和声与伴奏织体 |
| 作曲辅助 | 输入主题旋律，AI 延展生成完整段落或变奏 |
| 练习报告 | 每次练习自动生成结构化报告，可导出分享 |

---

## 技术架构

```
┌────────────────────────────────────────────────────────┐
│                 Mobile App（iOS / Android）              │
│                                                        │
│  ┌──────────┐  ┌─────────────┐  ┌──────────────────┐  │
│  │  麦克风   │  │ 蓝牙 MIDI   │  │  有线 MIDI       │  │
│  │  采集     │  │ (BLE-MIDI)  │  │  (USB-C OTG)     │  │
│  └─────┬────┘  └──────┬──────┘  └────────┬─────────┘  │
│        └──────────────┴──────────────────┘             │
│                        │                               │
│  ┌─────────────────────▼─────────────────────────────┐ │
│  │  本地处理层                                        │ │
│  │  - 音高检测：CREPE (TFLite on-device)              │ │
│  │  - 节奏分析：onset detection                       │ │
│  │  - MIDI 解析 / 乐谱渲染 / SoundFont 合成试听       │ │
│  └─────────────────────┬─────────────────────────────┘ │
└────────────────────────┼───────────────────────────────┘
                         │ HTTPS / WebSocket
┌────────────────────────▼───────────────────────────────┐
│                    Cloud Backend                        │
│                                                        │
│  ┌──────────────┐   ┌──────────────────────────────┐  │
│  │   FastAPI    │   │        AI 分析服务            │  │
│  │  REST + WS   │   │  - Claude API（点评/指法说明）│  │
│  └──────────────┘   │  - 音符校对引擎 + DTW 对齐   │  │
│                     │  - 指法编配（HMM 模型）       │  │
│  ┌──────────────┐   │  - PDF OMR（Audiveris）       │  │
│  │  PostgreSQL  │   │  - 风格分析 / 伴奏生成        │  │
│  │  用户/进度   │   └──────────────────────────────┘  │
│  ├──────────────┤                                      │
│  │    Redis     │                                      │
│  │  实时状态缓存 │                                      │
│  └──────────────┘                                      │
└────────────────────────────────────────────────────────┘
```

---

## 技术选型

| 层级 | 技术 |
|------|------|
| 移动端框架 | SwiftUI（iPad 原生，iPadOS 16+）；Android 为次要目标，后期以 Flutter 补充 |
| iPad 布局 | Split View 双栏：左侧乐谱 + 右侧反馈面板；Stage Manager 多窗口支持 |
| Apple Pencil | PencilKit 集成，手写标注指法与练习备注 |
| 音频采集 | AVAudioEngine（原生，低延迟） |
| 蓝牙 MIDI | CoreBluetooth + CoreMIDI（BLE-MIDI）；iPad 免配对直连电钢琴 |
| 有线 MIDI | CoreMIDI + USB-C 直连（iPad Pro/Air 原生支持，无需 OTG 转接） |
| MIDI 合成（试听） | FluidSynth + SoundFont（本地离线） |
| 音高检测 | CREPE 量化模型（TFLite，on-device） |
| 节奏对齐 | DTW（动态时间规整）|
| 乐谱渲染 | OpenSheetMusicDisplay（Flutter WebView 嵌入） |
| PDF OMR | Audiveris（云端，PDF → MusicXML） |
| MIDI 解析 | pretty_midi / music21（后端） |
| 指法编配 | Piano-Fingering HMM 模型（后端推断） |
| AI 点评 | Claude API（claude-sonnet-4-6） |
| 伴奏生成 | Magenta / MusicGen |
| 后端 | Python + FastAPI + WebSocket |
| 数据库 | PostgreSQL + Redis |
| 部署 | Docker + 云服务器（国内可用区） |

---

## 开发路线图

**规范：每个功能特性必须附带对应测试，功能与测试在同一 PR 中提交。**

### Phase 1 — 乐谱库 & 基础播放
- [ ] SwiftUI 项目初始化（iPad，iPadOS 16+）
- [ ] Split View 双栏布局框架（左：乐谱，右：反馈/工具面板）
- [ ] 本地曲库 UI：列表、搜索、收藏、难度筛选 · 测试：XCTest UI 测试覆盖筛选逻辑
- [ ] MIDI 文件导入与解析 · 测试：单元测试，覆盖合法/非法/空文件
- [ ] FluidSynth 集成，MIDI 合成试听 · 测试：集成测试，验证音频输出不为空
- [ ] OpenSheetMusicDisplay 乐谱渲染 · 测试：Widget 测试，验证谱面元素渲染正确
- [ ] SQLite / 云端数据库同步 · 测试：单元测试，覆盖 CRUD 与同步冲突场景

### Phase 2 — 输入接入 & 实时纠错
- [ ] 麦克风采集 + CREPE 本地音高检测 · 测试：单元测试，用标准音频文件验证音高输出精度
- [ ] 蓝牙 MIDI（BLE-MIDI）设备扫描与连接 · 测试：集成测试，Mock BLE 设备扫描与数据帧解析
- [ ] 有线 MIDI（USB-C）设备连接 · 测试：单元测试，验证 MIDI 消息解析正确性
- [ ] 实时音符追踪：位置高亮 + 自动滚谱 · 测试：Widget 测试，验证追踪状态与 UI 同步
- [ ] 错音标红 + 节奏偏差 + 力度可视化 · 测试：单元测试，验证差异计算逻辑
- [ ] Claude API 集成，生成练习点评 · 测试：集成测试，Mock API 响应，验证解析与展示

### Phase 3 — 乐谱导入 & 智能指法
- [ ] PDF 乐谱上传，Audiveris OMR 识别为 MusicXML · 测试：后端单元测试，用样本 PDF 验证输出结构
- [ ] HMM 指法模型后端部署与推断 · 测试：单元测试，验证输出指法范围（1–5）与序列合法性
- [ ] 指法标注叠加渲染在乐谱上 · 测试：Widget 测试，验证标注位置与音符对齐
- [ ] 指法说明文字生成（Claude API） · 测试：Mock API，验证说明文字非空且与指法匹配
- [ ] Apple Pencil 手写指法标注（PencilKit）· 测试：单元测试，验证笔迹坐标映射到正确音符
- [ ] 用户自定义指法保存 · 测试：单元测试，覆盖保存、读取、重置流程

### Phase 4 — 智能辅助 & 进步追踪
- [ ] 自适应节拍器 · 测试：单元测试，验证错误率触发降速的阈值逻辑
- [ ] A-B 循环、分手练习 · 测试：单元测试，验证区间边界与声部过滤
- [ ] 难度自适应推荐 · 测试：单元测试，验证推荐算法在各历史表现下的输出
- [ ] 练习日历热力图 + 成长曲线 · 测试：Widget 测试，验证数据映射与渲染
- [ ] 练习报告生成 · 测试：单元测试，验证报告字段完整性

### Phase 5 — 创作与高级分析
- [ ] 名家演奏对比分析 · 测试：单元测试，验证差异矩阵计算
- [ ] 即兴伴奏实时生成 · 测试：集成测试，验证输出为合法 MIDI 流
- [ ] 演奏风格分析 · 测试：单元测试，验证特征提取结果格式
- [ ] 作曲辅助与变奏生成 · 测试：集成测试，Mock 模型，验证输出结构与时值合法性

---

## 目录结构

```
AI_piano_training/
├── ipad/                       # SwiftUI iPad 端（主平台）
│   ├── Sources/
│   │   ├── Audio/              # AVAudioEngine 采集、CREPE 音高检测
│   │   ├── MIDI/               # CoreMIDI、BLE-MIDI、MIDI 合成
│   │   ├── Score/              # 乐谱解析、渲染、指法显示
│   │   ├── Fingering/          # 指法编配调用、PencilKit 手写标注
│   │   ├── Practice/           # 练习模式（追踪、纠错、节拍器）
│   │   ├── Library/            # 曲库管理
│   │   ├── Stats/              # 进步统计、报告生成
│   │   └── UI/                 # SwiftUI 视图（Split View 布局）
│   ├── Tests/
│   │   ├── Unit/               # XCTest 单元测试
│   │   └── UI/                 # XCUITest UI 测试
│   ├── Resources/
│   │   ├── Soundfonts/         # FluidSynth SoundFont
│   │   ├── Models/             # Core ML 模型（CREPE）
│   │   └── Scores/             # 内置曲库
│   └── Package.swift
├── backend/                    # Python FastAPI 后端
│   ├── main.py
│   ├── routers/
│   ├── services/
│   │   ├── omr.py              # Audiveris PDF 识谱
│   │   ├── fingering.py        # HMM 指法编配
│   │   ├── alignment.py        # DTW 乐谱对齐
│   │   └── ai_review.py        # Claude API 点评
│   ├── tests/                  # pytest 测试
│   │   ├── unit/               # 单元测试
│   │   └── integration/        # 集成测试（含 Mock）
│   └── models/                 # 数据库模型
└── docs/                       # 设计文档 & 原型图
```

---

## 快速开始

```bash
# 克隆仓库
git clone https://github.com/edibeyang/AI_piano_training.git
cd AI_piano_training

# iPad 端（需 Xcode 15+，连接 iPad 或 iPad 模拟器）
cd ipad && swift build
open AIPianoTraining.xcodeproj

# 后端
cd backend
pip install -r requirements.txt
cp .env.example .env   # 填写 ANTHROPIC_API_KEY 等
uvicorn main:app --reload
```

---

## 蓝牙 MIDI 连接（Phase 2）

App 通过蓝牙 MIDI 连接电钢琴（如 Casio PX-S1100）：

1. 把 WU-BT10 蓝牙适配器插在琴身后的 USB-A 口上，琴开机（PX-S1100 本身无内置蓝牙）。
2. iPad 打开蓝牙，在 App 曲库侧栏底部点“连接键盘”，在系统列表里选择你的琴。
3. 连上后侧栏显示“已连接：设备名”，弹琴时实时显示按下的键（音名 + 力度），松开即消失。

技术上用 CoreMIDI 监听输入源 + 系统蓝牙 MIDI 选择器（`CABTMIDICentralViewController`），
不直接扫蓝牙。详见 `docs/2026-12-09.md`。

---

## License

MIT
