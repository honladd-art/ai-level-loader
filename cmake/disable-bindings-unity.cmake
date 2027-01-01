# Disable unity builds for generated bindings on Android/Clang.
function(_ai_level_loader_configure_bindings)
    if(TARGET GeodeBindings)
        set_property(TARGET GeodeBindings PROPERTY UNITY_BUILD OFF)
        add_custom_command(TARGET GeodeBindings PRE_BUILD
            COMMAND "${CMAKE_COMMAND}" -P "${CMAKE_CURRENT_LIST_DIR}/patch-generated-bindings.cmake"
            COMMENT "Patching generated Geode binding includes"
            VERBATIM
        )
    endif()
endfunction()

cmake_language(DEFER DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}" CALL _ai_level_loader_configure_bindings)
