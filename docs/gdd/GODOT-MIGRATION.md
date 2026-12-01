# SipDiary 2 — Godot migration and pixel UI rebuild

> **Historical migration/design checkpoint; status pointer updated November 30, 2026.** Current target is native godot-0.3.0/schema 21 at source d0cf4f7. The dated rules/results below apply to their original snapshots; native daily unlocks/cards, starter execution/H001 acceptance and ten-call live smoke are now recorded. Current scope/evidence: [submission status](../status/SUBMISSION-STATUS.md), [GDD](INITIAL-GDD.md), [configuration](INITIAL-CONFIGURATION.md), [tracker](../status/PRODUCTION-TRACKER.md).

日期：2026-11-28（America/New_York）
状态：纯 Godot 原生可玩版本 `godot-0.1.0` 已实现；自动化与原生渲染检查已完成，真实双人设备验收待进行。详见 [运行说明](../../godot/README.md) 与 [原生证据](../../evidence/GODOT-NATIVE-2026-11-28.md)。

本次需求把引擎迁移与美术重制纳入项目范围，取代旧计划中对应的排除项。保留当前工作区的 `p07-0.17.0` / schema 18 玩法，包括未提交的三人对话试点。旧 Web 版本在迁移期间保留为规则参照与回归工具，Godot 成为目标运行端。课程批准、真人验收和线上模型验收仍各自记录，不能由此次范围变更推定通过。

## 1. 已确认的运行决策

| 决策 | 用户已确认方案 | 范围说明 |
| --- | --- | --- |
| 最终运行依赖 | Godot 4 + GDScript；离线 Scripted 模式不需要浏览器或 Node.js | 不采用 Node.js 玩法内核或过渡 sidecar |
| 主要双人设备 | 同键盘双人 + 键盘/单手柄 | 双手柄需新增 P1 手柄选择、两台独立设备分配和对应真机验收；不是当前 Web 输入能力的直接继承 |

用户已明确确认纯 Godot 与这两种主要输入组合。工程、测试与 CI 固定 Godot 4.5.2 Standard；已下载官方便携引擎至忽略目录 `.tools/godot` 并实际运行。可选 Agent 顾客通过 Godot HTTPRequest 直接访问服务，环境凭证仅由本机操作者配置，无 Node.js 服务依赖。

## 2. 视觉目标与像素规范

目标是温暖、紧凑的夜间酒吧：深紫黑背景、胡桃木吧台、奶油色文字、琥珀色重点。顾客、工作台与玩家是画面重点；诊断信息进入独立调试视图。所有玩家可见文案沿用项目既有英文，避免只更换视觉时引入翻译与字形缺失问题。

| 项目 | 统一规范 |
| --- | --- |
| 基准画布 | 960×540；默认窗口 1920×1080。`viewport` stretch、保持比例、整数倍缩放，剩余空间留边。至少检查 960×540、1366×768、1920×1080、2560×1440 |
| 世界与坐标 | 既有规则坐标 1240×900 保留；世界显示区按 0.5 倍映射到 620×450，位于 (12,56)。只量化绘制位置，碰撞/速度/距离用原始规则坐标计算 |
| 布局 | 顶部 40px 显示 Day、时钟、共享现金；右侧约 300px 放玩家操作与当前对话；底部显示上下文提示。规划、日结、周结为完整独立屏幕 |
| 网格 | 4px 排版网格，面板内边距 8px，面板间距 8/12px。整数位置、整数尺寸；禁止任意小数倍缩放图标和字体 |
| 色板 | Ink `#171622`、Panel `#252338`、Raised `#37334D`、Wood `#765041`、Cream `#F4E5C6`、Muted `#AC9FAD`、Amber `#E9AE54`、Mint `#74C6AE`、Rose `#DC7887`、Red `#DF6066`。可增加少量明暗阶，保持统一色板 |
| 字体 | 正文使用本项目原创 Sip Pixel 5×7 位图字形、10px 字号/行高；标题用整数2/4倍。字体与许可已随工程提交，禁止抗锯齿、子像素定位、系统字体和 emoji 混用 |
| 图标 | 主图标 16×16，提示图标 8×8；1px/2px 硬边；键帽、杯子、硬币、库存、洗杯、对话采用同一像素密度。图标旁保留文字，不能只靠图形猜操作 |
| 面板 | 2px 深色边框、1px 内高光、2px 硬阴影；直角或像素阶梯角。统一 NinePatch；禁止平滑圆角、模糊、渐变和连续旋转 |
| 玩家 | P1 Mint + 编号 1 + 方形标记；P2 Rose + 编号 2 + 菱形标记。身份同时出现在角色、输入卡、确认票与持杯提示，色觉差异下仍可辨 |
| 顾客与杯子 | 顾客保持现有编号/已知姓名规则；杯子绘制在持有者/槽位处，绑定状态由内核决定。持杯细节使用现有已知信息，不自动揭示隐藏配方、喜好或远端订单 |
| 动效 | 角色 idle 2 帧 / 2fps；行走 4 帧 / 8fps；互动反馈 3 帧 / 12fps；按钮按下偏移 1px，面板切换不超过 120ms。动效只读规则事件，不能借动画回调扣库存/付款 |
| 辅助选项 | Reduced Motion 关闭闪烁、飘字和行走弹跳，保留静态状态变化；耐心用长度、图标与文本同时表达；暂停/失焦停止模拟及动画 |

