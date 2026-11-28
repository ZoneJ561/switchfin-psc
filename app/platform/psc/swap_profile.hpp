#pragma once

#include <cstdint>

struct PscSwapProfile {
    uint64_t count = 0;
    uint64_t totalUs = 0;
    uint64_t maxUs = 0;
};

PscSwapProfile pscTakeSwapProfile();
