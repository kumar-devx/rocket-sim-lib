#ifdef RS_CUDA_ENABLED

#include "CudaEngine.h"
#include <iostream>

RS_NS_START

CudaEngine::CudaEngine() : enabled_(false), stream_(0) {
}

CudaEngine::~CudaEngine() {
    if (stream_) {
        cudaStreamDestroy(stream_);
    }
}

bool CudaEngine::Initialize() {
    if (!CudaMemoryManager::IsCudaAvailable()) {
        std::cerr << "CUDA not available, falling back to CPU mode" << std::endl;
        enabled_ = false;
        return false;
    }
    
    std::cout << "Initializing CUDA for RocketSim..." << std::endl;
    CudaMemoryManager::PrintDeviceInfo();
    
    // Create CUDA stream for async operations
    CUDA_CHECK(cudaStreamCreate(&stream_));
    
    enabled_ = true;
    std::cout << "CUDA initialized successfully!" << std::endl;
    return true;
}

void CudaEngine::UpdateArena(
    GpuBallState* ball,
    GpuCarState* cars, int numCars,
    float deltaTime
) {
    if (!enabled_) return;
    
    // Update ball physics
    if (ball) {
        LaunchBallPhysicsKernel(ball, 1, deltaTime, stream_);
    }
    
    // Update car physics (includes boost, jump, air control)
    if (cars && numCars > 0) {
        LaunchCarPhysicsKernel(cars, numCars, deltaTime, stream_);
        
        // Update ground detection
        LaunchCarGroundDetectionKernel(cars, numCars, stream_);
    }
    
    // Collision detection
    if (ball) {
        LaunchBallFloorCollisionKernel(ball, 1, stream_);
        
        if (cars && numCars > 0) {
            LaunchBallCarCollisionKernel(ball, cars, 1, numCars, stream_);
        }
    }
}

void CudaEngine::UpdateArenaBatch(
    GpuBallState* balls,
    GpuCarState* cars,
    int* carCounts,
    int numArenas,
    float deltaTime
) {
    if (!enabled_) return;
    
    // Update all balls in parallel
    LaunchBallPhysicsKernel(balls, numArenas, deltaTime, stream_);
    
    // Calculate total number of cars across all arenas
    int totalCars = 0;
    for (int i = 0; i < numArenas; i++) {
        totalCars += carCounts[i];
    }
    
    if (totalCars > 0) {
        // Update all cars in parallel
        LaunchCarPhysicsKernel(cars, totalCars, deltaTime, stream_);
        LaunchCarGroundDetectionKernel(cars, totalCars, stream_);
    }
    
    // Collision detection
    LaunchBallFloorCollisionKernel(balls, numArenas, stream_);
    
    // Ball-car collisions (more complex in batch mode)
    // For now, skip in batch mode - will implement spatial hashing later
    
    // THIS IS WHERE THE MAGIC HAPPENS!
    // Instead of simulating arenas sequentially on CPU,
    // we simulate ALL of them in parallel on GPU!
}

void CudaEngine::Synchronize() {
    if (enabled_) {
        CUDA_CHECK(cudaStreamSynchronize(stream_));
    }
}

RS_NS_END

#endif // RS_CUDA_ENABLED
