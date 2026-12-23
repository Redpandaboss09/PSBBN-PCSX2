# PSBBN on PCSX2

**PlayStation BB Navigator running on Windows through a modified PCSX2 build.**
An experimental compatibility project by [Redpandaboss09](https://github.com/Redpandaboss09).

I wanted a way to develop Music Channel features without moving a hard drive between my PC and PS2. This build boots PS2 Linux from a virtual HDD, reaches the English Navigator menus and plays music from the HDD while I test changes to the interface.

[Build notes](BUILD.md) Â· [Emulator patch](patches/pcsx2.patch) Â· [Loader patch](patches/kernelreloaded.patch) Â· [Playback data](results/playback.csv)

The [Music Channel artwork project](https://github.com/Redpandaboss09/open-bn/tree/Redpandaboss09/music-channel-artwork) is a separate set of Navigator scripts.

## What got it running

1. **Boot PS2 Linux.** The build incorporates KernelReloaded work on Emotion Engine exceptions, address translation and DEV9 ATA writes. The loader targets 32 MiB of RAM.
2. **Reach Navigator.** A guest startup script mounts the installed system and starts `bn`. The emulator waits for a console marker before changing CPU timing, so boot runs at normal timing.
3. **Hear the interface.** The patched SBIOS forwards Navigator sound commands to PCSX2. The host handles sample transfers, sound banks and one-shot effects. Sequence commands and background music are still incomplete.
4. **Keep music playing.** The EE interpreter handles Linux. A narrow recompiler path handles the kernel's 44.1 kHz stereo conversion loop. This avoids running the full guest under the recompiler, where Linux address-translation faults remain a problem.

## Playback results

Two recorded 60-second windows from the development build, both using the buffered guest kernel and EE divisor 8.

| CPU path | Average speed | Slowest interval | Longest quiet run | Host underruns |
|---|---:|---:|---:|---:|
| Interpreter | 99.60% | 92.52% | 516.5 ms | 0 |
| Interpreter + audio JIT | **99.98%** | **99.03%** | **0.1 ms** | 0 |

Speed compares emulated time with elapsed time. At divisor 8 the guest receives a reduced EE instruction budget. A reading of 100% can coexist with low animation frame rates. The tracks differed between runs, and the quiet-run counter includes natural silence. These observations cannot isolate the effect of the JIT or prove glitch-free playback.

## Scope

This is a source patch set and engineering record. It requires a separately prepared PS2 Linux environment, your own BIOS and Navigator installation, and a disposable virtual HDD. No BIOS, installed system, music, disk image or compiled emulator is included. Use a separate portable profile. General game compatibility, networking and full sound-command support are unverified.

## Credits

Built on [PCSX2](https://github.com/PCSX2/pcsx2), [Arawn-Davies/KernelReloaded](https://github.com/Arawn-Davies/kernelreloaded) and [CosmicScale's PSBBN Definitive Project](https://github.com/CosmicScale/PSBBN-Definitive-Project). The emulator patch combines existing KernelReloaded compatibility work with local timing, audio and diagnostic changes. The patches retain the licensing requirements of the projects they modify.

## Source notices

- The emulator patch changes PCSX2 source (© 2002–2026 PCSX2 Dev Team). See [GPL v3](LICENSES/PCSX2-GPL-3.0.txt) and the original file headers.
- The Linux compatibility changes incorporate [KernelReloaded’s PCSX2 patches](https://github.com/Arawn-Davies/kernelreloaded/tree/9619ab7d6846baaba63c9b4037e7eb2e3774feb2/tools/pcsx2). See the [KernelReloaded license](LICENSES/KernelReloaded-GPL-2.0.txt).
- The loader patch modifies TGE’s SBIOS sound handler (© 2008 Mega Man). See the [Academic Free License 2.0](LICENSES/TGE-AFL-2.0.txt).

See [build notes](BUILD.md) for the exact upstream revisions. This experimental code is provided without warranty.
