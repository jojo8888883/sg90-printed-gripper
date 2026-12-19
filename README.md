# SG90 · 3D 打印电动夹爪

[English](README.en.md)　·　[按键与抓放实拍](docs/demo.md)　·　[模型与试配](docs/cad.md)　·　[打印件](prints)

我们用一台 SG90 舵机驱动活动夹指，让它与固定夹指配合夹住打印件。试装时，原配十字舵盘的短臂无法在夹指横槽里完全落座。我们改了槽宽、槽深与中心孔，也做了两款直接套在输出轴上的短接头，用来比较传动接口的配合。

| 抓放实拍 | 十字舵盘试装 |
|:---:|:---:|
| [<img src="media/pick.gif" width="290" alt="操作者移动样机，按键控制夹爪抓起并释放打印件">](media/pick-release.mp4) | <img src="media/horn.jpg" width="326" alt="十字舵盘与主动夹指根部的安装位置"> |

[观看抓放](media/pick-release.mp4)　·　[观看按键控制](media/button.mp4)

演示中，操作者手持夹爪完成对准、抬升和移动，按键控制舵机开合。照片和录像记录了试装与抓放过程，单摆臂方案单独保留为概念设计。

## 两种传动接口

| 接口 | 扭矩怎样传到夹指 | 模型 |
| --- | --- | --- |
| 原配十字舵盘 | 两只短臂嵌入加宽的横槽，长臂由纵向开口让位 | [主动夹指与局部试样](cad/cross_horn.scad) |
| 自制短接头 | 内齿套在输出轴上，两侧短耳嵌入夹指，侧孔用来锁紧 | [参数化接头](cad/hub.scad) · [A 档](prints/hub-A.stl) · [B 档](prints/hub-B.stl) |

两种方案使用不同的配合尺寸。试装时应分别选用对应的夹指或试样。[模型说明](docs/cad.md)列出了各版尺寸、导出方式、圆槽夹口与独立单摆臂方案。

## 打开与检查

`prints/` 中的四个独立打印件可直接在 GitHub 预览，`cad/` 中的源文件用 OpenSCAD 打开。下面两条命令只读本地文件，要求 Python 3.9+，无需安装额外的包。

```sh
python3 tools/inspect_stl.py prints/*.stl
python3 -m unittest discover -s tests -v
```

夹爪本体的改造以 Aryan Madhav Verma 的 [GrippyBot](https://github.com/AryanMadhavVerma/grippybot) 为基础。仓库保留本项目的设计与改件。涉及原夹指和底座的模型通过[指定版本的原件](docs/cad.md#upstream)在本地生成。
