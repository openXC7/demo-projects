# OpenXC7 FPGA toolchain demo projects

This repository contains demo projects for various Xilinx Series 7
development boards. They are intended to give you a quick
and easy template to use as a basis for your own projects,
and also to demonstrate the current capabilites of the toolchain.

[![NLnet Foundation](https://img.shields.io/badge/funded%20by-NLnet%20Foundation-74AA00)](https://nlnet.nl/)
[![smoke](https://github.com/openXC7/demo-projects/actions/workflows/smoke.yml/badge.svg)](https://github.com/openXC7/demo-projects/actions/workflows/smoke.yml)
[![test matrix](https://img.shields.io/badge/test%20matrix-dashboard-blue)](https://openXC7.github.io/demo-projects/)

The [test matrix dashboard](https://openXC7.github.io/demo-projects/) shows
the pass/fail status of every demo project across recent CI runs; the table
below is the same matrix, embedded and updated by CI.

<!-- matrix-report:start -->
| project | [smoke #160](https://github.com/openXC7/demo-projects/actions/runs/51572708207) | [heavy #141](https://github.com/openXC7/demo-projects/actions/runs/51548432955) | [heavy #140](https://github.com/openXC7/demo-projects/actions/runs/51289389666) | [heavy #139](https://github.com/openXC7/demo-projects/actions/runs/51014254613) | [smoke #156](https://github.com/openXC7/demo-projects/actions/runs/51006809019) | [heavy #138](https://github.com/openXC7/demo-projects/actions/runs/50763252140) | [heavy #137](https://github.com/openXC7/demo-projects/actions/runs/50599193284) | [heavy #136](https://github.com/openXC7/demo-projects/actions/runs/50461725817) | pass rate |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `blinky-digilent-arty` | [✔](https://github.com/openXC7/demo-projects/actions/runs/51572708207/job/159407975955) | · | · | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51006809019/job/158009479350) | · | · | · | 100% |
| `blinky-digilent-basys-3` | [✔](https://github.com/openXC7/demo-projects/actions/runs/51572708207/job/159407976089) | · | · | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51006809019/job/158009479432) | · | · | · | 100% |
| `blinky-digilent-zybo` | [✔](https://github.com/openXC7/demo-projects/actions/runs/51572708207/job/159407976363) | · | · | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51006809019/job/158009479433) | · | · | · | 100% |
| `blinky-genesys2` | [✔](https://github.com/openXC7/demo-projects/actions/runs/51572708207/job/159407976140) | · | · | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51006809019/job/158009479529) | · | · | · | 100% |
| `blinky-kc705` | [✔](https://github.com/openXC7/demo-projects/actions/runs/51572708207/job/159407976061) | · | · | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51006809019/job/158009479300) | · | · | · | 100% |
| `blinky-qmtech` | [✔](https://github.com/openXC7/demo-projects/actions/runs/51572708207/job/159407975981) | · | · | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51006809019/job/158009479475) | · | · | · | 100% |
| `blinky-stlv7325` | [✔](https://github.com/openXC7/demo-projects/actions/runs/51572708207/job/159407976116) | · | · | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51006809019/job/158009479285) | · | · | · | 100% |
| `bscan-user1-alinx-ax7035b` | [✔](https://github.com/openXC7/demo-projects/actions/runs/51572708207/job/159407976299) | · | · | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51006809019/job/158009479407) | · | · | · | 100% |
| `ddr3-test-arty-s7` | [✔](https://github.com/openXC7/demo-projects/actions/runs/51572708207/job/159407976105) | · | · | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51006809019/job/158009479358) | · | · | · | 100% |
| `dsp-test-arty-s7` | [✔](https://github.com/openXC7/demo-projects/actions/runs/51572708207/job/159407976286) | · | · | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51006809019/job/158009479514) | · | · | · | 100% |
| `litex-ddr-arty-s7` | [✔](https://github.com/openXC7/demo-projects/actions/runs/51572708207/job/159407976202) | · | · | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51006809019/job/158009479510) | · | · | · | 100% |
| `litex-ddr-enclustra-kx2` | [✔](https://github.com/openXC7/demo-projects/actions/runs/51572708207/job/159407976199) | · | · | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51006809019/job/158009479507) | · | · | · | 100% |
| `litex-ddr-hdmi-enclustra-kx2` | [✔](https://github.com/openXC7/demo-projects/actions/runs/51572708207/job/159407976473) | · | · | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51006809019/job/158009479682) | · | · | · | 100% |
| `litex-ddr-hdmi-stlv7325` | [✔](https://github.com/openXC7/demo-projects/actions/runs/51572708207/job/159407976450) | · | · | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51006809019/job/158009480132) | · | · | · | 100% |
| `litex-ddr-hpcstore-k420t` | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51548432955/job/159314752219) | [✔](https://github.com/openXC7/demo-projects/actions/runs/51289389666/job/158436980787) | [✔](https://github.com/openXC7/demo-projects/actions/runs/51014254613/job/157498490560) | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/50763252140/job/156648345442) | [✔](https://github.com/openXC7/demo-projects/actions/runs/50599193284/job/156130303206) | [✔](https://github.com/openXC7/demo-projects/actions/runs/50461725817/job/155702947499) | 100% |
| `litex-ddr-kc705` | [✔](https://github.com/openXC7/demo-projects/actions/runs/51572708207/job/159407976355) | · | · | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51006809019/job/158009479567) | · | · | · | 100% |
| `litex-ddr-qmtech-artix7` | [✔](https://github.com/openXC7/demo-projects/actions/runs/51572708207/job/159407976300) | · | · | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51006809019/job/158009479655) | · | · | · | 100% |
| `litex-ddr-qmtech-kintex7` | [✔](https://github.com/openXC7/demo-projects/actions/runs/51572708207/job/159407976293) | · | · | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51006809019/job/158009479657) | · | · | · | 100% |
| `litex-ddr-stlv7325` | [✔](https://github.com/openXC7/demo-projects/actions/runs/51572708207/job/159407976323) | · | · | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51006809019/job/158009479489) | · | · | · | 100% |
| `litex-minimal-arty-s7` | [✔](https://github.com/openXC7/demo-projects/actions/runs/51572708207/job/159407976251) | · | · | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51006809019/job/158009479479) | · | · | · | 100% |
| `litex-sata-alientek-davincipro` | [✔](https://github.com/openXC7/demo-projects/actions/runs/51572708207/job/159407976434) | · | · | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51006809019/job/158009479805) | · | · | · | 100% |
| `picosoc` | [✔](https://github.com/openXC7/demo-projects/actions/runs/51572708207/job/159407976462) | · | · | · | [✔](https://github.com/openXC7/demo-projects/actions/runs/51006809019/job/158009479845) | · | · | · | 100% |

✔ pass · ✖ fail · … running / cancelled · · not in run. Newest run left. Cells link to the workflow job.

<!-- matrix-report:end -->

## Building with the release package

The projects build with `make` in their directory. With a release package
from [openXC7/distribution](https://github.com/openXC7/distribution/releases)
unpacked and its `bin` directory on `PATH`, plus yosys for synthesis:

```sh
export PATH=/path/to/openxc7/bin:$PATH
make -C blinky-kc705
```

Two projects need more than `make`: bramtest builds with `make all`, and
picosoc needs a board, for example `make BOARD=kx2`.

`openXC7.mk` recognises the package by the `BUILD-INFO.json` at its root. It
then places with `nextpnr-xilinx --device <part>`, which uses the package's
prebuilt chip database, and assembles the bitstream with `fasm2frames` and
`xc7frames2bit`, because the package has no `fpga-as`. Set
`OPENXC7_RELEASE=0` to use the toolchain-nix or toolchain-installer flow
anyway. Its tools then come from `PATH` as before, so put that toolchain first.

`make` does not notice a change of toolchain by itself. After switching
between the release package and another toolchain, or between two releases,
run `make clean` first.

## Hardware checks

The matrix above is hardware-free: it proves a bitstream builds, not that it
behaves. Four demos ship a host-side check to run against a real board.
These are manual checks by design — CI has no board attached, so nothing here
runs in a workflow; flash the design and run the script yourself.

- `dsp-test-arty-s7/verify.py` — captures the UART (115200 8N1) and checks
  `p == a*b` on every snapshot line, which is the signature of
  nextpnr-xilinx#159's missing DSP tile-constant bits.
- `lutram-test-arty-s7/verify.py` — checks a 64 x 8 distributed RAM, which
  yosys infers as 8 x `RAM64X1S` in 2 SLICEM sites (nextpnr-xilinx#195: those
  used to abort at packing). Four write/read passes (address-as-data,
  complement, and two mixed patterns) are re-derived host-side from the
  streamed `p<a> a=<addr> d=<data> e=<on-chip error count>` lines, so a packer
  that agrees with itself still fails. This demo cannot be built by the pinned
  toolchain until #195 is released, so it is not in the matrix yet.
- `ddr3-test-arty-s7/verify.py` — drives the controller's UART bridge
  (9600 8N1: write bytes `'a'..'z'`, read them back with `'A'..'Z'`) and
  checks the write/read-back pairs. A served read proves the controller
  reached DONE_CALIBRATE and that data survives the DDR3 round trip; the four
  debug LEDs only show the calibration state and cannot be scripted.
- `bscan-user1-alinx-ax7035b/user1-test.tcl` — an OpenOCD script (`make test`)
  for an 8-bit register behind the JTAG USER1 instruction (`BSCANE2`): it
  writes eight values to the board's LEDs through the JTAG cable and reads each
  one back from the register, so the write, UPDATE and capture paths are
  checked without a UART and without anyone looking at the LEDs.
