#include "swap_profile.hpp"

#include <SDL2/SDL.h>
#include <algorithm>
#include <chrono>

namespace {
PscSwapProfile swapProfile;
}

extern "C" void __real_SDL_GL_SwapWindow(SDL_Window* window);

extern "C" void __wrap_SDL_GL_SwapWindow(SDL_Window* window) {
    const auto start = std::chrono::steady_clock::now();
    __real_SDL_GL_SwapWindow(window);
    const auto elapsed = std::chrono::duration_cast<std::chrono::microseconds>(
        std::chrono::steady_clock::now() - start).count();
    const auto duration = static_cast<uint64_t>(std::max<int64_t>(0, elapsed));
    ++swapProfile.count;
    swapProfile.totalUs += duration;
    swapProfile.maxUs = std::max(swapProfile.maxUs, duration);
}

PscSwapProfile pscTakeSwapProfile() {
    const auto snapshot = swapProfile;
    swapProfile = {};
    return snapshot;
}
