#pragma once

#include <godot_cpp/classes/ref_counted.hpp>

namespace godot {

class GenesisProbe : public RefCounted {
    GDCLASS(GenesisProbe, RefCounted)

protected:
    static void _bind_methods();

public:
    int64_t deterministic_value(int64_t seed, int64_t sample_index) const;
};

}