[README.md](https://github.com/user-attachments/files/35972626/README.md)
# Star Ledger 小算盘记账

一个两个人共用的记账 App（PWA 网页应用）。界面为英文，金额单位为澳元（AUD）。
装到 iPhone 主屏幕后，像普通 App 一样使用，不需要上架 App Store，没有年费。

---

## 功能

**记账**
- 手动记账：金额、分类、子分类、日期、备注
- 中文语音记账：用 iPhone 键盘听写说"超市40元"，自动识别并保存
- 点 History 里任意一笔可修改金额、分类、日期和备注
- 固定支出：选 Repeat（每周 / 每两周 / 每月 / 每年），到期自动入账

**分类**
- 内置 12 个分类：Supermarket、Dining、Shopping、Transport、House、Entertainment、Insurance、Energy、Fit、Medical、Utility、Car
- 每个分类下可以自己添加、删除子分类
- 分类可自己新建、改名、换图标、调整顺序、删除
- Add 页默认只显示前 7 个分类，其余折叠在 More 里

**统计（Stats）**
- Monthly / Yearly 切换，可翻到上一个月、上一年
- 堆叠柱状图，颜色和饼图一一对应；年度视图每根柱子上方显示该月总额
- 饼图显示占比，点某个分类可查看它的子分类明细

**两人共用**
- 每人一个登录账号，每笔账显示是谁记的
- 记录实时存在云端，两部手机看到同一份账
- 可在 History 页修改自己的显示名字

**其他**
- 没网络也能记账，联网后自动同步
- 背景三选一：Light pink / Light grey / Auto（Auto 跟随手机系统）
- History 支持导出 CSV，也可以导入 CSV（会自动跳过重复记录）

---

## 仓库文件

| 文件 | 作用 |
|---|---|
| `index.html` | App 本体（页面、样式、全部功能） |
| `config.js` | 云端设置（Supabase 地址和公开密钥）。设置好后不要再覆盖它 |
| `manifest.json` | 让网页能被添加到主屏幕 |
| `sw.js` | 离线缓存 |
| `icon-180.png` `icon-192.png` `icon-512.png` | 小算盘图标 |
| `setup.sql` `update.sql` | 数据库建表脚本，仅用于初次设置，可不上传 |

---

## 第一次搭建

### 1. 发布网站（GitHub Pages）
1. 新建 GitHub 仓库（Public），把上面的文件**直接放在仓库根目录**，不要放进子文件夹
2. **Settings** → **Pages** → Source 选 **Deploy from a branch**，Branch 选 `main` 和 `/ (root)`，点 **Save**
3. 等一两分钟，网址是 `https://你的用户名.github.io/仓库名/`

### 2. 建云端数据库（Supabase）
1. 在 supabase.com 新建项目
2. 打开 **SQL Editor**，粘贴并运行下面整段：

```sql
create table expenses(
  id uuid primary key default gen_random_uuid(),
  d date not null, c text not null, s text default '',
  a numeric(12,2) not null, n text default '',
  by_name text not null, by_id uuid default auth.uid(),
  rec_key text,
  created_at timestamptz default now());
create unique index expenses_rec_key on expenses(rec_key);
create table ledger_config(id int primary key, data jsonb not null default '{}');

alter table expenses enable row level security;
alter table ledger_config enable row level security;
create policy "team access" on expenses for all to authenticated using (true) with check (true);
create policy "team access" on ledger_config for all to authenticated using (true) with check (true);

grant usage on schema public to authenticated;
grant select, insert, update, delete on public.expenses to authenticated;
grant select, insert, update, delete on public.ledger_config to authenticated;
```

3. 在 **Authentication** → **Users** 里点 **Add user** → **Create new user**，给自己和对方各建一个账号，**勾选 Auto Confirm User**
4. 两个账号都建好后，在 Authentication 设置里关掉允许新用户注册（Allow new users to sign up），别人就进不来了
5. 在项目的 **Connect** 或 **Project Settings → API Keys** 里找到 Project URL 和 **Publishable key**，填进 `config.js`

> 注意：只能用 **Publishable key**（`sb_publishable_` 开头）。**Secret key / service_role 密钥绝对不能**放进代码或 GitHub，也不要发给别人。

### 3. 装到 iPhone
1. 用 **Safari** 打开网站
2. 点分享按钮 → **Add to Home Screen** → **Add**
3. 用 Supabase 里建的邮箱和密码登录

---

## 日常使用

**语音记账**
1. 在 Add 页顶部输入框，用键盘右下角的 🎤 听写，说中文，比如"超市四十块"
2. 输入框下方会实时显示将保存的内容，✓ 表示可以保存
3. 点 **Add**（或键盘上的 Go）直接保存

iPhone 需要先添加中文键盘：Settings → General → Keyboard → Keyboards → Add New Keyboard → Simplified Chinese，并开启 Enable Dictation。

能识别的说法示例：

| 你说 | 记成 |
|---|---|
| 超市40元 | Supermarket 40 |
| 昨天打车三十五块五 | Transport / Rideshare 35.5，日期为昨天 |
| 麦当劳32 | Dining / Restaurant 32 |
| woolworths 85块 | Supermarket 85 |
| 淘宝买衣服一百五 | Shopping / Clothes 150 |

认不出分类或没听到金额时不会保存，只会把听到的部分填进表单，等你补全。

**固定支出**：Add 页往下选 Repeat，保存后到底部的 Repeat 标签页查看和删除。App 在你打开时才会检查并生成到期的账。

**备份**：History 里的 Export CSV 可以随时导出，建议定期备份。

---

## 更新 App

在 GitHub 点 **Add file** → **Upload files**，**只拖入新的 `index.html`**（需要时再加 `sw.js`），覆盖旧文件后点 **Commit changes**。
**不要覆盖 `config.js`**，否则云端设置会丢失，App 会退回单机模式。更新后在手机上刷新一两次。

---

## 常见问题

| 现象 | 原因和办法 |
|---|---|
| 打开没有登录页，也看不到对方的记录 | 云端设置丢失。检查 `config.js` 是否还在，内容是否完整，然后删除主屏幕图标重新添加 |
| 记账提示 permission denied | 数据库权限没开，运行上面 SQL 里最后三行 `grant` |
| 提示 email rate limit exceeded | 注册邮件被限流。改在 Supabase 后台直接创建账号（勾选 Auto Confirm User） |
| 图标没有更新 | iPhone 添加时会存下图标，删掉主屏幕图标后重新添加 |
| 更新后界面还是旧的 | 关掉 App 重新打开一两次 |
| 固定支出没有生成 | 确认数据库里有 `rec_key` 字段（运行上面建表 SQL 里的相关两行） |

---

## 数据与隐私

- 账目存在你自己的 Supabase 项目里，只有登录用户能读写
- 两个人都能修改和删除对方记的账
- Supabase 免费项目长期不使用可能会被暂停，具体规则以官网为准；请定期导出 CSV 备份
- 语音听写由 iPhone 系统完成，识别分类是在 App 内用规则判断，不调用任何 AI 服务，不产生费用

---

## 已知限制

- 固定支出需要打开 App 时才会生成，不是后台定时运行
- 两人同时离线修改同一笔账，以后同步的为准
- 语音识别靠关键词表，没收录的说法会认不出分类
- 离线时看到的是上次同步的数据
