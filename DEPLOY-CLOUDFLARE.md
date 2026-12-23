# 诗间 v5.10.0：Cloudflare Pages 部署说明

## 推荐架构

- GitHub：保存项目代码，建议创建 **Private** 仓库。
- Cloudflare Pages：连接 GitHub 仓库并托管静态网页。
- Supabase：继续负责 Auth、账号诗笺、会员状态和访客统计。
- Porkbun：继续作为域名注册商。建议将 DNS 委托给 Cloudflare，但切换前必须迁移全部邮件 DNS 记录。

Cloudflare Pages 可连接 GitHub 私有仓库，并在推送提交后自动部署。项目不需要 Node 构建步骤；官方静态部署说明允许不设置构建命令。

## 1. 准备 GitHub 仓库

1. 登录你的 GitHub 账号。
2. 新建一个 Private repository，例如 `shi-jian-quiz`。
3. 将本目录 `shi-jian-quiz/` 下的**全部内容**上传到仓库根目录，不要把外层压缩包目录再嵌套一层。
4. 确认仓库根目录直接包含 `index.html`、`data/`、`privacy.html`、`terms.html` 和 `run_server.py`。

## 2. 创建 Cloudflare Pages 项目

1. 登录 Cloudflare Dashboard，打开 Workers & Pages。
2. 选择创建应用，再选择 Pages → Connect to Git。
3. 授权 GitHub 并选择 `shi-jian-quiz` 仓库。
4. 设置：
   - Production branch：`main`（或你实际使用的主分支）
   - Framework preset：`None`
   - Build command：留空（纯静态 HTML 不需要构建）
   - Build output directory：`.`（仓库根目录）
5. 保存并部署。部署完成后，Cloudflare 会分配一个 `*.pages.dev` 地址。
6. 先用 `pages.dev` 地址测试网页、登录跳转、Supabase 同步、诗笺和反馈邮件草稿，再配置自定义域名。

## 3. 在 Cloudflare 添加自定义域名

建议主域名使用 `shijianquizcom.com`，并可另外添加 `www.shijianquizcom.com`。在 Pages 项目的 Custom domains 中添加域名，按 Cloudflare 指示完成验证。

若需要让根域名（apex）直接指向 Cloudflare Pages，通常应把域名 DNS 托管委托给 Cloudflare。Cloudflare 会给出两条专属 nameserver 地址。

## 4. 在 Porkbun 切换 DNS 前保护邮件转发

**不要先改 nameserver 再研究邮件记录。** 当前 `support@shijianquizcom.com` 会自动转发到个人邮箱；它可能依赖 Porkbun 现有 MX / TXT 记录。

1. 先在 Porkbun → Domain Management → `shijianquizcom.com` → DNS Records 中截图或导出所有现有记录。
2. 在 Cloudflare 添加该域名时，Cloudflare 会扫描常见 DNS 记录；逐条核对是否完整导入。
3. 特别检查并保留 Porkbun 邮件转发需要的 MX、TXT、SPF、DKIM 等记录。**以 Porkbun 邮箱转发配置页面实际给出的记录为准，不要照抄示例记录。**
4. 确认邮件所需记录已在 Cloudflare DNS 中存在后，才回到 Porkbun 的 Nameservers，将其改成 Cloudflare 提供的两条 nameserver。
5. 等待 DNS 生效后，从外部邮箱向 `support@shijianquizcom.com` 发送测试邮件，确认自动转发仍正常。

如果不想切换 nameserver，也可考虑使用 `www` 子域名和 CNAME 指向 Pages 项目，但根域名重定向/解析方式需根据 DNS 服务商支持单独配置。

## 5. Supabase Auth 正式域名设置

正式部署前，在 Supabase Dashboard → Authentication → URL Configuration：

- Site URL：`https://shijianquizcom.com`
- Redirect URLs：至少加入 `https://shijianquizcom.com/**`；如果使用 www，也加入 `https://www.shijianquizcom.com/**`。

Google OAuth 控制台中的 Authorized JavaScript origins 和 redirect URI 也要按 Supabase 当前 OAuth 配置页显示的地址更新。先在 `pages.dev` 做完整登录测试，再切生产域名。

## 6. 重要上线检查

- HTTPS 生效，根域名和 www 是否按预期跳转。
- 登录、注册验证、密码重置、Google OAuth 回调正常。
- 刷新后会员额外答题轮次保留；不同设备登录同一账号后诗笺和答题记录同步。
- 手机和桌面布局、浅色和深色模式正常。
- `privacy.html` / `terms.html` 中的运营者法定信息和适用法律已补齐。
- Stripe Live 账户连接并确认 €2、€5、€10 三个赞助金额后，才启用真实支付入口。

## 官方文档

- Cloudflare Pages Git integration: https://developers.cloudflare.com/pages/get-started/git-integration/
- Cloudflare Pages custom domains: https://developers.cloudflare.com/pages/configuration/custom-domains/
- GitHub Pages custom domains: https://docs.github.com/en/pages/configuring-a-custom-domain-for-your-github-pages-site/about-custom-domains-and-github-pages
- Supabase custom SMTP: https://supabase.com/docs/guides/auth/auth-smtp