视觉参考为 [像素界面布局板](../../design/godot-pixel-board.svg)。它是早期排版/色板提案，不是运行截图。实际字体、面板、像素角色与设施已进入 Godot；[原生画面](../../evidence/godot/service.png) 是实际引擎渲染。最终美术审阅仍待用户验收。

## 3. 屏幕与双人流程

1. **Setup**：分别选择 P1/P2 控制器；选择 Scripted/Agent、Standard/Dialogue Pilot、1–7 测试天数。默认保留当前 Pilot 与七日配置。显示真实设备连接状态；Tutorial 仍保持 Coming soon，不在此次迁移中假造已实现内容。
2. **Planning**：菜单与五种原料的当前库存/采购量/单价集中呈现；实时现金、采购额、剩余现金；两条独立游标与两张确认票。任意有效修改撤销双方确认。无计时器，双方确认同一 revision 后才开门。
3. **Service**：固定共享镜头；保留三张桌子、六个吧台座位、一个 POS、五个工作槽与两格宽通道。靠近才显示可执行提示；各玩家对话卡独立显示，队友仍能移动。
4. **POS**：只有实际操作员能控制面板；其余玩家和班次继续。显示库存、菜单切换、End Shift、Close；提前收摊使用现有结算规则。
5. **Diary**：共享已知顾客日记，不暂停营业；只展示听到的线索、验证过的历史，诊断数据另放。
6. **Settlement / Result**：日结显示销售、采购、租金、流失、浪费及剩余资金；非最后一天提供 Next Day。周结沿用破产/利润目标判定，提供导出与返回 Setup。

## 4. Godot 实现边界

当前工程结构（场景布局由 GDScript 绘制）：

```text
godot/
  project.godot / export_presets.cfg
  scenes/main.tscn
  scripts/game.gd                 # 权威规则、七日、准备、归属、座位、经济
  scripts/geometry.gd             # 共享碰撞与导航
  scripts/conversation.gd         # 性格、对话与验证记忆
  scripts/input_router.gd         # 两路键盘 / P2 手柄
  scripts/agent.gd                # 本地队友策略
  scripts/main.gd                 # 像素 UI、绘制、输入上下文
  scripts/customer_provider.gd    # 可选原生 HTTP 模型适配器
  data/customers/                 # 随包分发的21份人物档案与schema
  assets/font/                   # 原创位图字体、图集与许可
  tests/                         # 原生规则、Web对照和场景输入测试
```

