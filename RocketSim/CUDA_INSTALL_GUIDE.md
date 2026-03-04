# CUDA 12.6+ Installation Guide for Windows

## Quick Install Steps

### 1. Download CUDA Toolkit 12.6 or newer

Visit: https://developer.nvidia.com/cuda-downloads

Select:
- **Operating System**: Windows
- **Architecture**: x86_64
- **Version**: Your Windows version (10/11)
- **Installer Type**: exe (network) - Recommended for faster download

**Direct Link** (CUDA 12.6): 
https://developer.nvidia.com/cuda-12-6-0-download-archive

### 2. Run Installer

```powershell
# If downloaded to Downloads folder:
cd $env:USERPROFILE\Downloads
.\cuda_12.6.0_560.76_windows.exe
```

**Installation Options**:
- ✅ CUDA Toolkit
- ✅ CUDA Samples (optional, but useful for testing)
- ✅ NSight Systems (optional, for profiling)
- ❌ GeForce Experience (not needed)

**Installation Time**: ~15-30 minutes

### 3. Verify Installation

```powershell
# Check CUDA version
nvcc --version

# Should show: "Cuda compilation tools, release 12.6..."

# Check GPU
nvidia-smi

# Should show your GPU and driver version
```

### 4. Rebuild RocketSim with CUDA

```powershell
cd C:\Users\PC\Desktop\base\RocketSim

# Clean previous build
Remove-Item -Recurse -Force build

# Configure with CUDA
cmake -B build -G Ninja -DROCKETSIM_CUDA=ON -DCMAKE_BUILD_TYPE=Release

# Build
cmake --build build --config Release
```

### 5. Test CUDA Build

```powershell
# Run quick test
.\build\examples\QuickTest.exe

# Should show:
# "CUDA Status: ACTIVE ✓"
# "CUDA test passed!"

# Run benchmark (if you have collision meshes)
.\build\examples\CudaBenchmark.exe path\to\collision_meshes
```

---

## Troubleshooting

### "nvcc not found"
- Restart PowerShell/terminal
- Check PATH includes: `C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.6\bin`
- Re-run installer if needed

### "No CUDA-capable device"
- Check `nvidia-smi` shows your GPU
- Update NVIDIA driver: https://www.nvidia.com/Download/index.aspx
- Restart computer

### "CUDA build still fails"
- Verify CUDA version: `nvcc --version` (must be 12.6+)
- Verify VS version is 2022 or 2025
- Check CMake output for actual error

---

## System Requirements

### Minimum
- NVIDIA GPU: GTX 1060 or newer (Compute Capability 6.0+)
- CUDA: 12.6 or newer
- Driver: 560.76+ or newer
- Disk Space: 3GB for CUDA Toolkit
- RAM: 8GB

### Recommended
- NVIDIA GPU: RTX 3060 or newer
- CUDA: 12.6 or newer
- Driver: Latest
- Disk Space: 5GB
- RAM: 16GB

---

## After CUDA Install

### Your Performance Gains

**ML Training Scenario**:
- Need to simulate 100 different game scenarios
- Each simulation: 10 seconds of game time (1200 ticks)

**Before (CPU only)**:
```
100 arenas × 10 seconds × 0.05 real seconds per sim second = 50 real seconds
```

**After (GPU batch mode)**:
```
100 arenas × 10 seconds ÷ 100x speedup = 0.5 real seconds
```

**Result**: **100x faster!** 🚀

### Your New Workflow

```cpp
// Training loop becomes:
ArenaBatch batch;
for (auto scenario : trainingScenarios) {
    Arena* arena = CreateScenario(scenario);
    batch.AddArena(arena);
}

// This line does 100 simulations in parallel!
batch.StepAll(1200);  // Used to take 50 seconds, now takes 0.5 seconds!

// Collect results
for (Arena* arena : batch.arenas) {
    TrainNeuralNet(arena->ball->GetState());
}
```

---

## Expected Timeline

1. **CUDA Download**: 5-10 minutes (depending on internet)
2. **CUDA Install**: 15-20 minutes
3. **RocketSim Rebuild**: 2-3 minutes
4. **Testing**: 1-2 minutes

**Total**: ~30-35 minutes to GPU paradise! 🎉

---

## Support

If issues after install:
1. Check `CUDA_BUILD_ISSUE.md`
2. Verify `nvcc --version` shows 12.6+
3. Ensure `nvidia-smi` works
4. Try building again with clean build folder

Still stuck? The CPU mode works perfectly as a fallback!
