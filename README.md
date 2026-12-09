# my-server

自用的服务器初始化和维护脚本

## Usage

```shell

# Optional: create .env file
curl https://raw.fastgit.org/takashiki/my-server/master/.env.example -o .env

# Run with root privileges
curl https://raw.fastgit.org/takashiki/my-server/master/init.sh | bash

# OR
# wget -O - https://raw.fastgit.org/takashiki/my-server/master/init.sh | bash
```

## 共享 Caddy

在管理端运行 `./deploy.sh cvm-lh` 安装 /usr/local/sbin/caddy-apply 并发布 caddy/Caddyfile。目标为通过 SSH 使用 root 管理的 Debian 服务器，需已安装 Caddy、curl、flock 和 systemd。公共配置保留 80 给原应用，443 上按域名分流。服务器已有其他站点时，先把各站点块放进 /etc/caddy/sites，再切换主配置。

| 仓库 | 仓库文件 | 生效路径 |
| --- | --- | --- |
| my-server | caddy/Caddyfile | /etc/caddy/Caddyfile |
| cb-gateway | caddy/codebuddy.caddy | /etc/caddy/sites/codebuddy.caddy |
| dowding-box | caddy/dowding-box.caddy | /etc/caddy/sites/dowding-box.caddy |
| dowding-network | caddy/network.caddy | /etc/caddy/sites/network.caddy |

各项目执行自己的 `./deploy.sh cvm-lh`。发布时串行加锁、备份目标、校验全局配置、平滑重载并检查服务。CodeBuddy 校验未认证响应及本地后端。Network 检查本地 readyz，同时使用 Caddy 内部 CA 校验 HTTPS 回源。首次签证需另行核验公共 DNS 和 HTTPS。凭据保存在服务器的 caddy.env 和 codebuddy.users。

每次发布打印 /var/backups/caddy-sites 下的备份目录。要回退已有站点，在服务器运行 `/usr/local/sbin/caddy-apply codebuddy < 备份目录/previous`，其他目标使用 network 或 global。首次迁移之前的整份旧配置可由管理员从备份恢复，旧入口还依赖 /etc/caddy/network.caddy。新站点首次发布失败时，工具会移除失败的候选文件。

Box 由 EdgeOne 通过 HTTPS 443 回源，公共工具使用源站 CA 校验本机 /healthz 及 X-Dowding-Origin 标记。应用继续校验 EdgeOne 回源密钥。切换步骤见 dowding-box 的 docs/go-backend.md。