- **Domain**：纯数据 + 命令 + `step(inputs, dt)` + 事件。禁止读 Node、Input、系统时钟和 UI 控件。维持现有每步最大 0.05 秒、同时采样双方输入与固定裁决顺序。切换日结/营业只由规则决定。
- **InputRouter**：每个物理 tick 先得到两个独立 InputFrame，含 movement/interact/pass/pickup/choice/recipe 与选择的 revision/orderId；再同时提交给 Domain。每位玩家独立持键/边沿锁，界面与世界输入互斥。
- **Presentation**：从状态和事件绘图；不得通过移动精灵、隐藏按钮或提前播放动效改写业务状态。Godot 物理与移植规则不得各自再移动一次玩家；先沿用原始圆形碰撞与共享路径算法确保等价。
- **Agent policy**：保留四种 Human/Agent 组合，Agent 使用同一移动、碰撞、拾取、准备与付款命令。Observation 是公开信息快照；禁止向策略暴露可变权威对象或未来日程。
- **Customer provider**：Scripted 完全离线；原生 HTTPRequest 适配器保留限制、验证、deadline、fallback 和陈旧回复丢弃。密钥只由操作者环境提供；不写进 Godot 项目、PCK 或 session。真实付费调用未验收，详见原生运行说明。
- **Export**：为 Godot 设独立 build 与 evidenceKind；保留 sessionId、种子、控制器、配置、tick、activeMs、订单/杯子/支付/日结和事件。schema 若变更须显式加版本，不把 Godot 导出标记成 browser-session。设备名/连接事件也要记录。

## 5. 规则保留与测试映射

当前源码和测试优先于历史文档中已被后续版本取代的数值。下表每行都要有对应 Godot 自动化结果；当前自动化结果见原生证据；自动化通过不代替真人/真实手柄验收。

| ID | 必须保持的行为 | Web 参照 | Godot 验收 |
| --- | --- | --- | --- |
| G01 | 双人同帧移动/交互；对角线归一化；双方边沿锁独立；按住不重复 | `src/core.js`, `test/input.test.js`, `test/proactive.test.js` | 两套输入同 tick；分别长按/释放；同时成功事件 frame 相同 |
| G02 | 七日状态链；1–7 日测试；每天三客，0/18/36 秒到达；规划无计时 | `src/economy.js`, `test/economy.test.js`, `test/dining.test.js` | 固定种子七日重放，21 订单、7 日结，正常完成样本无流失 |
| G03 | 同一 revision 的双确认；修改清票；不超预算；不重复采购 | `test/planning.test.js` | 两游标交叉编辑，陈旧确认拒绝，开门只扣一次 |
| G04 | 杯子唯一 holder；绑定 orderId/customerId/itemId/seatId；接力保持进度 | `test/service.test.js`, `test/preparation.test.js`, `test/dining.test.js` | 同帧争抢/交接/送达只产生一个合法转移；不得错顾客或重复付款 |
| G05 | 八段准备；五槽；放下与处理分离；错误配方/缺料/丢弃均保持账实 | `src/preparation.js`, `test/preparation.test.js` | 摇匀/倒入/装饰必须在工作台；消耗不能负数/重复 |
| G06 | 家具实体碰撞、208px 通道；三桌/六吧台/POS；公共区路线 | `src/map.js`, `test/collision-navigation.test.js` | 所有互动点可达；人/Agent 同碰撞；显示缩放不改变 reach |
| G07 | 席位 Empty→Occupied→Eating→Dirty→Clean；每只脏杯都洗完才重开；跨日保留 | `src/dining-state.js`, `test/dining.test.js` | 双杯清理；取走但未洗不能重开；收摊后第二天仍脏 |
| G08 | 赠水不结正式订单；≤50% 耐心加20秒，每访一次；不用原料、不加熟悉度 | `test/courtesy-water.test.js` | 过早/重复/离店赠水拒绝；正式杯与水杯均需洗 |
| G09 | POS 限制实际操作员/位置；菜单仅影响新客；提前关门租金只计一次 | `src/pos.js`, `test/pos.test.js` | 队友可继续行动；既有订单不变；Next 后正常规划 |
| G10 | 时限/午夜先于同 tick 交付；120秒班次+30秒加班；无暂停时间追赶 | `src/economy.js`, `test/economy.test.js` | 阈值前/同刻/阈值后三例；双重日结拒绝 |
| G11 | Nico/Theo/Ava 性格、两选项、对话归属/版本；确认后才准备 | `src/conversation.js`, `test/conversation.test.js` | 队友不能夺话；陈旧 choice 拒绝；说服/尊重原单均可完成 |
| G12 | 顾客编号与已知姓名；限制优先；记忆只引用该顾客验证事件 | `test/relationships.test.js`, `test/customer-profiles.test.js` | 回访因果、失败/送达/喜好区别；无跨顾客或隐藏 trust 泄漏 |
| G13 | Agent/Scripted 切换；3秒超时；暂停缓冲；迟到/过期回复拒绝；预算不绕过 | `test/customer-agent.test.js`, `test/customers.test.js`, `test/serve.test.js` | mock 正常/超时/错误/断网/暂停/切换状态；检查 fallback 事件 |
| G14 | 初始100；租金每日10；唯一账本 reference；利润≥30成功周；负现金破产 | `src/economy.js`, `test/economy.test.js` | 每日对账、重复付款/租金幂等；cash=100+总利润 |
| G15 | HH/HA/AH/AA；人类编辑优先；Agent 不替人确认，不遥控角色 | `src/controllers.js`, `test/controllers.test.js` | 四组合各跑短流程；AA固定种子七日；混合保留人类计划 |

