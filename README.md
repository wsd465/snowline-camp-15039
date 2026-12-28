# Snowline Camp | Godot survival workshop

## 北岸 · 雪线营地 · Godot 生存建造 · 专家

一道完整游戏开发题。brief/task.md 为题面。starter/project.godot 可独立启动，保留基础场景、输入与配置，玩法留给解题者。reference/project.godot 为可玩成品，规则在 reference/model.gd。根目录运行 python tools/student.py 可分离起始包。

Godot 4.4.1 标准版 GDScript，Windows 10，兼容渲染器。下载官方标准版，将控制台程序加入 PATH 并命名为 godot，或把 GODOT 环境变量指向该程序供 Python 脚本调用。无需 .NET、外部资源与联网。 解压根目录运行 godot --path reference，起始版为 godot --path starter，或导入后 F5。python verify.py 以 Python 3.12 标准库分别校验成品、故意改错的 R2 和未完成工程，只有第一组完整通过且另外两组能检出错误才算成功。

在雪线建设营地。初始 1 木、12 °C，采集每次 3 木，最多 4 次。营心火提供 2 热，迎风侧提供 3 热，另一侧不供热。风向向右时西侧迎风。三处各限一火，风棚限一座，每项耗材 3，拆火只返还 2 并立即撤掉该热区。夜间禁止施工，六秒内每秒变温为火力加风棚的 2 点贡献再扣 5、6、7 点（按段）。第三段夜间第 3 秒转风。温度降到 0 失败，坚持到天亮得 100 加剩余温度。入夜前用换位置在营心、东侧和西侧之间循环，点转风可预演热区变化。正式按序通三段，N 进下一段。只有已通关段可训练，练习不改总分。R 重开正式，P 暂停和继续，T 重试。点回看事件逐条复核事件帧号。结束后普通动作不再改分。

采集两次共 7 木。建火和风棚各扣 3，第三次建造被拒，仍余 1。连续拆同一火只返一次，热量当步清零。另开正式采集四次，三处各建一火并建风棚，每晚都能过关。直接入夜会失温。

实机固定 30 与 120 帧率分别绘制 250 和 1000 帧，同一份输入推进 500 个规则步，每 10 步保存状态。两份输入、状态序列和结局完全一致，常规路线得 124 分。另将首个输入改错，动作组索引从 0 开始，首次变化定位为 0。 evidence/render-30.json、evidence/render-120.json 为实际双帧率记录。evidence/reference.json 保存每步判据、实值、顺序与反例。evidence/difference.json 可查首个差异。evidence/run.mp4 为 30 帧实机采样，evidence/changes.md 记录修改前后与 Agent 反馈。agent/play.md 和 rubric.csv 对应原始要求，每项 1 分，6 项全过且自动检查通过才合格。

额外边界的前、中、后三份快照保存在 evidence/edge.json。

## 实机复测

用可写的空目录设置环境变量 FRAMES 和 EVIDENCE，分别将 HZ 设为 30 和 120，以下是根目录实际命令与原始输出。脚本固定模拟帧率，不表示硬件跑分。

```text
$ godot --path reference --audio-driver Dummy --fixed-fps 30 --disable-vsync --script res://tests/film.gd
Godot Engine v4.4.1.stable.official.49a5bc7b6 - https://godotengine.org
OpenGL API 3.3.0 NVIDIA 616.56 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3050 Laptop GPU

render 30 frames=250 steps=500 phase=won hp=3 points=124
$ godot --path reference --audio-driver Dummy --fixed-fps 120 --disable-vsync --script res://tests/film.gd
Godot Engine v4.4.1.stable.official.49a5bc7b6 - https://godotengine.org
OpenGL API 3.3.0 NVIDIA 616.56 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3050 Laptop GPU

render 120 frames=1000 steps=500 phase=won hp=3 points=124
```

![运行画面](evidence/active.png)

## 在解压根目录复核

```text
$ python verify.py
Windows 10.0.19045 AMD64 Python 3.12.16
$ godot --headless --path reference --script res://tests/run.gd
Godot Engine v4.4.1.stable.official.49a5bc7b6 - https://godotengine.org

checks=24 failed=0 first=none
exit 0
$ godot --headless --path reference --script res://tests/run.gd -- negative
Godot Engine v4.4.1.stable.official.49a5bc7b6 - https://godotengine.org

checks=24 failed=1 first=R2.boundary
exit 1
$ godot --headless --path starter --script res://tests/run.gd
Godot Engine v4.4.1.stable.official.49a5bc7b6 - https://godotengine.org

checks=24 failed=19 first=R5.pause
exit 1
Godot 15039 | reference, negative control and incomplete starter | PASS
```

[来源与授权](SOURCES.md)
