set(_generated_dir "${CMAKE_BINARY_DIR}/bindings/bindings/Geode/source")
if(NOT IS_DIRECTORY "${_generated_dir}")
    message(FATAL_ERROR "Generated Geode bindings source directory not found: ${_generated_dir}")
endif()

file(GLOB _generated_sources "${_generated_dir}/*.cpp")
foreach(_source IN LISTS _generated_sources)
    file(READ "${_source}" _content)
    set(_changed FALSE)

    if(_source MATCHES "/DynamicObjectAction\\.cpp$" AND _content MATCHES "object->m_controlID")
        if(NOT _content MATCHES "Geode/binding/EffectGameObject\\.hpp")
            string(REPLACE "#include <Geode/Geode.hpp>"
                "#include <Geode/Geode.hpp>\n#include <Geode/binding/EffectGameObject.hpp>"
                _content "${_content}")
            set(_changed TRUE)
        endif()
    endif()

    if(_source MATCHES "/EditorUI\\.cpp$" AND _content MATCHES "LevelEditorLayer::get")
        if(NOT _content MATCHES "Geode/binding/LevelEditorLayer\\.hpp")
            string(REPLACE "#include <Geode/Geode.hpp>"
                "#include <Geode/Geode.hpp>\n#include <Geode/binding/LevelEditorLayer.hpp>"
                _content "${_content}")
            set(_changed TRUE)
        endif()
    endif()

    if(_changed)
        file(WRITE "${_source}" "${_content}")
        message(STATUS "AI-Level-Loader: patched generated ${_source}")
    endif()
endforeach()
