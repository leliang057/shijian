# 诗间 v5.10.0 · 一日一题

## 本版更新

- 保留 v5.1 的纸感配色、卡片布局、双统计卡和原导航风格；本版保留原有纸感界面，新增会员无限连续答题、隐私政策与服务条款页面、邮件草稿反馈和欧元赞助档位；继续支持账号云端同步与后台匿名访客统计。
- Google 登录已沿用已验证成功的 Supabase OAuth 流程。标志改为 Wikimedia Commons 的 Google 2025 渐变 G SVG，图片本身为透明底，CSS 不再加白色圆形底、边框或混合模式。来源：https://commons.wikimedia.org/wiki/File:Google_Favicon_2025.svg（CC0 矢量化版本；请同时遵守 Google 商标使用规范）。
- 已删除会员中心入口；账号状态仅在登录后的账号信息中显示。
- 反馈表单标题为“提交反馈”，提交后生成工单编号并打开发往 support@shijianquizcom.com 的邮件草稿；用户需在邮件客户端确认发送。
- 每日题目先建立标签索引，再计算标签交集；缓存生成后的每日排程，避免每次进入页面都扫描全库。
- 候选池只统计 `genre="诗"` 的作品；词、曲仍保留在本地数据文件，但不参与每日题目和答案匹配。
- 已删除“诗”“词”“曲”三个体裁标签。
- 单标签与组合标签的候选数量须在 **20 至 50 首诗**之间，低于 20 或高于 50 均不会作为每日题目。
- 新增标签：乐器、节日、神话、夜晚、春节。所有文字特征标签在答题时都必须出现在用户实际输入的完整诗句/半句中。
- 「春节」与「感叹句」目前候选数不足 20 首，虽然保留定义和说明，但暂不参与每日出题；不会为了满足门槛而把普通春景/普通感叹误算进去。
- 不提供客户端完整诗库 JSON 导出；“我的诗笺”仍可导出个人收录。

## 本地诗库

`data/poems.json` 已直接包含 **1,051 首作品**，无需启动时连接 Supabase 才能答题。

| 体裁 | 数量 | 是否进入每日候选池 |
|---|---:|---|
| 诗 | 808 | 是 |
| 词 | 161 | 否 |
| 曲 | 82 | 否 |
| **合计** | **1,051** | 只按 808 首诗计算 |

本版在 v5.7.0 的 846 首作品基础上，净增 **205 首诗**。


