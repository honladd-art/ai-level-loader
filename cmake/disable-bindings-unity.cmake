# Geode's generated bindings are not unity-safe on Android/Clang.
# Also make DynamicObjectAction.cpp include the complete EffectGameObject type:
# that implementation dereferences members, while Geode.hpp only forward-declares it.
function(_ai_level_loader_patch_bindings)
    if(NOT TARGET GeodeBindings)
        return()
    endif()

    set_property(TARGET GeodeBindings PROPERTY UNITY_BUILD OFF)
    get_target_property(_ai_level_loader_binding_sources GeodeBindings SOURCES)

    foreach(_source IN LISTS _ai_level_loader_binding_sources)
        if(_source MATCHES "(^|/)DynamicObjectAction\\.cpp$")
            if(NOT IS_ABSOLUTE "${_source}")
                get_filename_component(_source "${_source}" ABSOLUTE BASE_DIR "${CMAKE_CURRENT_SOURCE_DIR}")
            endif()

            if(EXISTS "${_source}")
                file(READ "${_source}" _source_content)
                if(NOT _source_content MATCHES "Geode/binding/EffectGameObject\\.hpp")
                    string(REPLACE
                        "#include <Geode/Geode.hpp>"
                        "#include <Geode/Geode.hpp>\n#include <Geode/binding/EffectGameObject.hpp>"
                        _source_content "${_source_content}")
                    file(WRITE "${_source}" "${_source_content}")
                    message(STATUS "AI-Level-Loader: patched DynamicObjectAction.cpp include")
                endif()
            endif()
        endif()
    endforeach()
endfunction()

cmake_language(DEFER DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}" CALL _ai_level_loader_patch_bindings)
