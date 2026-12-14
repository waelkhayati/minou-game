#include "genesis_probe.hpp"

#include <cstdint>
#include <godot_cpp/core/class_db.hpp>

namespace godot {

void GenesisProbe::_bind_methods() {
    ClassDB::bind_method(
        D_METHOD("deterministic_value", "seed", "sample_index"),
        &GenesisProbe::deterministic_value
    );
}

int64_t GenesisProbe::deterministic_value(int64_t seed, int64_t sample_index) const {
    uint32_t value = static_cast<uint32_t>(seed)
        + 0x9E3779B9U * (static_cast<uint32_t>(sample_index) + 1U);
    value ^= value >> 16;
    value *= 0x7FEB352DU;
    value ^= value >> 15;
    value *= 0x846CA68BU;
    value ^= value >> 16;
    return static_cast<int64_t>(value);
}

}