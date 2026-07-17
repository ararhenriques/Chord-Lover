#include "chord_synth_stream.hpp"

#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/godot.hpp>

namespace chord_lover::godot_adapter {

void initialize_chord_lover(godot::ModuleInitializationLevel level) {
    if (level != godot::MODULE_INITIALIZATION_LEVEL_SCENE) {
        return;
    }
    godot::ClassDB::register_class<ChordSynthPlayback>();
    godot::ClassDB::register_class<ChordSynthStream>();
}

void uninitialize_chord_lover(godot::ModuleInitializationLevel level) {
    if (level != godot::MODULE_INITIALIZATION_LEVEL_SCENE) {
        return;
    }
}

} // namespace chord_lover::godot_adapter

extern "C" {

GDExtensionBool GDE_EXPORT chord_lover_library_init(
    GDExtensionInterfaceGetProcAddress get_proc_address,
    GDExtensionClassLibraryPtr library,
    GDExtensionInitialization* initialization) {
    godot::GDExtensionBinding::InitObject init(get_proc_address, library, initialization);
    init.register_initializer(chord_lover::godot_adapter::initialize_chord_lover);
    init.register_terminator(chord_lover::godot_adapter::uninitialize_chord_lover);
    init.set_minimum_library_initialization_level(godot::MODULE_INITIALIZATION_LEVEL_SCENE);
    return init.init();
}

}

