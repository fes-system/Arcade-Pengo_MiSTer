# Pengo for FES

**This is the [FES](https://github.com/fes-system/fes) version, for the DE25-Nano.** It builds the arcade game Pengo as `mister.pengo`, from [MiSTer-devel/Arcade-Pengo_MiSTer](https://github.com/MiSTer-devel/Arcade-Pengo_MiSTer). The work is on the `fes` branch.

What FES changed:

- **Cleaned history.** Upstream's history holds the game's ROMs. `master` here is the same history without them, so this is not a GitHub fork.
- The RAM and the Sega decryption table are replaced. Upstream's carry no licence.
- High scores are not saved. The game ROMs are not in this repository: you supply your own MAME set.

Every change, with its reason, is in [fes/README.md](fes/README.md). Games tested on FES are listed at [fes-system.org](https://fes-system.org/cores/).

Upstream's README, with its credits and the MiSTer instructions, is [README.txt](README.txt).
