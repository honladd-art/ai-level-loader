# Applied after each project() call. The Geode bindings target forces unity builds on,
# but its generated source files are not unity-safe on Android/Clang.
function(_ai_level_loader_disable_bindings_unity)
    if(TARGET GeodeBindings)
        set_property(TARGET GeodeBindings PROPERTY UNITY_BUILD OFF)
    endif()
endfunction()

cmake_language(DEFER DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}" CALL _ai_level_loader_disable_bindings_unity)
