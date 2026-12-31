# Figma 全量走查与开发交接

范围为只读 Figma「第二版」节点 `4312:14847`。官方 MCP 的最新目录列出 43 个直接画板，其中 41 个为页面或交互状态，另有 375 宽背景板与 552 宽资源板。以下区分**对应入口**、**视觉差异**和**设计缺口**。Widget 入口通过只证明路径可达，视觉须与原稿独立验收。

## 优先缺陷

| ID | 级别 | 复现与差异 | 开发验收 |
| --- | --- | --- | --- |
| FIG-01 | P2 | 首页 → 附近搭子 → 晚风寄信。Figma `4359:17755` 顶部为高 330 的全幅照片，返回和更多压在图片上，底部有四张照片缩略图。当前是普通标题栏和 72 的圆形头像卡，没有图库。原稿还有资料状态徽章、信息组标签、近期动态带缩略图及深绿/粉/亮绿三操作。当前多为白色 ListTile，且仅对 `breeze` 硬编码部分字段。 | 用原图资源与可切换图库还原原稿；资料及活动、动态来自对应用户的数据。保留邀请、喜欢、发消息、举报与拉黑。验证不同用户不串数据。 |
| FIG-02 | P2 | 我的 → 编辑资料 → 性别和生日，或首次登录 → 完善资料 → 性别和出生日期。四个不同 Figma 状态复用通用底部选择。活动类型、活动时间、截止时间、可见范围和反馈类型也用了通用 Sheet。 | 落实各节点的标题、控件样式、分区、当前值及确认与取消语义。组件可复用，样式和业务参数按节点区分。 |
| FIG-03 | P2 | 首页附近、发现推荐/广场、消息页都存在对应路由，现有组件与原稿布局、图片及图标有差异。「谁看过我」当前禁用。 | 原稿页面用原稿组件、尺寸和图片；访客列表在确认范围内没有专稿时补一张同风格 Flutter 页面并接真实访客记录。 |
| FIG-04 | P2 | 活动详情、动态详情、聊天和邀请复用统一容器。原稿中详情的顶部操作、内容卡、图片组及底部操作和当前实现不一致。 | 原稿状态逐项对齐；报名/取消和邀请响应跨页面同步；详情→发消息/邀请→返回保留目标。 |
| FIG-05 | P2 | 黑名单和举报已有磁盘能力。举报原因表单无独立画板，当前只确认并保存固定原因。活动提醒当前仅应用内通知；演示认证、客服和反馈本地落盘。 | 给无专稿但业务必要的举报补原因、输入校验与本地提交反馈。保持本地 Mock 边界，真实平台服务仍为上线依赖。 |

## 画板与入口台账

游客进入首页和发现的推荐、广场，可查看公开活动、动态和资料。消息、我的、关注及详情中的账号操作共用登录路由。登录页复用 `AppNavigator` 转场和系统返回，取消后保留列表与筛选。游客评论输入入口直接打开登录页。Widget 回归覆盖游客首页、发现、详情和账号操作、登录后进入目标 Tab，以及新账号从活动详情进入资料完善。

