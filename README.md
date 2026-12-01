# iTMaster AI (work in progress)

Early-stage OFX plugin project for Grass Valley EDIUS 11. **Currently only a diagnostic pass-through plugin exists; there is no AI processing, no installer, and no Windows binary yet.** See `docs/STATUS.md` for the full ledger.

## Build on Windows 11 (Visual Studio 2022, x64) — untested instructions

```bat
git clone https://github.com/AcademySoftwareFoundation/openfx.git third_party\openfx
cmake -S . -B build -G "Visual Studio 17 2022" -A x64
cmake --build build --config Release
ctest --test-dir build -C Release --output-on-failure
```

Output: `build\Release\iTMasterAI_Probe.ofx` (a DLL with the .ofx extension).

An OFX bundle is a folder: `iTMasterAI_Probe.ofx.bundle\Contents\Win64\iTMasterAI_Probe.ofx`. Create that structure and copy the bundle into the OFX plugin folder EDIUS scans. The standard OFX location is `C:\Program Files\Common Files\OFX\Plugins`; whether EDIUS 11 uses it is unverified, so check EDIUS's own documentation/settings.

## Build on Linux (what was actually run here)

```bash
git clone https://github.com/AcademySoftwareFoundation/openfx.git third_party/openfx
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build && ctest --test-dir build --output-on-failure
```
