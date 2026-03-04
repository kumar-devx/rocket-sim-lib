# 🎯 **How to Create an .exe with RocketSim.lib**

## **What You Have:**

```
✅ build/RocketSim.lib (11.2 MB)
```

This is a **library**, not an executable. Libraries need to be **linked into a program** to create an .exe.

---

## **Quick Answer: How to Make an .exe**

### **Option 1: Create Your Own Program** ⭐ **EASIEST**

**1. Create your program** (`MyBot.cpp`):
```cpp
#include "RocketSim.h"
#include <iostream>

int main() {
    using namespace RocketSim;
    
    // Initialize
    RocketSim::Init("path/to/collision_meshes");
    
    // Create arena
    Arena* arena = Arena::Create(GameMode::SOCCAR);
    arena->AddCar(Team::BLUE);
    arena->AddCar(Team::ORANGE);
    
    // Simulate
    for (int i = 0; i < 120; i++) {  // 1 second
        arena->Step();
        
        // Print ball position every 30 ticks
        if (i % 30 == 0) {
            BallState ball = arena->ball->GetState();
            std::cout << "Ball at: " << ball.pos.x << ", " 
                      << ball.pos.y << ", " << ball.pos.z << std::endl;
        }
    }
    
    delete arena;
    return 0;
}
```

**2. Create CMakeLists.txt**:
```cmake
cmake_minimum_required(VERSION 3.8)
project(MyRLBot)

# Find RocketSim
set(ROCKETSIM_DIR "C:/Users/PC/Desktop/base/RocketSim")

# Create executable
add_executable(MyBot MyBot.cpp)

# Link RocketSim library
target_link_libraries(MyBot 
    ${ROCKETSIM_DIR}/build/RocketSim.lib
)

# Include RocketSim headers
target_include_directories(MyBot PRIVATE 
    ${ROCKETSIM_DIR}/src
)
```

**3. Build your program**:
```powershell
cmake -B build -G Ninja
cmake --build build
# Result: build/MyBot.exe ✅
```

---

### **Option 2: Use Python** (RLGym Integration)

If you're doing RL training, you probably want Python:

```python
import rlgym_sim
from rlgym_sim.utils import common_values

# RLGym automatically uses RocketSim
env = rlgym_sim.make()

# Training loop
for episode in range(1000):
    obs = env.reset()
    done = False
    
    while not done:
        # Your RL agent here
        action = agent.get_action(obs)
        obs, reward, done, info = env.step(action)
```

**Note**: RLGym uses RocketSim internally, you don't need to build .exe files!

---

## **Why Libraries (.lib) Instead of Executables (.exe)?**

### **Libraries are Better for:**
- ✅ Integration with other programs
- ✅ Use from Python (via RLGym)
- ✅ Reusable across multiple projects
- ✅ Smaller file size (shared code)

### **Executables are for:**
- Standalone applications
- Programs that run independently
- Direct user interaction

---

## **For Your RL Training:**

### **Recommended Setup** ⭐

```python
# install_rlgym.bat
pip install rlgym-sim

# Your training script
import rlgym_sim
import torch

# RLGym uses your RocketSim.lib automatically!
env = rlgym_sim.make(
    game_speed=100,  # Fast simulation
    spawn_opponents=True,
    team_size=1
)

# Train with PPO, SAC, etc.
# The GPU acceleration is automatic!
```

**This is THE standard way** to use RocketSim for RL training!

---

## **If You Really Need an .exe:**

### **Simple Test Program**

Create `test.cpp`:
```cpp
#include <iostream>
#include <windows.h>

// Link RocketSim at compile time
#pragma comment(lib, "RocketSim.lib")

#include "RocketSim.h"

int main() {
    std::cout << "RocketSim Test Program!" << std::endl;
    
#ifdef RS_CUDA_ENABLED
    if (RocketSim::IsCudaEnabled()) {
        std::cout << "CUDA: ENABLED ✓" << std::endl;
    } else {
        std::cout << "CUDA: Disabled (no GPU)" << std::endl;
    }
#else
    std::cout << "CUDA: Not compiled in" << std::endl;
#endif
    
    system("pause");
    return 0;
}
```

**Compile**:
```powershell
cl /EHsc /std:c++20 /I"C:/Users/PC/Desktop/base/RocketSim/src" ^
   test.cpp ^
   C:/Users/PC/Desktop/base/RocketSim/build/RocketSim.lib

# Result: test.exe ✅
```

---

## **Summary:**

| Method | Best For | Difficulty |
|--------|----------|------------|
| **Python + RLGym** | RL Training | ⭐ Easy |
| **CMake Project** | Custom C++ app | ⭐⭐ Medium |
| **Direct cl.exe** | Quick test | ⭐⭐⭐ Advanced |

**For RL training**: Just use Python + RLGym - it's what everyone uses! 🐍

**For custom C++ app**: Create CMakeLists.txt and link the library

**You don't need to build .exe files** - the library is meant to be used by other programs!

---

## **Next Steps:**

1. **For RL Training**: Install RLGym-sim and start training
2. **For Custom App**: Create CMakeLists.txt as shown above
3. **For Quick Test**: Use the cl.exe command

The **RocketSim.lib you built is complete and ready to use!** 🎉
