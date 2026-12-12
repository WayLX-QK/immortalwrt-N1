# ImmortalWrt for Phicomm N1 (UU 独立游戏网关 + exFAT 轻量存储)

基于 [ImmortalWrt](https://github.com/immortalwrt/immortalwrt) `openwrt-23.05` 分支编译，并通过 [unifreq/openwrt_packit](https://github.com/unifreq/openwrt_packit) 打包 **Linux 6.1.y LTS** 内核的 **斐讯 N1 (Amlogic S905D)** 专属精简固件。

本项目定位为**高稳定性的单臂旁路游戏加速网关 + 轻量级外置硬盘下载/共享节点**，剔除所有无关冗余组件，开箱即适配主路由旁挂环境。

---

## 核心特性

### 1. 单臂旁路游戏网关架构
- **网络拓扑**：`br-lan` 桥接 `eth0`，默认静态 IP `192.168.1.2/24`，网关指向主路由 `192.168.1.1`（`packet_steering` 已开启以利用四核性能）。
- **零冲突接入**：默认关闭 LAN 口 IPv4 DHCP（`ignore=1`）、DHCPv6、RA 与 NDP，接入主路由局域网不会抢占分配地址。
- **DNS 防污染隔离**：N1 本机与 `dnsmasq` 上游强制使用公共 DNS（`223.5.5.5` / `119.29.29.29`），启用 `noresolv` 与 `filter_aaaa`，避免主路由 DNS 环路或污染。
- **游戏 NAT 优化**：基于 `firewall4` (`nftables`) 启用 **FullCone NAT (`fullcone=1`)**，全通放行策略并关闭硬件/软件 Flow Offloading，保障 NAT 类型与 UDP 游戏包转发稳定。

### 2. 网易 UU 加速器环境就绪
- 预置全部运行依赖：`kmod-tun`、`/etc/modules.d/30-tun`、`kmod-nft-fullcone`、`kmod-nft-compat`、`iptables-nft`、`xtables-nft`、`arptables-nft`、`ebtables-nft`、`ip-full`、`ipset`、`curl`、`wget-ssl`、`ca-certificates` 等。
- 已在首次开机脚本中自动修复 OpenWrt 23.05+ 下 `/usr/bin/xtables-nft-multi` 软链接路径差异。
- 预置网络与内存 `sysctl` 调优（增大 socket 缓冲区及 `nf_conntrack_max=65536`）。
- 固件未捆绑第三方开源 UU 插件，刷机后直接按网易 UU 官方最新脚本安装即可。

### 3. USB exFAT 机械硬盘轻量存储
- **内核级驱动**：采用 `kmod-fs-exfat` + `exfat-fsck` + `exfat-mkfs`（已禁用低效的 `exfat-fuse`）。
- **硬盘保护**：预置 `hd-idle`（开机自动对 `sda` 开启闲置 **15 分钟**自动休眠）与 `smartmontools`。
- **Aria2 适配优化**：默认禁用自启（防止未插盘报错），预设以 `root` 权限运行、下载目录 `/mnt/sda1/Downloads`、关闭磁盘预分配（`file_allocation=none`，适配 exFAT + USB 2.0）、32MB 缓存、最大 2 并发防 I/O 卡顿。
- **轻量共享**：集成内核态 `ksmbd` 替代笨重的 `samba4`。

### 4. 极致精简
- **默认界面**：Argon 主题（英文原版，含 `luci-app-argon-config`）。
- **已完全剔除**：板载 WiFi/BT 驱动、Docker 全家桶、代理/分流插件（OpenClash/PassWall/MosDNS）、PPPoE 拨号、IPv6 冗余包、Samba4、DiskMan 等。
- **保留实用工具**：`luci-app-wireguard`、`luci-app-nlbwmon`、`htop`、`iperf3`、`vim-fuller`、`nano-plus`、`zsh`、`openssh-sftp-server`、`snmpd`。

---

## 默认系统信息

| 项目 | 默认值 |
| :--- | :--- |
| **管理地址 (Web / SSH)** | `http://192.168.1.2` |
| **子网掩码 / 默认网关** | `255.255.255.0` / `192.168.1.1` |
| **上游 DNS** | `223.5.5.5`, `119.29.29.29` |
| **SSH / 后台用户名** | `root` |
| **默认密码** | `password` |
| **Aria2 RPC 端口** | `6800`（默认关闭，挂载硬盘后开启） |
| **定时任务** | 每周一 03:00 自动重启；周一 04:00 `fstrim -a` |

---

## 固件刷入指南

### 准备工作
1. **确认 N1 已开启 USB 启动**：全新原厂系统的斐讯 N1 需先完成降级并解锁 U 盘引导（如通过 ADB 执行 `reboot update` 或已刷过 Armbian / 第三方底包）。
2. 准备一个空白 U 盘（推荐 USB 2.0 盘，兼容性最佳）。
3. 下载写盘工具：[balenaEtcher](https://etcher.balena.io/) 或 [Rufus](https://rufus.ie/)。
4. 从本仓库 **GitHub Releases** 页面下载最新编译的 `*.img.xz` 固件包。

---

### 第一步：写入 U 盘
- **使用 balenaEtcher（推荐）**：直接选择 `.img.xz` 压缩包与目标 U 盘，点击 **Flash!** 写入（无需手动解压）。
- **使用 Rufus**：先用 7-Zip / WinRAR 将 `.img.xz` 解压为 `.img` 文件，再选择该 `.img` 写入 U 盘。

---

### 第二步：从 U 盘启动系统
1. 将写好固件的 U 盘插到斐讯 N1 **靠近 HDMI 接口的 USB 口**，用网线将 N1 接入主路由（`192.168.1.1`）的 LAN 口。
2. 给 N1 通电，等待约 40~60 秒完成首次启动初始化。
3. 在同一局域网下的电脑浏览器访问 `http://192.168.1.2`（账号 `root`，密码 `password`），或使用终端 SSH 登录：
   ```bash
   ssh root@192.168.1.2
   ```

> **提示**：由于本固件关闭了 DHCP 服务，如果你**没有接主路由**而是用网线将 N1 直连电脑，请先在电脑网卡手动设置静态 IP（如 `192.168.1.10`，子网掩码 `255.255.255.0`）后再访问 `192.168.1.2`。

---

### 第三步：写入 eMMC（推荐，完成后可拔掉 U 盘独立运行）
确认从 U 盘启动后网络与后台均正常，通过 SSH 登录 N1 执行以下内置命令将系统刷入内置 eMMC：

```bash
cd /root
./install-to-emmc.sh
```

按终端提示操作（选择对应机型 `Phicomm N1` 及文件系统如 `ext4` 或 `btrfs`）。等待提示写入完成后：
1. 执行关机命令：
   ```bash
   poweroff
   ```
2. **拔掉 N1 电源线并拔出 U 盘**。
3. 重新插上电源线，N1 即可直接从 eMMC 启动运行。

---

## 首次使用配置建议

1. **修改默认密码**：登录后第一时间在 `System -> Administration` 或 SSH 中运行 `passwd` 修改默认密码 `password`。
2. **安装网易 UU 加速器**：SSH 登录后运行网易 UU 路由器插件官方安装命令，按提示完成绑定即可使用（需使用加速的主机/设备将网关与 DNS 指向 `192.168.1.2`）。
3. **挂载 exFAT 机械硬盘（如使用下载/共享功能）**：
   - 将 exFAT 硬盘接入 N1 USB 口，查看分区（通常为 `/dev/sda1`）：
     ```bash
     lsblk
     ```
   - 在后台 `System -> Mount Points` 中将 `/dev/sda1` 挂载至 `/mnt/sda1` 并启用。
   - 在 `Services -> Aria2` 中勾选启用，或在 `Services -> Network Shares (ksmbd)` 中添加 `/mnt/sda1` 共享目录。
4. **`opkg` 使用注意**：
   - 本固件使用 `unifreq/openwrt_packit` 封装的 6.1.y 内核，与源内官方 5.15 内核模块的 `vermagic` 不同。
   - 如需通过 `opkg install` 安装纯用户态小工具可以正常使用，**切勿执行全局 `opkg upgrade` 或从官方源安装 `kmod-*` 内核模块**。

---

## 致谢
- [ImmortalWrt](https://github.com/immortalwrt/immortalwrt)
- [unifreq/openwrt_packit](https://github.com/unifreq/openwrt_packit)
