---
name: rd-report-sync
description: "读取飞书研发部工作任务管理表格 → 生成汇总HTML报告 → 按日期归档推送到GitHub Pages"
---

# 研发部工作任务报告同步 (rd-report-sync)

## 概述

每天定时读取飞书多维表格「研发部工作任务管理」，分析数据并生成可视化的 HTML 报告，
按日期归档（如 `2026-07-10.html`），并更新首页索引推送到 GitHub Pages。

## 前置条件

1. 飞书 Lark CLI 已配置好 `--as user` 身份认证（有 wiki:bitable:read 等必要 scope）
2. GitHub PAT（Personal Access Token）已配置在环境变量 `GITHUB_TOKEN` 中，或已通过 `git credential` 缓存
3. 仓库 `ana52070/dashbord_test` 存在且 main 分支可写

## 数据源

| 项目 | 值 |
|------|-----|
| 飞书 Base Token | `WkGCbUDJuacfinsFnPHcN3hQnIg` |
| 飞书 Base URL | `https://xcnvxejiaivc.feishu.cn/wiki/UgHwwbcvuid8wRkMAMJcNEQrnrh` |
| GitHub 仓库 | `ana52070/dashbord_test` |
| GitHub Pages | `https://ana52070.github.io/dashbord_test/` |
| 工作目录 | `D:\claude_workspace` |

## 表结构

### 1. 部门工作进度一览表 (`tbl74bL2GA6tzfI1`)
- 关键字段：序号(fld4VqPhW5)、任务名称(fld2yv0tPr)、方向(fldMZPZ9i9)、发起部门(fld31UwyOT)
- 时间状态(fld5UyuoYV)：进行中、已超期
- 工作量状态(fld4qKybkk)：提前完成、进行中
- 进度指标：时间进度(fld5xM2tZL)、工作量进度(fldaihgp1O)
- 预计\总工作量(fld17IJw3N)、实际\总工作量(fld2bP0RjD)
- 启动时间(fld65WUQn8)、实际完成时间(fld7l7S77b)、最后预计完成时间(fld4N976Up)
- 预计完成时间变更记录(fld3F7lWMt)、变更说明(fld6xw75qL)
- 当前工作进度(fld1Xk5k71)、交付成果数(fld6qhxghf)、任务进度(fldT449GXb)
- 开发功能个数(fld5n8foiI)、产品图纸张数(fld51sGxOe)、技术文件个数(fld2xYNNpS)
- 说明文件个数(fld6r7XcNm)、明细表个数(fldGek9icK)、测试报告个数(fld4JrlOeV)
- 计划成果数(fld3bTeDcx)

### 2. 任务登记表 (`tblVe4b9ncGBaWlV`)
- 任务基本信息、变更说明、交付完成情况、成果确认等

### 3. 分解任务进度一览表 (`tbl2r8iyDhIk9qh5`)
- 负责人(fld4yrf5dh)：刘新鑫、崔晨、王志伟、刘振欢、于磊、徐金芬、马利、毕戬斌、于本江、张丽壮
- 细分类型(fld1ZUd5ug)、方向(fld4vSD3jy)
- 任务内容(fld5amuP6I)、预计完成时间(fldOijFu8H)、实际完成时间(fld6EoOetQ)
- 时间状态(fld7KJ4LTm)：按期完成、提前完成、暂停、已结束、进行中

### 4. 分组表
| 组名 | table_id |
|------|----------|
| 软件组&先研组 | `tbl4DlOuwvrNyClY` |
| 结构组 | `tbl1KvFc8PvrWqCs` |
| 电气组 | `tbl7fN8QATdxt9I5` |
| 技术组 | `tbl29MFmtcBkFNT7` |
| 标注小组 | `tbl50lHp3MFUnxm0` |

## 执行流程

### Step 1: 读取飞书数据

```bash
# 读取主要进度表
lark-cli base +record-list --base-token "WkGCbUDJuacfinsFnPHcN3hQnIg" --table-id "tbl74bL2GA6tzfI1" --as user --format json

# 读取分解任务进度一览表
lark-cli base +record-list --base-token "WkGCbUDJuacfinsFnPHcN3hQnIg" --table-id "tbl2r8iyDhIk9qh5" --as user --format json

# 读取分组表
for table_id in tbl4DlOuwvrNyClY tbl1KvFc8PvrWqCs tbl7fN8QATdxt9I5 tbl29MFmtcBkFNT7 tbl50lHp3MFUnxm0; do
  lark-cli base +record-list --base-token "WkGCbUDJuacfinsFnPHcN3hQnIg" --table-id "$table_id" --as user --format json
done
```

### Step 2: 数据分析

从数据中提取：
- **在推进任务**：时间状态为"进行中"的主要任务
- **已超期任务**：时间状态为"已超期"的任务
- **进度对比**：工作量进度 vs 时间进度，找出滞后项
- **风险识别**：超期、人员变动、外部依赖阻塞
- **人员负载**：各组成员当前工作动态
- **里程碑**：已完成和待完成的关键节点

### Step 3: 生成 HTML

生成按日期命名的 HTML 文件（如 `2026-07-10.html`），包含：
1. 组织架构展示
2. 整体概览（KPI + 表格）
3. 风险与阻塞项
4. 关键里程碑
5. 人员负载
6. 总结建议

### Step 4: 更新首页索引

更新 `index.html` 或维护一个报告归档列表，按日期倒序排列所有历史报告链接。

### Step 5: 推送到 GitHub

```bash
cd /tmp/dashbord_report
git pull
cp <generated-html> .
# 更新 index.html 添加新报告链接
git add .
git commit -m "daily report: $(date +%Y-%m-%d)"
git push
```

## 注意

1. 如果 `+record-list` 返回 `has_more: true`，需要处理分页
2. 报告涉及的负责人姓名等个人信息仅供内部使用
3. 数据变化（表结构、字段名变更）时需要同步更新本 skill
4. GitHub push 需要配置 token 认证，推荐使用环境变量 `GITHUB_TOKEN`
