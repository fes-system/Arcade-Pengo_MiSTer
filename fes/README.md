# FES port

This fork builds Pengo (arcade) for the FES DE25 against the FES MiSTer shell
(fes-system/fes ADR 0011). Upstream: https://github.com/MiSTer-devel/Arcade-Pengo_MiSTer. The `master` branch mirrors
upstream; port work is on `fes`. Port files live under `fes/`; every edit to
an upstream file is marked `FES:` with its reason.

## Changes from upstream

- `rtl/dpram.vhd` is a new inferred RAM under GPL-3.0-or-later. Upstream's file
  carries no licence, and it wraps an Altera RAM mode that the Agilex 5 does
  not have. Both ports use one clock, as every instance here does.
- `rtl/sega_decode.vhd` is written from the 315-5010 table in MAME, under
  BSD-3-Clause, because upstream's file carries no licence. Both give the same
  output for every address, data byte and M1 state.
- `Arcade-Pengo.sv` takes emu's ports from `sys/emu_ports.vh`, as newer
  upstream cores do. Upstream lists an older set by hand.
- `Arcade-Pengo.sv` and `rtl/hiscore.v` declare a few signals before their
  first use, because Quartus Pro refuses or mistypes them otherwise.
- `rtl/*.vhd` instantiate with `entity work.x` and no longer name the unused
  Xilinx `UNISIM` library.

The FES shell supplies `arcade_video`, `arcade_sync_fix` and `screen_rotate`,
and FES turns the picture itself, so upstream's `sys/` versions and its DDR3
framebuffer are not built.

High scores are not saved on FES yet. ROM sets are never part of this
repository; the player supplies them.
