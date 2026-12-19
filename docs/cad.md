# 模型与试配

[返回项目](../README.md)　·　[实拍](demo.md)

下文尺寸均以毫米计。几种方案可以分别打开，不需要把它们装到同一副夹爪上。

## 自制短接头

| 文件 | 参考轴齿顶直径 | 外观 | 外形尺寸 |
| --- | ---: | --- | --- |
| [hub-A.stl](../prints/hub-A.stl) | 4.70 | 双圆端 | 19.05 × 8.00 × 4.40 |
| [hub-B.stl](../prints/hub-B.stl) | 4.90 | 一端削平 | 18.30 × 8.00 × 4.40 |

[hub.scad](../cad/hub.scad) 用 21 齿近似轮廓构造试配孔。两档的径向设计余量都是 0.08，孔深 3.20。短耳宽 4.65、厚 1.80。档位用于辨认样件，实际配合会受舵机批次和打印收缩影响。

`model` 选 `hub_A` 或 `hub_B` 可以直接导出短接头。备好下方原件后，选 `fit_seat` 可生成 21 × 11 × 4 的夹指根部试配座。选 `driven_finger` 生成对应的整根夹指。`assembly` 是装配视图。

## 原配十字舵盘

[cross_horn.scad](../cad/cross_horn.scad) 在原夹指上开槽。`part` 选 `fit_coupon` 先导出试样，选 `active_jaw` 导出改造后的主动夹指。

| 参数 | 设计值 | 配合位置 |
| --- | ---: | --- |
| `slot_width` | 6.20 | 短臂与横槽 |
| `slot_depth` | 2.10 | 短臂的嵌入深度 |
| `pilot_diameter` | 8.10 | 中心圆柱的过孔 |
| `long_arm_relief` | 7.20 | 上下两条长臂的让位口 |

## 夹口与底座

- [grooved_tip.scad](../cad/grooved_tip.scad) 在夹持面前端保留平面，后方各留一道半径 3、深 1.5 的圆弧槽。默认的 `tip_sample` 是可直接导出的局部试样。`fixed_body` 使用原底座，`moving_jaw` 使用上面的短接头版夹指。本次整理把过渡段嵌入原夹臂 0.20，并稍收窄衔接截面，减少导出网格中的共面退化。这个修订仅经过模型导出检查。
- [trim_base.scad](../cad/trim_base.scad) 是单独的底座改件。它切去原底座尾叉，并将方孔贯通至舵机仓。

<a id="upstream"></a>
## 获取原夹指和底座

在仓库根目录运行下列命令。第一条只从 GrippyBot 的[固定版本](https://github.com/AryanMadhavVerma/grippybot/tree/c33eca37e4c51a27ef3c9c65b102371f167b0f1b/assembly/stl)读取两份 STL，逐份核对 SHA-256 校验值。后两条使用 OpenSCAD 命令行，也可以在图形界面选择相同零件，按 F6 渲染后导出。

```sh
python3 tools/fetch_bases.py
openscad -o cad/upstream/DrivenFinger_V1.stl -D 'model="driven_finger"' cad/hub.scad
openscad -o grooved-jaw.stl -D 'part="moving_jaw"' cad/grooved_tip.scad
```

原件保存在 `cad/upstream/`，原模型的使用与分发请遵循原作者的授权。

## 单摆臂概念设计

[single_arm.scad](../cad/single_arm.scad) 独立生成[舵机座与固定夹指](../prints/concept-body.stl)和[活动夹指](../prints/concept-jaw.stl)。活动侧跟随舵盘旋转。若夹面长度为 13、转角约 18.3°，夹口两端相差约 4.08。这意味着用平面夹方块时，靠轴的一端会先接触。这个几何结果还需要实物验证。舵机外形参考 [TowerPro SG90 Analog](https://towerpro.com.tw/product/sg90-analog/)。

## 网格检查

`python3 tools/inspect_stl.py prints/*.stl` 读取二进制 STL，检查三角面、每条边的反向配对与有向体积，列出模型尺寸。检查不覆盖自相交、实际公差和强度。