新增作品来自 [`snowtraces/poetry-source`](https://github.com/snowtraces/poetry-source) 的唐诗、宋诗分卷。该项目 README 汇总的数据集规模很大，但不同来源的作品资料有各自版本与使用条件；项目代码的 MIT 许可不应被理解为所有原始作品都自动采用相同许可。公开商业部署前应自行核查具体数据来源及适用条件。

新增记录经过非空字段、正文完整性、标点分句后的五/七言结构、占位符、题名/作者组合重复和规范化正文重复筛查。由于无法逐首对照古籍版本完成校勘，**结构检查不等于学术校勘**。新入库作品的主题标签采取保守策略：未能确认主题时留空，不为了增加标签数量而猜测；朝代、体裁、字数和正文模式标签仍根据明确字段/文本匹配。

## 标签文件

- `data/tags.json`：71 个标签定义；每日候选池只统计诗，最低 20 首、最高 50 首。
- `data/tag-counts.json`：按当前 `poems.json` 和客户端文字规则重新计算的候选数量；目前 **21 个标签**达到 20–50 首范围。
- `data/tag-audit.json`：v5.7.0 对 603 首诗进行的主题标签复核明细。
- `data/tag-audit-v5.8.json`：本版新增 205 首诗的逐首记录、来源、体裁与主题标签处理说明。新增作品的主题标签保守留空；本版新增的五个文字特征标签定义和匹配说明见 `tags.json`。
- 新增文字标签的当前候选数：乐器 31、节日 23、神话 24、夜晚 35、春节 5。春节数量未达到 20，因此暂不出题；感叹句同样暂不出题。
- 组合标签会按所有标签的交集重新计算，并且交集数量同样必须在 20–50 首之间。
- 字词/句式标签在答题时检查用户实际输入的完整诗句或半句，不会因为整首诗其他位置出现关键词就放行。例如“含「酒」字”不能用不含“酒”的“五花马，千金裘”通过。

## 账号、反馈与会员状态

- 邮箱注册、登录、密码重置与 Google OAuth 由 Supabase Auth 提供；Google Client Secret 只应保存在 Supabase Dashboard，不得放入网页代码。
- 登录后诗笺和答题状态同步到 Supabase；游客记录仍在本机，首次登录时会并入账号。
- 反馈表单会生成发往 support@shijianquizcom.com 的邮件草稿；是否发送由用户在本机邮件客户端确认。工单编号和最近反馈摘要仅在当前浏览器本地缓存，不代表邮件已成功发送。
- 会员状态保存在受 RLS 保护的 `user_profiles` 表，前端仅可读取，不可自行修改。
- 正式会员支付建议：银行卡周期订阅优先评估 Stripe；Stripe 的 WeChat Pay 目前不支持自动周期扣款，若要使用应先作为单次付款选项规划。支付完成后必须由服务器校验 Stripe Webhook 并更新受保护的会员记录，不能由浏览器前端决定会员状态。

## 启动诗间

### Windows

双击 `启动诗间.bat`。需要安装 Python 3（只用于本地静态 HTTP 服务），运行后会自动打开浏览器。请保持黑色命令窗口开启；关闭窗口会停止网站。

### macOS / Linux

在项目目录运行：

```bash
python3 run_server.py
```

然后浏览器打开脚本显示的地址。不要直接双击 `index.html`，否则浏览器可能阻止 JSON 数据加载。

## 正式上线前的待办

1. 购买并绑定正式域名，部署 HTTPS；将正式域名加入 Supabase Auth 的 Site URL / Redirect URLs，并将生产域名加入 Google OAuth 的 Authorized JavaScript origins。
2. 为 Supabase Auth 配置自定义 SMTP（建议独立发件子域名，例如 auth.shijianquizcom.com），设置 SPF、DKIM、DMARC，并测试注册验证、重发验证和密码重置邮件。
3. 上线前核实并补齐 privacy.html、terms.html 中运营者法定名称/联系地址/适用法律等信息；如以后销售会员，另行发布会员价格、期限、续费、取消与退款规则。
4. 统一每日共同首题的日期边界。现在本地版本按浏览器本地日期切题；要保证全球用户同日第一题一致，正式版应由服务端返回统一 daily challenge ID/date，再让客户端按本地时区显示日期。
5. Stripe 目前仅连接测试 Sandbox。正式上线赞助前，需要连接 Stripe Live 账户并创建 €2、€5、€10 三个一次性 Payment Link；正式付款上线后，应保留交易记录、处理退款/争议，并明确赞助不自动授予会员权益。
6. 发布前在手机、桌面、深色模式、慢网速和无网络环境分别测试；重点回归登录、答题、参考答案、诗笺、工单、邮件和支付状态。

## v5.10.0 更新：会员连续答题、条款页面与上线准备

- 页脚顺序调整为“联系作者 / 意见反馈”在前、“♡ 赞助诗间”在后；赞助按钮使用白色文字。
- 会员完成每日共同首题后，可点“再来一题”开始随机额外挑战；额外题目进度、答题结果及诗笺记录一并进入现有账号云端 payload。会员也可在查看参考答案后继续下一题。
- 每日第一题的生成排程保持不变，所有用户仍使用相同的每日首题；只有 profile 中 `membership_status = member` 的账号显示继续挑战入口。
- 新增 `privacy.html` 和 `terms.html`。页面覆盖账号资料、云端答题数据、访客统计、本机存储、Google/Supabase/未来 Stripe 服务、会员权益和赞助说明。运营者法定名称、联系地址和适用法律尚未确认，页面已标出上线前待补齐事项。
- 反馈表单会准备一封发送至 `support@shijianquizcom.com` 的邮件草稿。邮件是否真正发送取决于用户在设备邮件应用中点击发送；网站不能从 `mailto:` 得知邮件是否送达。
- 赞助金额暂定为一次性 €2、€5、€10 三档。Stripe 连接当前只有测试 Sandbox，没有 Live 收款账户，因此赞助按钮暂不可支付。
- 当前 Supabase 项目已连接，未新增数据库表或修改会员权限结构；会员额外题状态保存在原有 `user_poem_data.payload` JSONB 中。

## 域名、托管与部署准备

- 已知域名：`shijianquizcom.com`，注册商：Porkbun。
- 这份项目源码本身并不等于已发布网站；本地运行脚本只在当前电脑提供 HTTP 服务。
- 推荐：GitHub 私有仓库保存代码，Cloudflare Pages 连接 GitHub 自动部署静态网站。Cloudflare Pages 支持连接 GitHub 私有仓库并在 push 后自动部署；GitHub Pages 在 GitHub Free 下对私有仓库的支持有限。
- 具体步骤见 `DEPLOY-CLOUDFLARE.md`。切换 Porkbun nameserver 前，请先把现有邮件转发所需的 MX、TXT、SPF/DKIM 等 DNS 记录完整复制到 Cloudflare，以免 `support@shijianquizcom.com` 收件转发中断。
- `CNAME` 文件保留域名记录，`.nojekyll` 用于兼容 GitHub Pages；Cloudflare Pages 部署时无需构建命令，网站根目录直接作为静态输出目录。

## Supabase 项目

- 项目：`shi-jian-auth`
- 区域：`eu-west-1`
- Project Ref：`ccrddvrcjzmkhjbcgttn`
- URL：`https://ccrddvrcjzmkhjbcgttn.supabase.co`

网页只使用公开 publishable key；没有在前端放 service-role 密钥或数据库密码。


## v5.9.0 更新：账号云端同步、会员状态与访问统计

- 登录后，答题进度、每日状态与“我的诗笺”会同步到 Supabase `public.user_poem_data`；每个账号只能读写自己的数据（RLS）。访客数据仍保存在本机；首次登录时会将本机记录并入账号。
- 账号状态读取 `public.user_profiles.membership_status`。普通用户为 `regular`，会员为 `member`。客户端只有读取权限，不能自行升级会员。
- 新注册用户由数据库触发器自动建立普通用户档案。
- 游客统计写入 `public.site_analytics`，记录匿名 visitor UUID、页面路径、事件类型和时间；不采集邮箱、姓名或 IP 字段。客户端只有 INSERT 权限，不能读取统计记录。
- 反馈窗口标题改为“提交反馈”，去掉说明副标题。
- 删除会员中心入口；登录后导航显示“已登录”，会员账号显示金色文字，账号信息中显示会员/普通用户状态。
- 页脚增加“赞助诗间”入口，金额暂定一次性 €2、€5、€10；由于 Stripe 当前仅连接测试 Sandbox，正式付款入口暂未开放。

### Supabase 后台统计

在 Supabase Dashboard → SQL Editor 中运行以下查询，可查看每日访问量、独立访客、游客访客和登录用户：

```sql
select date_trunc('day', created_at)::date as day,
  count(*) filter (where event_name='page_view') as page_views,
  count(distinct visitor_id) filter (where event_name='page_view') as unique_visitors,
  count(distinct visitor_id) filter (where event_name='page_view' and user_id is null) as guest_visitors,
  count(distinct user_id) filter (where event_name='page_view' and user_id is not null) as signed_in_users
from public.site_analytics
group by 1 order by 1 desc;
```

数据库建表与 RLS 脚本见 `supabase-setup-v5.9.sql`。本次已在关联 Supabase 项目执行并验证表结构及匿名 INSERT 策略。账号数据首次云端写入会在用户打开 v5.10.0 页面并登录后发生。


## 邮件发送（SMTP）准备

目前的 `support@shijianquizcom.com` 是用户联系作者的收件地址；邮箱转发本身不一定提供 SMTP 发信功能。Supabase Auth 的注册确认、密码重置和验证邮件需要独立的发信服务。建议使用 Resend，并采用专门发件地址，例如 `no-reply@auth.shijianquizcom.com`，与 `support@` 收件地址分开。

基本流程：
1. 在 Resend 添加发件域名 `auth.shijianquizcom.com` 并完成验证。
2. 按 Resend 控制台给出的实际值，在 Porkbun DNS 添加 SPF、DKIM（以及 DMARC 建议记录）。不要自行猜测记录值。
3. 验证域名通过后，复制 SMTP Host、Port、Username 和 SMTP Password。
4. 在 Supabase Dashboard → Authentication → SMTP Settings 启用 Custom SMTP，填写服务商给出的 SMTP 信息、发件地址和发件人名称“诗间”。
5. 在 Auth URL Configuration 设置正式站点 URL 和允许的回调 URL，再实际测试邮箱注册确认、密码重置、Google 登录回调等流程。
6. SMTP 密码只保存在 Supabase Dashboard，不得写入 `index.html`、GitHub 仓库或公开配置文件。

如果把域名 nameserver 改为 Cloudflare，必须事先迁移 Porkbun 当前所有邮件转发 DNS 记录；只复制网站记录会有邮件收不到的风险。
