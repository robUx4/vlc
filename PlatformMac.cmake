# -----------------------------------------------------------------------------
# modules/gui/macosx 
# -----------------------------------------------------------------------------

file(GLOB_RECURSE vlcmacosx_SOURCES CONFIGURE_DEPENDS
modules/gui/macosx/coreinteraction/*.m
modules/gui/macosx/extensions/*.m
modules/gui/macosx/imported/*.m
modules/gui/macosx/library/*.m
modules/gui/macosx/main/*.m
modules/gui/macosx/media-source/*.m
modules/gui/macosx/menus/*.m
modules/gui/macosx/os-integration/*.m
modules/gui/macosx/panels/*.m
modules/gui/macosx/playlist/*.m
modules/gui/macosx/preferences/*.m
modules/gui/macosx/views/*.m
modules/gui/macosx/windows/*.m
)

file(GLOB_RECURSE vlcmacosx_HEADERS CONFIGURE_DEPENDS
modules/gui/macosx/coreinteraction/*.h
modules/gui/macosx/extensions/*.h
modules/gui/macosx/imported/*.h
modules/gui/macosx/library/*.h
modules/gui/macosx/main/*.h
modules/gui/macosx/media-source/*.h
modules/gui/macosx/menus/*.h
modules/gui/macosx/os-integration/*.h
modules/gui/macosx/panels/*.h
modules/gui/macosx/playlist/*.h
modules/gui/macosx/preferences/*.h
modules/gui/macosx/views/*.h
modules/gui/macosx/windows/*.h
)

file(GLOB vlcmacosx_RESOURCES
modules/gui/macosx/Resources/noart.png
modules/gui/macosx/Resources/App-Icons/*
modules/gui/macosx/Resources/Button-Icons/*
modules/gui/macosx/Resources/File-Icons/*
modules/gui/macosx/Resources/Pref-Icons/*
modules/gui/macosx/Resources/browsewindow/*
modules/gui/macosx/Resources/librarywindow/*
modules/gui/macosx/Resources/mainwindow/*
modules/gui/macosx/Resources/sidebar-icons/*
modules/gui/macosx/Resources/vlc.scriptSuite
modules/gui/macosx/Resources/vlc.scriptTerminology
modules/gui/macosx/UI/*.xib
)

list(APPEND vlcmacosx_SOURCES
bin/darwinvlc.m
)

# Do not move the source_group line
source_group(TREE ${CMAKE_SOURCE_DIR} 
    FILES ${vlcmacosx_SOURCES} ${vlcmacosx_HEADERS} ${vlcmacosx_RESOURCES})

if(NOT BUILD_SHARED_LIBS)
    list(APPEND vlcmacosx_SOURCES static-module-list.c)
endif()

set_property(SOURCE modules/gui/macosx/main/macosx.m APPEND PROPERTY COMPILE_DEFINITIONS 
    MODULE_STRING="macosx"   # Must be double-quoted
    MODULE_NAME=gui_macosx)

set_source_files_properties(
    bin/darwinvlc.m
    PROPERTIES COMPILE_FLAGS -fno-objc-arc)

add_executable(vlcmacosx MACOSX_BUNDLE ${vlcmacosx_SOURCES} ${vlcmacosx_HEADERS} ${vlcmacosx_RESOURCES})
target_include_directories(vlcmacosx PRIVATE modules/gui/macosx)

set_target_properties(vlcmacosx PROPERTIES 
    OUTPUT_NAME VLC
    RESOURCE "${vlcmacosx_RESOURCES}"

    MACOSX_BUNDLE_INFO_PLIST ${CMAKE_CURRENT_SOURCE_DIR}/share/Info.plist.in
    MACOSX_BUNDLE_GUI_IDENTIFIER "${BUNLDE_IDENTIFIER_PREFIX}.vlc"
    MACOSX_BUNDLE_BUNDLE_VERSION "${VLC_VERSION_MAJOR}.${VLC_VERSION_MINOR}.${VLC_VERSION_REVISION}"
    MACOSX_BUNDLE_SHORT_VERSION_STRING "${VLC_VERSION_MAJOR}.${VLC_VERSION_MINOR}.${VLC_VERSION_REVISION}"
    MACOSX_BUNDLE_COPYRIGHT "Copyright (c) ${VLC_COPYRIGHT_YEARS} VLC authors and VideoLAN"
    
    XCODE_EMBED_FRAMEWORKS "vlccore;vlcmodules;libvlc"
    XCODE_EMBED_FRAMEWORKS_CODE_SIGN_ON_COPY TRUE
    XCODE_ATTRIBUTE_PRODUCT_NAME VLC
    XCODE_ATTRIBUTE_PRODUCT_BUNDLE_IDENTIFIER "${BUNLDE_IDENTIFIER_PREFIX}.vlc"  # Must match Info.plist and MACOSX_BUNDLE_GUI_IDENTIFIER
    XCODE_ATTRIBUTE_LD_RUNPATH_SEARCH_PATHS "@executable_path/../Frameworks"
    XCODE_ATTRIBUTE_ARCHS "\$(inherited)"
    XCODE_ATTRIBUTE_ONLY_ACTIVE_ARCH "\$(inherited)"
    
    # XCODE_ATTRIBUTE_CODE_SIGN_IDENTITY "iPhone Developer"
    # XCODE_ATTRIBUTE_DEBUG_INFORMATION_FORMAT "dwarf-with-dsym"
    # XCODE_ATTRIBUTE_GCC_PRECOMPILE_PREFIX_HEADER YES
    # XCODE_ATTRIBUTE_GCC_PREFIX_HEADER ${CMAKE_CURRENT_LIST_DIR}/NavApp3_Prefix.pch
    # XCODE_ATTRIBUTE_INFOPLIST_PREPROCESS YES
)

if(NOT BUILD_SHARED_LIBS)
    target_link_options(vlcmacosx PRIVATE -Wl,-all_load)
endif()

target_link_libraries(vlcmacosx
    "-framework ApplicationServices"
    "-framework IOKit"
    "-framework OpenGL"
    "-framework AppKit"
    "-framework MediaPlayer"
    "-framework ScriptingBridge"
    "-framework SystemConfiguration"
    "-framework WebKit"
    libvlc
)
