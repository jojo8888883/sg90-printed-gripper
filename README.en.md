# SG90 printed gripper

[中文](README.md) · [Bench recordings](docs/demo.md) · [CAD guide](docs/cad.md) · [STLs](prints)

We adapted the servo-to-finger interface on [GrippyBot](https://github.com/AryanMadhavVerma/grippybot) by Aryan Madhav Verma. The standard cross horn needed more clearance at the finger root. One design widens the recess to seat the horn. Another uses a short, printed spline hub and two tabs to transmit torque.

[<img src="media/pick.gif" width="274" alt="Handheld gripper picking up a printed part">](media/pick-release.mp4)

In the [pickup and release recording](media/pick-release.mp4), the operator positions and lifts the gripper by hand. A [push button](media/button.mp4) controls the servo. The separate [single-arm concept](cad/single_arm.scad) is a CAD study awaiting physical validation.

Use OpenSCAD to edit the parameters. The two hubs and two concept parts in [prints](prints) are standalone. To build variants using the original finger and base, run `python3 tools/fetch_bases.py`. The script checks two files from a pinned upstream revision and stores them under the ignored directory `cad/upstream/`.

```sh
python3 tools/inspect_stl.py prints/*.stl
python3 -m unittest discover -s tests -v
```

The offline checks use the Python standard library. They cover the four supplied binary STL files, bounding dimensions and edge pairing. Neither CAD dimensions nor a single recorded grasp establish a load rating.
