# Disable unity builds and patch generated Geode bindings before compilation.
function(_ai_level_loader_configure_bindings)
    if(TARGET GeodeBindings)
        set_property(TARGET GeodeBindings PROPERTY UNITY_BUILD OFF)

        # A custom target can be depended on across directory scopes, unlike
        # add_custom_command(TARGET ...), which must be declared in the target's
        # own CMake directory.
        add_custom_target(ai_level_loader_patch_generated_bindings
            COMMAND "${CMAKE_COMMAND}" -P "${CMAKE_CURRENT_FUNCTION_LIST_DIR}/patch-generated-bindings.cmake"
            COMMENT "Patching generated Geode binding includes"
            VERBATIM
        )
        add_dependencies(GeodeBindings ai_level_loader_patch_generated_bindings)
    else()
        message(FATAL_ERROR "AI-Level-Loader: GeodeBindings target was not available after Geode SDK configuration")
    endif()
endfunction()

cmake_language(DEFER DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}" CALL _ai_level_loader_configure_bindings)
