# claude-cli-plus

给官方 `claude` CLI 加一个右侧信息面板，纯 shell + tmux，零依赖。

```
+----------------------------+--------------+
|                            | PROJECT      |
|                            | ----------   |
|     official `claude`      | 项目摘要      |
|                            |              |
|                            | ISSUES       |
|                            | ----------   |
|                            | #12 修一下…   |
|                            |              |
|                            | NEXT         |
|                            | ----------   |
|                            | 下一步建议    |
+----------------------------+--------------+
```

## 用法

```bash
# 加到 PATH（或建个 symlink）
export PATH="$PWD/bin:$PATH"

claude-plus              # 等同于 claude
claude-plus -c           # 透传参数给 claude
```

依赖：`tmux`、`claude`。可选：`gh`（用来拉 GitHub issue）。

## 面板内容来自哪

| 区块     | 数据源                                            |
| -------- | ------------------------------------------------- |
| PROJECT  | `CLAUDE.md` 头 10 行，没有则 `README.md`          |
| ISSUES   | `gh issue list`，没装 gh 则读 `TODO.md` 里的 `- [ ]` |
| NEXT     | `.claude-plus/next.md`                            |

## 调参

```bash
CLAUDE_PLUS_REFRESH=10 claude-plus    # 刷新间隔（秒），默认 5
CLAUDE_PLUS_WIDTH=40%  claude-plus    # 右栏宽度，默认 32%
```

要改样式或加内容，直接编辑 `bin/sidebar.sh`。
