# -----------------------------------------------------------------------------
# lib ==> libvlc
# -----------------------------------------------------------------------------

set(libvlc_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/audio.c
    ${CMAKE_CURRENT_SOURCE_DIR}/core.c
    ${CMAKE_CURRENT_SOURCE_DIR}/dialog.c
    ${CMAKE_CURRENT_SOURCE_DIR}/error.c
    ${CMAKE_CURRENT_SOURCE_DIR}/event.c
    ${CMAKE_CURRENT_SOURCE_DIR}/log.c
    ${CMAKE_CURRENT_SOURCE_DIR}/media.c
    ${CMAKE_CURRENT_SOURCE_DIR}/media_discoverer.c
    ${CMAKE_CURRENT_SOURCE_DIR}/media_list.c
    ${CMAKE_CURRENT_SOURCE_DIR}/media_list_player.c
    ${CMAKE_CURRENT_SOURCE_DIR}/media_player.c
    ${CMAKE_CURRENT_SOURCE_DIR}/media_track.c
    ${CMAKE_CURRENT_SOURCE_DIR}/picture.c
    ${CMAKE_CURRENT_SOURCE_DIR}/renderer_discoverer.c
    ${CMAKE_CURRENT_SOURCE_DIR}/video.c
)
set(libvlc_PRIVATE_HEADERS
    ${CMAKE_CURRENT_SOURCE_DIR}/libvlc_internal.h
    ${CMAKE_CURRENT_SOURCE_DIR}/media_internal.h
    ${CMAKE_CURRENT_SOURCE_DIR}/media_list_internal.h
    ${CMAKE_CURRENT_SOURCE_DIR}/media_list_path.h
    ${CMAKE_CURRENT_SOURCE_DIR}/media_player_internal.h
    ${CMAKE_CURRENT_SOURCE_DIR}/picture_internal.h
    ${CMAKE_CURRENT_SOURCE_DIR}/renderer_discoverer_internal.h
)

source_group(TREE ${CMAKE_CURRENT_SOURCE_DIR}
    FILES ${libvlc_SOURCES} ${libvlc_PRIVATE_HEADERS})

add_library(libvlc
    ${libvlc_SOURCES}
    ${libvlc_PRIVATE_HEADERS}
    ${PUBLIC_HEADERS}
    ${pluginsinclude_PUBLIC_HEADERS}
    ${DERIVED_SOURCES_DIR}/revision.c
)

if(XCODE)
    # Needed for Xcode multi-platform builds
    list(APPEND libvlc_PRIVATE_LIBRARIES -lvlccompat)
else()
    list(APPEND libvlc_PRIVATE_LIBRARIES VLC::vlccompat)
endif()

target_include_directories(libvlc PRIVATE lib)
if(NOT HAVE_STDBIT_H)
    target_include_directories(libvlc PRIVATE ../compat/stdbit)
endif()
if(NOT HAVE_STDCKDINT_H)
    target_include_directories(libvlc PRIVATE ../compat/stdckdint)
endif()
target_compile_definitions(libvlc PRIVATE HAVE_CONFIG_H)
if(APPLE)
    target_compile_definitions(libvlc PRIVATE _INTL_REDIRECT_MACROS)
endif()

set(libvlc_PUBLIC_LIBRARIES VLC::vlcmodules)
target_link_libraries(libvlc PUBLIC ${libvlc_PUBLIC_LIBRARIES}
                             PRIVATE ${libvlc_PRIVATE_LIBRARIES})

set_target_properties(libvlc PROPERTIES
    PREFIX ""
    PUBLIC_HEADER "${PUBLIC_HEADERS}"
    SOVERSION ${LIBVLC_ABI_MAJOR}.${LIBVLC_ABI_MINOR}.${LIBVLC_ABI_MICRO}
    VERSION ${VLC_VERSION}
    XCODE_ATTRIBUTE_ARCHS "\$(inherited)"
    XCODE_ATTRIBUTE_ONLY_ACTIVE_ARCH "\$(inherited)"
    XCODE_ATTRIBUTE_PRODUCT_BUNDLE_IDENTIFIER "${BUNLDE_IDENTIFIER_PREFIX}.libvlc"
    XCODE_ATTRIBUTE_PRODUCT_NAME "vlc"
    XCODE_ATTRIBUTE_SUPPORTED_PLATFORMS "iphoneos iphonesimulator macosx appletvos appletvsimulator"
    XCODE_ATTRIBUTE_SUPPORTS_MACCATALYST YES
)

if(APPLE AND BUILD_SHARED_LIBS)
    set_target_properties(libvlc PROPERTIES
        FRAMEWORK TRUE
        FRAMEWORK_VERSION A
        MACOSX_FRAMEWORK_BUNDLE_VERSION ${VLC_VERSION}
        MACOSX_FRAMEWORK_IDENTIFIER "${BUNLDE_IDENTIFIER_PREFIX}.libvlc"
        MACOSX_FRAMEWORK_SHORT_VERSION_STRING ${VLC_VERSION}
        OUTPUT_NAME vlc
    )
endif()

# Remove no install headers
list(REMOVE_ITEM pluginsinclude_PUBLIC_HEADERS ${noinst_HEADERS})

foreach(header IN LISTS pluginsinclude_PUBLIC_HEADERS)
    set_property(SOURCE ${header}
    PROPERTY MACOSX_PACKAGE_LOCATION Headers/plugins
    )
endforeach()

add_library(VLC::libvlc ALIAS libvlc)
