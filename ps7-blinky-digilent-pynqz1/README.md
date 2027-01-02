# ps7-blinky-digilent-pynqz1

Zynq-7020 (`xc7z020clg400-1`) PS7 + AXI GPIO blinky demo for the Digilent PYNQ-Z1, booting from SD card with a `GenZ`-generated `ps7_init` and `antmicro/zynq-mkbootimage`.

## Prerequisites

- OpenXC7 toolchain (`nextpnr-xilinx`, `fasm2frames`/`xc7frames2bit` or `fpga-as`, and `yosys`), either:
  - an unpacked release package from [openXC7/distribution](https://github.com/openXC7/distribution/releases) with its `bin/` directory on `PATH`, or
  - a `toolchain-nix` / `toolchain-installer` prefix with `ZYNQ7_CHIPDB` and `NEXTPNR_XILINX_DIR` configured as described in the top-level [README](../README.md).
- `bash`, `git`, `make`, `python3`, `wget`, `sha256sum`, `tar`
- `libelf-dev` (to build `zynq-mkbootimage`)

`genz_setup.sh` downloads and SHA-256-verifies Arm GNU Toolchain `14.2.rel1` (`x86_64-arm-none-eabi`) automatically; the distro `gcc-arm-none-eabi` package is not used.

## Pinned external revisions

`genz_setup.sh` pins its external repositories (all overridable via environment variables):

| Variable | Repository | Default revision |
|---|---|---|
| `GENZ_REV` | `https://github.com/regymm/GenZ.git` | `842a8f6471bd0b0765f24bc2eaaa1d8f82347dde` |
| `EMBEDDEDSW_REV` | `https://github.com/regymm/embeddedsw.git` | `01914be60c881f67799fdb55ce9af8b8a0c1a9e3` |
| `MKBOOTIMAGE_REV` | `https://github.com/antmicro/zynq-mkbootimage.git` | `91de1b25050435e55aeb5fd295bd09221309d765` |

## Build

Bitstream only (no external git downloads or Arm toolchain needed):

```sh
make
```

Full SD boot image (`BOOT.BIN` = `fsbl.elf` + `ps7_axi_blinky.bit` + `hello-world.elf`):

```sh
./genz_setup.sh
```

Clean generated sources and build outputs (keeps the downloaded Arm toolchain):

```sh
./genz_setup.sh clean
```

`genz_setup.sh` passes `SHELL=/bin/bash` to the `embeddedsw` Makefiles because they use bash-specific `==` tests that fail under `/bin/sh` (`dash`) on Debian/Ubuntu. If upgrading from an older unpinned checkout of `GenZ`, `embeddedsw`, or `zynq-mkbootimage`, run `./genz_setup.sh clean` once before rebuilding.

## Expected hardware behavior

From `embeddedsw` `lib/sw_apps/hello_world/src/helloworld.c` built with `-DAXI_TEST`:

- Copy `BOOT.BIN` to the root of a FAT32-formatted microSD card, set the PYNQ-Z1 boot jumper (`JP4`) to `SD`, and connect the USB-UART port (`115200 8N1`).
- On cold boot, the UART prints:
  - `Hello World`
  - `Successfully ran Hello World application`
  - `AXI GPIO set.`
  - `Hello` roughly every 2 seconds.
- On the AXI GPIO register at `0x41200000` (wired to `led[3:0]` on `R14`, `P14`, `N16`, `M14`):
  - initially writes `0xffffffff` (all four LEDs on),
  - then alternates every ~1 second between `0x5` (LD0 and LD2 on) and `0xa` (LD1 and LD3 on).

## Verified host build status (2027-01-01 UTC)

- Toolchain: `openXC7/distribution` release `2027-01-01` (`nextpnr-xilinx` `23853bb4`, `prjxray-db` `50b40e30`, `prjxray` `1c07cbb2`, `fasm` `f178800f`, `chipdb-id` `de088b0bcb3fa78e`) + `Yosys 0.52`.
- Bitstream build: passed (0 errors, 1 warning: unconstrained `FCLK_CLK_buffered[0]` timed at 12.00 MHz, achieved 282.09 MHz).
- Bitstream determinism (two clean `make` runs, `normbit.py`): `3da56a8c39c1cacbf6f857cfe6a1e45e382e78d55e74cc1178cdeb15dac8ce17`.
- `BOOT.BIN` build (`./genz_setup.sh`): passed (4.0 MiB; raw SHA-256 varies across rebuilds due to embedded timestamps/ELF metadata).
- Hardware SD-boot validation (2027-01-01 UTC / 2027-01-02 EET):
  - Same `BOOT.BIN` (SHA-256 `7ac38efdbf23e0f7201de67d74904f77300e4e423a7ea50819859c04ffc68d85`) tested via FAT32 microSD (`JP4=SD`) on two Digilent PYNQ-Z1 boards.
  - Digilent PYNQ-Z1 (`003017B843EE`): **PASS** — UART (`/dev/ttyUSB2`, 115200 8N1) printed `Hello` every ~2 s; user confirmed `LD0+LD2` / `LD1+LD3` alternating every ~1 s.
  - Digilent PYNQ-Z1 (`003017BE9B54`): **PASS** — UART (`/dev/ttyUSB3`, 115200 8N1) printed `Hello` every ~2 s simultaneously with the first board; user confirmed `LD0+LD2` / `LD1+LD3` alternating every ~1 s.