## 6. 已确认输入方案与实现映射

动作名是业务含义；具体 Godot `InputMap` 每位玩家独立命名，设备必须明确分配。下列按键尽量继承当前 Web，降低重新学习成本。

| 动作 | P1 键盘 | P2 键盘 | P2 单手柄 |
| --- | --- | --- | --- |
| 移动/规划选行 | WASD | 方向键 | 左摇杆 / D-pad |
| 互动/处理/确认 | E | Enter | South（Xbox A） |
| 拿起/放下/取空杯 | R | Right Shift | West（X） |
| 直接递给队友 | Q | Slash | East（B），POS 内为关闭 |
| 对话选项1/2 | F / G | Numpad 1 / 2 | LB / RB |
| 切换配方 | C | Numpad 0 | North（Y） |
| 规划改数量/菜单 | A / D | 左 / 右 | 左 / 右 |
| 规划确认 | Confirm 行按 E | Confirm 行按 Enter | Confirm 行按 A |
| 日记 | J（共享） | 同一共享入口 | Back/View |
| 暂停 / 恢复 | Esc（共享） | 同一共享入口 | Start/Menu |

- Esc 优先关闭当前 POS；没有 POS 时才暂停，避免一次按键同时触发两个动作。未暂停时 Diary 不阻断队友或班次。
- 对话只消费对话拥有者的选项边沿；POS 只消费操作员的导航与确认；进入/退出这些界面时清理对应边沿，避免同一按键穿透。
- 失焦自动冻结，清空移动/动作；恢复必须释放再按。掉线只中和该设备输入并提示，不自动改成键盘、不接管另一玩家；重连保持明确设备分配并等待按钮释放。
- 摇杆 deadzone 继承 0.2 并归一化；D-pad 不受摇杆漂移干扰。键盘+手柄同时连接时不允许任意设备驱动两名玩家。
- 规划保留鼠标按钮、数量编辑与可见焦点；点击 P1/P2 确认是显式对应操作。真人双确认仍不能由自动测试替代。
- 非小键盘笔记本已增加 P2 K/L 对话、O 配方替代键，原 Numpad 键仍可用；P1 T / P2 P / P2 右摇杆按下可翻阅长对话与验证记忆。主键盘1/2/3仍用于 Standard 推荐。
- 双手柄如被选为主要方案，增加两台设备的显式列表、互斥分配与断线复位测试；当前基线仅明确 P2 手柄。

## 7. 迁移顺序与退出条件

| 阶段 | 产物 | 本阶段结束条件 |
| --- | --- | --- |
| M0 规则冻结 | 当前工作区快照/版本；种子与规范化输入/事件样本；输入决策记录 | Web 基线结果与环境失败区分；记录未提交改动，保留其内容 |
| M1 Godot 壳与视觉样片 | project、像素主题、Setup/Planning/Service 布局、独立输入采样、基础地图 | 引擎能导入/运行；四种分辨率不模糊；两玩家同时移动；可在真机检查像素密度 |
| M2 规则内核移植 | week、准备、归属、碰撞/导航、座位/洗杯/POS、账本 | G01–G10/G14 的 Godot 测试通过；固定种子差分无未解释变化 |
| M3 顾客与本地 Agent | profiles、关系、对话、公开 observation、策略、provider adapter、导出 | G11–G13/G15 通过；无凭证离线可玩；线上模型仍独立验收 |
| M4 全像素资源与 UI | 位图字体及许可、图集、NinePatch、角色、设施、图标、反馈动画 | Setup→七日→Result 全流程统一；长文本分页/换行无裁切；可关闭动效 |
| M5 回归与交付 | 原生可执行包、启动说明、Godot CI、真人录像/JSON | 自动化+视觉+主要真实设备三层都通过；无需打开浏览器，纯原生路线离线包无 Node 依赖 |

