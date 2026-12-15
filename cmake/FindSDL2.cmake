# Prefer the active PSL1GHT/PS3DEV installation for PS3 cross-builds.
# Prebuilt PS3 portlibs can contain pkg-config metadata whose prefix records
# the CI staging directory used to build the SDK. Importing that metadata
# creates SDL2::SDL2 with non-existent absolute include/library paths on the
# developer's machine, so do not use pkg-config for this target.
set(_SDL2_PSL1GHT_CROSS OFF)
if(CMAKE_CROSSCOMPILING AND CMAKE_SYSTEM_NAME STREQUAL "Generic"
        AND (DEFINED ENV{PS3DEV} OR DEFINED ENV{PSL1GHT}))
    set(_SDL2_PSL1GHT_CROSS ON)
endif()

if(_SDL2_PSL1GHT_CROSS)
    set(_SDL2_PSL1GHT_ROOTS)
    if(DEFINED ENV{PS3DEV})
        list(APPEND _SDL2_PSL1GHT_ROOTS "$ENV{PS3DEV}/portlibs/ppu")
    endif()
    if(DEFINED ENV{PSL1GHT})
        list(APPEND _SDL2_PSL1GHT_ROOTS "$ENV{PSL1GHT}/portlibs/ppu")
    endif()
    list(REMOVE_DUPLICATES _SDL2_PSL1GHT_ROOTS)

    set(_SDL2_INCLUDE_HINTS)
    set(_SDL2_LIBRARY_HINTS)
    foreach(_root IN LISTS _SDL2_PSL1GHT_ROOTS)
        list(APPEND _SDL2_INCLUDE_HINTS "${_root}/include/SDL2" "${_root}/include")
        list(APPEND _SDL2_LIBRARY_HINTS "${_root}/lib")
    endforeach()

    find_path(SDL2_INCLUDE_DIR
        NAMES SDL.h
        HINTS ${_SDL2_INCLUDE_HINTS}
        NO_DEFAULT_PATH)
    find_library(SDL2_LIBRARY
        NAMES SDL2
        HINTS ${_SDL2_LIBRARY_HINTS}
        NO_DEFAULT_PATH)
    find_library(SDL2main_LIBRARY
        NAMES SDL2main
        HINTS ${_SDL2_LIBRARY_HINTS}
        NO_DEFAULT_PATH)
else()
    find_package(PkgConfig QUIET)
    if(PKG_CONFIG_FOUND)
        pkg_check_modules(SDL2 IMPORTED_TARGET "sdl2")
        if(TARGET PkgConfig::SDL2 AND NOT TARGET SDL2::SDL2)
            add_library(SDL2::SDL2 INTERFACE IMPORTED)
            set_property(TARGET SDL2::SDL2 PROPERTY INTERFACE_LINK_LIBRARIES PkgConfig::SDL2)
        endif()
    endif()

    find_library(SDL2main_LIBRARY SDL2main)
endif()

if(NOT SDL2_FOUND)
    if(NOT _SDL2_PSL1GHT_CROSS)
        find_path(SDL2_INCLUDE_DIR NAMES SDL.h PATH_SUFFIXES SDL2)
        find_library(SDL2_LIBRARY SDL2 SDL2d)
        find_library(SDL2main_LIBRARY SDL2main)
    endif()

    include(FindPackageHandleStandardArgs)
    find_package_handle_standard_args(SDL2
        REQUIRED_VARS SDL2_INCLUDE_DIR SDL2_LIBRARY
    )

    if(SDL2_FOUND AND NOT TARGET SDL2::SDL2)
        add_library(SDL2::SDL2 UNKNOWN IMPORTED)
        set_target_properties(SDL2::SDL2 PROPERTIES
            IMPORTED_LOCATION "${SDL2_LIBRARY}"
            INTERFACE_INCLUDE_DIRECTORIES "${SDL2_INCLUDE_DIR}"
        )
    endif()
endif()

if(SDL2_FOUND AND SDL2main_LIBRARY AND NOT TARGET SDL2::SDL2main)
    add_library(SDL2::SDL2main UNKNOWN IMPORTED)
    set_target_properties(SDL2::SDL2main PROPERTIES
        IMPORTED_LOCATION "${SDL2main_LIBRARY}"
        INTERFACE_LINK_LIBRARIES SDL2::SDL2
    )
endif()

unset(_SDL2_INCLUDE_HINTS)
unset(_SDL2_LIBRARY_HINTS)
unset(_SDL2_PSL1GHT_ROOTS)
unset(_SDL2_PSL1GHT_CROSS)
