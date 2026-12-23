# Recreating the test environment

## 1. Apply the two patches

Use new checkouts. Run the following from this repository's root in PowerShell with Git installed. Both patches were checked against the indicated commits.

```powershell
git clone https://github.com/PCSX2/pcsx2.git
git -C pcsx2 checkout --detach 337daf7ed9a1529da26abdcbef996407b8071145
git -C pcsx2 apply --check ../patches/pcsx2.patch
git -C pcsx2 apply ../patches/pcsx2.patch

git clone https://github.com/Arawn-Davies/kernelreloaded.git
git -C kernelreloaded checkout --detach 9619ab7d6846baaba63c9b4037e7eb2e3774feb2
git -C kernelreloaded apply --check ../patches/kernelreloaded.patch
git -C kernelreloaded apply ../patches/kernelreloaded.patch
```

## 2. Build the host and loader

The Windows build used Visual Studio 2022 Community, x64, the matching PCSX2 dependencies under `pcsx2/deps`, CMake and Ninja. With those dependencies prepared, run from an x64 Developer Command Prompt inside the PCSX2 checkout.

```bat
set "INCLUDE=%CD%\deps\include\directx;%INCLUDE%"
cmake -S . -B build -G Ninja -DCMAKE_PREFIX_PATH="%CD%\deps" -DCMAKE_BUILD_TYPE=Release -DDISABLE_ADVANCE_SIMD=ON -DENABLE_QT_UI=ON
cmake --build build --parallel 6 --target pcsx2-qt
```

Build the patched KernelReloaded checkout under Linux with its prerequisite toolchain. The test used `bash build.sh FAKE_EXTRA_RAM=` for a 32 MiB guest. Keep the resulting loader and kernel together in a dedicated boot directory.

## 3. Supply the guest

This part requires an existing offline PSBBN installation. The patches do not create a bootable disk. The working setup used an NTSC US BIOS dump, Linux 2.4.17 for PS2, Definitive Patch 5.1.1 and English pack 5.1.2. The guest disabled Ethernet and omitted the physical power-button RPC. The historical cross-toolchain also needed an assembler copy workaround. The toolchain and guest build environment are not packaged here.

The [buffered kernel edits](tools/music-config.sh) and [conversion loop](tools/music-fast.c) are provided for reference. The packaged helper has not been run against the kernel source. Run the script once at the root of a disposable, matching kernel source tree before oldconfig. Inspect the resulting changes to `drivers/ps2/sd.c` before compiling.

The virtual disk used APA partitions with the Linux root on `/dev/hda1`, Navigator on `/opt0`, the database on `/opt1` and music on `/opt2`. Use a writable copy of a virtual disk, never a physical drive. Keep a clean backup and run one emulator instance per image.

Loader settings used in this test:

```ini
KernelFileName=host:linux.elf
KernelParameter=root=/dev/hda1 rw romcons console=tty0 console=romcons ide=nodma ip=off
```

After the usual guest mounts and environment setup, the runlevel 4 startup script changed to `/opt0/bn`, printed `PSBBN-launch` to the console immediately before starting `./bn`, then logged its exit status. The marker switches the emulator into Navigator timing.

## 4. Configure a separate portable profile

Use Direct3D 11, enable DEV9 HDD with the copied APA image, disable Ethernet, and leave the full EE recompiler **off**. Host filesystem access was enabled for the loader. Only use trusted guest software. Enable file logging for diagnostics.

Set these variables in a fresh PowerShell session. Replace the example paths with the actual files.

```powershell
$env:PCSX2_STRICT_USEG = '1'
$env:PSBBN_KLOG = '1'
$env:PSBBN_AUDIO = '1'
$env:PSBBN_EE_DIVISOR = '8'
Remove-Item Env:PSBBN_LIVE_TIMING -ErrorAction SilentlyContinue
Remove-Item Env:PSBBN_AUDIO_JIT -ErrorAction SilentlyContinue
$kernel = 'C:\PSBBN\boot\linux.elf'
if ((Get-FileHash $kernel -Algorithm SHA256).Hash -eq '93BFCDA94E2203A62A4A1D8664EACE3A4D7D5748EFCB4EF86887FB1BCF430E50') {
    $env:PSBBN_AUDIO_JIT = '1'
}
Set-Location C:\PSBBN\portable
.\pcsx2-qt.exe -portable -nogui -fastboot -- C:\PSBBN\boot\kloader.elf
```

The JIT entry at `0x801817b8` is specific to the tested kernel. Different compiler output can move the loop. Leave the JIT variable unset for other builds. A value of `0` still counts as present. For a normal CPU budget set the divisor to 1.

## 5. Verify

Wait for the English Top Menu and open Channels → Music → Collection. The animated lights alone only confirm the startup program ran. A generic error with a Back prompt appeared on this setup. Pressing Cross once continued to the menu. Its cause remains unknown.

For the hybrid path look for `Navigator audio JIT calls` in the emulator log. Start playback, avoid track changes, and collect at least 61 timing samples. From this repository run:

```powershell
python tools/measure.py C:\PSBBN\portable\logs\emulog.txt
```

Compare the same track and time range when changing settings. Log output can contain local paths and guest diagnostics. Share the summary instead of a raw log.