| Figma 节点 | 画板含义 | 当前 Flutter 入口与核对 |
| --- | --- | --- |
| [4252:15754](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4252-15754) | 此刻有局 | 首页活动网格；核对分类、搜索、发布和报名 |
| [4285:20526](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4285-20526) | 附近搭子 | 首页第二标签；核对图片网格、在线筛选与邀请 |
| [4318:15081](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4318-15081) | 发现广场 | 发现 → 广场；核对卡片和关注切换 |
| [4315:14848](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4315-14848) | 发现推荐 | 发现 → 推荐；核对人物图片、喜欢和查看主页 |
| [4324:15338](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4324-15338) | 消息 | 消息 Tab；访客入口待闭环 |
| [4359:17755](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-17755) | 搭子资料 | 附近卡片、推荐卡片、关系和详情作者；FIG-01 |
| [4359:15706](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-15706) | 晚风寄信会话 | 搭子资料 → 发消息、消息列表、活动咨询 |
| [4359:16049](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-16049) | 我的 | 我的 Tab；核对个人功能矩阵与图标 |
| [4359:16155](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-16155) | 编辑资料 | 我的 → 编辑资料 |
| [4359:16643](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-16643) | 手机号登录 | 游客从消息、我的或需要账号的操作进入；返回时保留浏览位置 |
| [4359:16689](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-16689) | 完善资料 | 新账号登录；核对进入与返回登录 |
| [4359:16938](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-16938) | 修改昵称 | 编辑资料 → 昵称 |
| [4359:16964](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-16964) | 修改简介 | 编辑资料 → 简介 |
| [4359:16989](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-16989) | 编辑性别 | 编辑资料 → 性别；FIG-02 |
| [4359:17033](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-17033) | 编辑生日 | 编辑资料 → 生日；核对已有生日回显与选择状态 |
| [4359:17402](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-17402) | 个人标签 | 编辑资料 → 个人标签 |
| [4359:18113](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-18113) | 新用户出生日期 | 完善资料 → 出生日期；FIG-02 |
| [4359:18481](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-18481) | 新用户性别 | 完善资料 → 性别；FIG-02 |
| [4359:18523](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-18523) | 活动时间 | 发布活动 → 活动时间；FIG-02 |
| [4359:18825](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-18825) | 活动类型 | 发布活动 → 活动类型；FIG-02 |
| [4359:18875](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-18875) | 报名截止 | 发布活动 → 报名截止；FIG-02 |
| [4359:19177](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-19177) | 可见范围 | 发布动态 → 可见范围；FIG-02 |
| [4359:19217](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-19217) | 反馈类型 | 意见反馈 → 反馈类型；FIG-02 |
| [4359:17600](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-17600) | 活动详情 | 首页网格、我的活动、收藏、邀请卡；FIG-04 |
| [4359:15781](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-15781) | 活动邀请 | 消息 → 活动邀请；收到/发出及状态 |
| [4359:15895](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-15895) | 发起邀请 | 附近、资料、会话 → 发起邀请 |
| [4359:15949](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-15949) | 互动通知 | 消息 → 互动消息 |
| [4359:15992](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-15992) | 系统通知 | 消息 → 通知、我的 → 通知中心 |
| [4359:16211](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-16211) | 我的活动 | 我的 → 我的活动；参与、发起、状态 |
| [4359:16343](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-16343) | 我的关系 | 我的 → 关注、粉丝、搭子 |
| [4359:16382](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-16382) | 我的动态 | 我的 → 我的动态 |
| [4359:16413](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-16413) | 设置与隐私 | 我的 → 设置 |
| [4359:16473](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-16473) | 联系客服 | 我的、设置、系统通知 → 联系客服 |
| [4359:16529](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-16529) | 意见反馈 | 我的、系统通知 → 意见反馈 |
| [4359:16567](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-16567) | 黑名单 | 我的、设置 → 黑名单 |
| [4359:16740](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-16740) | 我的收藏 | 我的 → 我的收藏 |
| [4359:16796](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-16796) | 发布活动 | 首页悬浮发布或我的活动 → 发布 |
| [4359:16896](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-16896) | 发布动态 | 发现或我的动态 → 发布 |
| [4359:17892](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-17892) | 动态详情 | 广场、资料、我的动态、收藏 → 动态 |
| [4365:19813](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4365-19813) | 更多 | 搭子资料及详情 → 更多 |
| [4359:17989](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4359-17989) | 真人认证 | 我的 → 查看认证 |
| [4365:19697](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4365-19697) | 背景资源 | UI 资源，非路由 |
| [4360:19563](https://www.figma.com/design/sZdTOBC0a94JYUYKgAJr8e?node-id=4360-19563) | 资源板 | UI 资源，非路由 |

## 交付标准

- 每个节点要有对应可达状态并对照原稿截图。设计存在时直接使用原稿，设计缺失的业务页面才按现有设计语言补齐。
- 页面测试覆盖本人和他人、切换状态、返回、取消、空态和失败。涉及写入的链路检查重开 Repository 后的真实记录。
- 实机截图、像素对照、相册权限、系统推送及发行服务单独标记。避免把通用页面可达当作视觉通过。

## 整改前自动走查结果

`test/figma_route_walkthrough_test.dart` 以 375 × 812 的 Widget 界面通过 5 组。四组分别点开登录与完善资料、首页与消息、发现与发布、我的与设置。第五组从「活动邀请」接受邀请，进入会话发送消息，再从「我的活动」取消报名，并以新 Repository 读取确认报名已撤销、邀请已更新、最新消息已落盘。相册权限、设备级截图与完整进程重启未在这组 Widget 用例中执行。

官方原型上下文返回 0 条交互连线，路由对应以画板文字与现有页面操作为依据。新增 FIG-01 视觉回归在旧实现上已复现失败：顶部未找到接近原稿尺寸的用户照片。此测试是整改验收条件，验证缩略图切换时主图也实际切换。

已下载并核对 41 个页面或交互状态的 Figma 原稿，资源板单列。开发接单后，FIG-01 的资料页全幅主图、四张缩略图及实际切换回归通过。重跑 6 组 Figma 定向 Widget 测试全部通过。其余画板仍逐项验收，不能据此标为像素级通过。

## 本轮开发与回归

- 已按原稿重做搭子资料图库、编辑与完善资料、修改昵称与简介、个人标签、附近搭子、发现推荐和广场、消息入口与会话、个人中心、活动及动态详情、发布活动和动态。
- 原稿中的性别、生日、活动时间、活动类型、报名截止、可见范围和反馈类型共九个选择画板已改为全屏，复用原稿图标与渐变确认。
- 无独立原稿的访客列表和举报原因页采用同风格 Flutter 组件。自动化覆盖另一演示账号真的访问资料，访客能够反向打开资料，以及举报包含原因、说明和正确目标并写入磁盘。
- 走查还验证新账号资料填写、活动邀请接受、发消息、取消报名、重新读取与个人资料主图切换。逐屏设备截图、系统权限和无网络设备状态仍待验收。

交回 QA 后又按原稿调整互动/系统通知空态及底部帮助入口、个人关系透明页头、我的动态两列网格、我的活动状态卡、混合收藏列表与真人认证横幅。样例计数与内容由实际 Mock 记录驱动。

现阶段可确认：41 个页面/状态均有代码映射，8 组定向 Widget 走查覆盖入口和主要本地闭环。设备逐屏截图尚未比对，个别细节及原稿互相不一致的底栏仍待视觉确认。真实短信、身份认证、线上审核流转、客服响应及正式账号删除依赖正式产品与服务。