每阶段把实际命令、引擎版本、构建版本、证据文件写入 tracker；不把计划写成通过。先把整个规则循环跑通再替换最终美术。界面样片本身不算完成迁移。

## 8. 重新建立测试方式

**A. 冻结与差分**：Web 的纯函数测试继续运行。记录固定种子、明确的每 tick dt、双方 InputFrame、weekAction/POS 命令与规范化状态，作为 Godot 对照；不依赖两个引擎恰好拥有相同随机算法。移植时显式复用原有 LCG 或记录随机值流。比较订单/杯子/席位绑定、库存、账本、时限和事件顺序；排除 session UUID、导出时间、设备名等平台字段。每个差异必须解释或修复。

**B. Godot headless**：使用项目内测试 runner，由 `SceneTree` 返回非零退出码表示失败；目标命令为 `godot --headless --path godot --script res://tests/run_tests.gd`。runner 已实现，并已在本机执行；Windows 推荐 `tools/test-godot.ps1`，同时检查脚本错误和进程退出码。CI 已加入固定4.5.2的独立原生作业，不安装 Node.js；远端 CI 尚未执行。Web 参照保留既有测试作业。覆盖 G01–G15，特别是同时争抢/过期交付/暂停回包/跨日脏杯；禁止以直接赋值送达/改现金作为七日通过证据。

**C. 引擎内视觉 QA**：真实渲染 Setup、Planning、满队列、两玩家各自对话、POS、Diary、日结、周结；在四种分辨率截屏，检查字体清晰度、文字溢出、焦点、区分标记、UI遮挡、暂停遮罩、动效关闭。截图要注明 Godot/renderer/窗口大小；布局板不能充当渲染证据。

**D. 真实双人设备**：记录 Windows 版本、键盘/手柄型号、输入模式、参与人数、构建和录像。至少两人同时移动2秒；双人同 tick 互动；一方长按另一方重复；同帧抢杯；递杯/错座/洗杯；各自规划与撤销确认；POS 操作时队友继续；暂停、Alt-Tab、掉线/重连、摇杆漂移。两键盘流通过不证明硬件不会 ghosting；Agent/Agent 七日通过不证明人类双人可玩。

**E. 完整周与线上模式**：短1日用于反复迭代，2日验证回访记忆，7日验证经济与持久状态。对主要真实设备完成七日，导出7张日结与配置。Agent 模式另验真实调用、实际延迟/用量/费用；无凭证和断网必须继续 Scripted fallback。此次没有发起付费模型调用。

## 9. 当前证据与完成定义

本次检查见 [迁移前基线](../../evidence/GODOT-MIGRATION-BASELINE-2026-11-28.md)。目前已实现纯 Godot 内核、像素呈现、原生输入、顾客对话/记忆、可选原生模型适配器、JSON导出与PCK打包。原生自动化与实际渲染已检查；真实双人设备、真人七日、线上模型与最终美术接受度仍待验收，详见原生证据。

完成迁移必须同时满足：Godot 原生启动和完整七日循环；本表所有保留规则在新运行端有证据；全流程像素视觉一致；主要输入设备经真人双人验收；离线无 Node 依赖（若选择纯 Godot 路线）；Agent 私有服务与打包/运行依赖清楚记录。直到这些条件满足，README 不应把迁移描述为已完成。

## 10. 引擎参考

- [Godot: Multiple resolutions](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html)：viewport 与整数缩放策略。
- [Godot: Using fonts](https://docs.godotengine.org/en/stable/tutorials/ui/gui_using_fonts.html)：像素字体与子像素设置。
- [Godot: Input](https://docs.godotengine.org/en/stable/classes/class_input.html)：按设备输入与连接状态。实际采用的小版本应核对相应稳定版文档。
