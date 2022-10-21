cmake_minimum_required(VERSION 3.24)

set(VLC_VERSION_MAJOR    4)
set(VLC_VERSION_MINOR    0)
set(VLC_VERSION_REVISION 0)
set(VLC_VERSION_EXTRA    0)
set(VLC_VERSION_SUFFIX   dev)

set(VLC_COPYRIGHT_YEARS "1996-2024" CACHE STRING "")
set(VLC_VERSION "${VLC_VERSION_MAJOR}.${VLC_VERSION_MINOR}.${VLC_VERSION_REVISION}")
set(PACKAGE_VERSION "${VLC_VERSION_MAJOR}.${VLC_VERSION_MINOR}.${VLC_VERSION_REVISION}-${VLC_VERSION_SUFFIX}")

set(BUNLDE_IDENTIFIER_PREFIX "org.videolan"
    CACHE STRING "Prefix used for the Xcode build setting PRODUCT_BUNDLE_IDENTIFIER, and Info.plist CFBundleIdentifier")
set(VLC_MACOSX_DEPLOYMENT_TARGET   10.11 CACHE STRING "")
set(VLC_IPHONEOS_DEPLOYMENT_TARGET 9.0   CACHE STRING "")
set(VLC_TVOS_DEPLOYMENT_TARGET     10.2  CACHE STRING "")

project(VLCcmake
    VERSION ${VLC_VERSION}
    LANGUAGES C CXX OBJC OBJCXX ASM)

set(CMAKE_C_STANDARD 17)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS ON)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

set_property(GLOBAL PROPERTY USE_FOLDERS ON)
set(CMAKE_BUILD_WITH_INSTALL_RPATH ON)
set(DERIVED_SOURCES_DIR ${CMAKE_BINARY_DIR}/DerivedSources)
file(MAKE_DIRECTORY ${DERIVED_SOURCES_DIR})

# -----------------------------------------------------------------------------
# Determine the target processor
# -----------------------------------------------------------------------------

string(TOLOWER ${CMAKE_SYSTEM_PROCESSOR} LOWERCASE_CMAKE_SYSTEM_PROCESSOR)
if (LOWERCASE_CMAKE_SYSTEM_PROCESSOR MATCHES "(^aarch64|^arm64|^cortex-?[am][2-7][2-8])")
    set(VLC_CPU_ARM64 1)
elseif (LOWERCASE_CMAKE_SYSTEM_PROCESSOR MATCHES "(^arm|^cortex)")
    set(VLC_CPU_ARM 1)
elseif (LOWERCASE_CMAKE_SYSTEM_PROCESSOR MATCHES "(x64|x86_64|amd64)")
    # FORCE_32BIT is set in the build script when --32-bit is passed
    # on a Linux/intel 64bit host. This allows us to produce 32bit
    # binaries without setting the build up as a crosscompilation,
    # which is the only way to modify CMAKE_SYSTEM_PROCESSOR.
    if (FORCE_32BIT)
        set(VLC_CPU_X86 1)
    else ()
        set(VLC_CPU_X86_64 1)
    endif ()
elseif (LOWERCASE_CMAKE_SYSTEM_PROCESSOR MATCHES "(i[3-6]86|x86)")
    set(VLC_CPU_X86 1)
elseif (LOWERCASE_CMAKE_SYSTEM_PROCESSOR MATCHES "^riscv64")
    set(VLC_CPU_RISCV64 1)
else ()
    set(VLC_CPU_UNKNOWN 1)
endif ()

if(APPLE AND VLC_CPU_ARM64)
    set(HAVE_ARM64_SVE 1)
endif()

# -----------------------------------------------------------------------------
# Global User Options
# -----------------------------------------------------------------------------

option(BUILD_SHARED_LIBS "Build shared libraries" ON)
set(VLC_CONTRIB_PREFIX_PATH ${CMAKE_CURRENT_SOURCE_DIR}/contrib/contrib-cmake-install CACHE STRING "VLC Contrib Install Prefix Path")

# -----------------------------------------------------------------------------
# Generated Xcode Project Build Settings for All Targets
# -----------------------------------------------------------------------------

set(CMAKE_XCODE_ATTRIBUTE_SDKROOT macosx)
set(CMAKE_XCODE_ATTRIBUTE_ONLY_ACTIVE_ARCH YES)
set(CMAKE_XCODE_ATTRIBUTE_ARCHS "\$(ARCHS_STANDARD)")
#set(CMAKE_XCODE_ATTRIBUTE_ARCHS "\$(ARCHS_STANDARD_32_64_BIT)")

# Should match Info.plist LSMinimumSystemVersion
# Or Xcode will use MACOSX_DEPLOYMENT_TARGET
set(CMAKE_XCODE_ATTRIBUTE_MACOSX_DEPLOYMENT_TARGET ${VLC_MACOSX_DEPLOYMENT_TARGET})
set(CMAKE_XCODE_ATTRIBUTE_IPHONEOS_DEPLOYMENT_TARGET ${VLC_IPHONEOS_DEPLOYMENT_TARGET})
set(CMAKE_XCODE_ATTRIBUTE_TVOS_DEPLOYMENT_TARGET ${VLC_TVOS_DEPLOYMENT_TARGET})
set(CMAKE_XCODE_ATTRIBUTE_CLANG_ENABLE_OBJC_ARC YES)
set(CMAKE_XCODE_ATTRIBUTE_GCC_WARN_64_TO_32_BIT_CONVERSION NO)

# -----------------------------------------------------------------------------
# Set Global Compiler Flags and Definitions
# -----------------------------------------------------------------------------

if(APPLE AND NOT XCODE)
    # Use CMAKE_OSX_DEPLOYMENT_TARGET instead of compiler flag
    #add_compile_options(-mmacosx-version-min=${MACOSX_DEPLOYMENT_TARGET})
    add_compile_options(-fobjc-arc)
endif()

add_compile_definitions(
    HAVE_CONFIG_H
    _INTL_REDIRECT_MACROS
)

# -----------------------------------------------------------------------------
# VLC specifc definitions
# -----------------------------------------------------------------------------

## Only needed by vlccore in src/
set(PREFIX "")
if(UNIX AND NOT APPLE)
    set(PREFIX "/usr/local")
endif()

set(SYSDATADIR "${PREFIX}/share")
set(LIBDIR "${PREFIX}/lib")
set(LIBEXECDIR "${PREFIX}/libexec")
set(LOCALEDIR "${PREFIX}/share/locale")
set(PKGDATADIR "${PREFIX}/share/vlc")
set(PKGLIBDIR "${PREFIX}/lib/vlc")
set(PKGLIBEXECDIR "${PREFIX}/libexec/vlc")

include(CheckIncludeFile)

# -----------------------------------------------------------------------------
# config.h file
# -----------------------------------------------------------------------------

if(APPLE)
    configure_file(
        ${CMAKE_CURRENT_SOURCE_DIR}/apple-config.h.in
        ${DERIVED_SOURCES_DIR}/config.h
    )
endif()

# -----------------------------------------------------------------------------
# include
# -----------------------------------------------------------------------------

# from src/Makefile.am
set(noinst_HEADERS
${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_codecs.h
${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_extensions.h
${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_fixups.h
${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_intf_strings.h
${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_iso_lang.h
${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_pgpkey.h
${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_update.h
)

file(GLOB pluginsinclude_PUBLIC_HEADERS CONFIGURE_DEPENDS include/*.h)
file(GLOB PUBLIC_HEADERS CONFIGURE_DEPENDS include/vlc/*.h)

source_group(TREE ${CMAKE_CURRENT_SOURCE_DIR}/include
    PREFIX include
    FILES  ${pluginsinclude_PUBLIC_HEADERS} ${PUBLIC_HEADERS}
)

add_library(libvlc_interface INTERFACE ${pluginsinclude_PUBLIC_HEADERS} ${PUBLIC_HEADERS})

# -----------------------------------------------------------------------------
# compat ==> libcompat.a
# -----------------------------------------------------------------------------

set(compat_SOURCES
compat/dummy.c
)

if(APPLE)
    list(APPEND compat_SOURCES
    compat/aligned_alloc.c
    compat/clock_getres.c
    compat/clock_gettime.c
    compat/clock_nanosleep.c
    compat/memrchr.c
    compat/sincos.c
    compat/strverscmp.c
    compat/tdestroy.c
    compat/timespec_get.c
    )
endif()

source_group(TREE ${CMAKE_CURRENT_SOURCE_DIR}/compat FILES ${compat_SOURCES})

CHECK_INCLUDE_FILE(stdbit.h HAVE_STDBIT_H)
CHECK_INCLUDE_FILE(stdckdint.h HAVE_STDCKDINT_H)

# Static lib only
add_library(vlccompat STATIC ${compat_SOURCES})
target_include_directories(vlccompat PUBLIC ${DERIVED_SOURCES_DIR} include)
if(NOT HAVE_STDBIT_H)
    target_include_directories(vlccompat PUBLIC compat/stdbit)
endif()
if(NOT HAVE_STDCKDINT_H)
    target_include_directories(vlccompat PUBLIC compat/stdckdint)
endif()

set_target_properties(vlccompat PROPERTIES
    VERSION ${VLC_VERSION}
    XCODE_ATTRIBUTE_ARCHS "\$(inherited)"
    XCODE_ATTRIBUTE_ONLY_ACTIVE_ARCH "\$(inherited)"
    XCODE_ATTRIBUTE_SUPPORTED_PLATFORMS "iphoneos iphonesimulator macosx appletvos appletvsimulator"
    XCODE_ATTRIBUTE_SUPPORTS_MACCATALYST YES
)

add_library(VLC::vlccompat ALIAS vlccompat)

# -----------------------------------------------------------------------------
# src ==> vlccore
# -----------------------------------------------------------------------------

# Generate `vlc_about.h`
add_custom_command(
    OUTPUT ${DERIVED_SOURCES_DIR}/vlc_about.h
    WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
    COMMAND ./gen_vlc_about.sh ${DERIVED_SOURCES_DIR}/vlc_about.h
    VERBATIM
)
add_custom_target(gen_vlc_about_h DEPENDS ${DERIVED_SOURCES_DIR}/vlc_about.h)

# Generate `fourcc_tables.h`
add_executable(fourcc_gen src/misc/fourcc_gen.c src/misc/fourcc_list.h include/vlc_fourcc.h)
target_include_directories(fourcc_gen PRIVATE src)
add_custom_command(
    OUTPUT ${DERIVED_SOURCES_DIR}/fourcc_tables.h
    COMMAND fourcc_gen > ${DERIVED_SOURCES_DIR}/fourcc_tables.h
    DEPENDS fourcc_gen
)
add_custom_target(fourcc_tables_h DEPENDS ${DERIVED_SOURCES_DIR}/fourcc_tables.h)

file(GLOB vlccore_PRIVATE_HEADERS CONFIGURE_DEPENDS
src/*.h
src/audio_output/*.h
src/clock/*.h
src/config/*.h
src/extras/*.h
src/input/*.h
src/interface/*.h
src/media_source/*.h
src/misc/*.h
src/modules/*.h
src/network/*.h
src/player/*.h
src/playlist/*.h
src/preparser/*.h
src/stream_output/*.h
src/text/*.h
src/video_output/*.h
)

file(GLOB vlccore_SOURCES CONFIGURE_DEPENDS
src/*.c
src/audio_output/*.c
src/clock/*.c
src/config/*.c
src/extras/*.c
src/input/*.c
src/interface/*.c
src/media_source/*.c
src/misc/*.c
src/modules/*.c
src/network/*.c
src/player/*.c
src/playlist/*.c
src/preparser/*.c
src/stream_output/*.c
src/text/*.c
src/video_output/*.c
)

# Remove source code files that have a `main()`
list(REMOVE_ITEM vlccore_SOURCES
${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/test.c
${CMAKE_CURRENT_SOURCE_DIR}/src/media_source/test.c
${CMAKE_CURRENT_SOURCE_DIR}/src/misc/fourcc_gen.c
)

if(APPLE)
    list(REMOVE_ITEM vlccore_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/update.c         # Needs gcrypt.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/update_crypto.c  # Needs gcrypt.h
    )

    list(APPEND vlccore_SOURCES
    src/darwin/dirs.m
    src/darwin/error.c
    src/darwin/netconf.m
    src/darwin/specific.c
    src/darwin/thread.c

    src/posix/filesystem.c
    src/posix/plugin.c
    src/posix/rand.c
    src/posix/sort.c
    src/posix/thread.c
    src/posix/timer.c
    src/posix/wait.c
    )
endif()

source_group(TREE ${CMAKE_CURRENT_SOURCE_DIR}/src
    FILES ${vlccore_SOURCES} ${vlccore_PRIVATE_HEADERS})

add_library(vlccore
    ${vlccore_SOURCES}
    ${vlccore_PRIVATE_HEADERS}
    ${DERIVED_SOURCES_DIR}/fourcc_tables.h
)

add_dependencies(vlccore
    fourcc_tables_h
    gen_vlc_about_h
)
list(APPEND pluginsinclude_PUBLIC_HEADERS ${DERIVED_SOURCES_DIR}/vlc_about.h)

target_include_directories(vlccore
    PRIVATE src
    PUBLIC  ${DERIVED_SOURCES_DIR} include
)

target_compile_definitions(vlccore PRIVATE
    MODULE_STRING="core"
    SYSDATADIR="${SYSDATADIR}"
    LIBDIR="${LIBDIR}"
    LIBEXECDIR="${LIBEXECDIR}"
    LOCALEDIR="${LOCALEDIR}"
    PKGDATADIR="${PKGDATADIR}"
    PKGLIBDIR="${PKGLIBDIR}"
    PKGLIBEXECDIR="${PKGLIBEXECDIR}"
)

set(vlccore_PUBLIC_LIBRARIES
    -liconv
)

if(XCODE)
    # Needed for Xcode multi-platform builds
    list(APPEND vlccore_PRIVATE_LIBRARIES -lvlccompat)
else()
    list(APPEND vlccore_PRIVATE_LIBRARIES VLC::vlccompat)
endif()

if(APPLE)
    list(APPEND vlccore_PUBLIC_LIBRARIES
    "-framework CoreFoundation"
    "-framework CoreServices"
    "-framework Foundation"
    )
endif()

target_link_options(vlccore PRIVATE -Wl,-U -Wl,_vlc_static_modules)
target_link_libraries(vlccore
    PRIVATE ${vlccore_PRIVATE_LIBRARIES}
    PUBLIC  ${vlccore_PUBLIC_LIBRARIES}
)

set_target_properties(vlccore PROPERTIES
    VERSION ${VLC_VERSION}
    MACOSX_FRAMEWORK_IDENTIFIER "${BUNLDE_IDENTIFIER_PREFIX}.vlccore"
    XCODE_ATTRIBUTE_ARCHS "\$(inherited)"
    XCODE_ATTRIBUTE_ONLY_ACTIVE_ARCH "\$(inherited)"
    XCODE_ATTRIBUTE_PRODUCT_BUNDLE_IDENTIFIER "${BUNLDE_IDENTIFIER_PREFIX}.vlccore"
    XCODE_ATTRIBUTE_SUPPORTED_PLATFORMS "iphoneos iphonesimulator macosx appletvos appletvsimulator"
    XCODE_ATTRIBUTE_SUPPORTS_MACCATALYST YES
)

if(BUILD_SHARED_LIBS)
    set_target_properties(vlccore PROPERTIES
        FRAMEWORK TRUE
        FRAMEWORK_VERSION A
        MACOSX_FRAMEWORK_BUNDLE_VERSION ${VLC_VERSION}
        MACOSX_FRAMEWORK_SHORT_VERSION_STRING ${VLC_VERSION}
    )
endif()

add_library(VLC::vlccore ALIAS vlccore)

# -----------------------------------------------------------------------------
# modules
# -----------------------------------------------------------------------------

if (CMAKE_HOST_SYSTEM_NAME MATCHES "Darwin")
    execute_process(
        COMMAND brew --prefix bison
        RESULT_VARIABLE BREW_BISON
        OUTPUT_VARIABLE BREW_BISON_PREFIX
        OUTPUT_STRIP_TRAILING_WHITESPACE
    )
    if (BREW_BISON EQUAL 0 AND EXISTS "${BREW_BISON_PREFIX}")
        message(STATUS "Found Bison keg installed by Homebrew at ${BREW_BISON_PREFIX}")
        set(BISON_EXECUTABLE "${BREW_BISON_PREFIX}/bin/bison" CACHE PATH "Bison executable")
    endif()

    execute_process(
        COMMAND brew --prefix flex
        RESULT_VARIABLE BREW_FLEX
        OUTPUT_VARIABLE BREW_FLEX_PREFIX
        OUTPUT_STRIP_TRAILING_WHITESPACE
    )
    if (BREW_FLEX EQUAL 0 AND EXISTS "${BREW_FLEX_PREFIX}")
        message(STATUS "Found Flex keg installed by Homebrew at ${BREW_FLEX_PREFIX}")
        set(FLEX_EXECUTABLE "${BREW_FLEX_PREFIX}/bin/flex" CACHE PATH "Flex executable")
    endif()
endif()

find_package(BISON 3.0 REQUIRED)
find_package(FLEX REQUIRED)

BISON_TARGET(CSSGrammar modules/codec/webvtt/CSSGrammar.y
    ${DERIVED_SOURCES_DIR}/CSSGrammar.c
    DEFINES_FILE ${DERIVED_SOURCES_DIR}/CSSGrammar.h
    COMPILE_FLAGS "-y -d -Wno-yacc"
)
FLEX_TARGET(CSSLexer modules/codec/webvtt/CSSLexer.l ${DERIVED_SOURCES_DIR}/CSSLexer.c)
ADD_FLEX_BISON_DEPENDENCY(CSSLexer CSSGrammar)

BISON_TARGET(JSONGrammar modules/demux/json/grammar.y
    ${DERIVED_SOURCES_DIR}/grammar.c
    DEFINES_FILE ${DERIVED_SOURCES_DIR}/grammar.h
    COMPILE_FLAGS "-y -d -Wno-yacc"
)
FLEX_TARGET(JSONLexer modules/demux/json/lexicon.l ${DERIVED_SOURCES_DIR}/lexicon.c)
ADD_FLEX_BISON_DEPENDENCY(JSONLexer JSONGrammar)

set(vlcmodules_PRIVATE_HEADERS
modules/access/rtp/fmtp.h
modules/access/rtp/rtp.h
modules/access/rtp/sdp.h
modules/access/rtp/srtp.h
modules/access/rtp/vlc_dtls.h

modules/codec/arib/substext.h
modules/codec/atsc_a65.h
modules/codec/avcodec/avcodec.h
modules/codec/avcodec/avcommon.h
modules/codec/avcodec/avcommon_compat.h
modules/codec/avcodec/chroma.h
modules/codec/avcodec/directx_va.h
modules/codec/avcodec/va.h
modules/codec/avcodec/va_surface.h
modules/codec/cc.h
modules/codec/cea708.h
modules/codec/dmo/dmo.h
modules/codec/hxxx_helper.h
modules/codec/scte18.h
modules/codec/spudec/spudec.h
modules/codec/substext.h
modules/codec/ttml/imageupdater.h
modules/codec/ttml/ttml.h
modules/codec/ttml/ttmlpes.h
modules/codec/vt_utils.h
modules/codec/webvtt/css_bridge.h
modules/codec/webvtt/css_parser.h
modules/codec/webvtt/css_style.h
modules/codec/webvtt/helpers.h
modules/codec/webvtt/webvtt.h

modules/keystore/list_util.h
modules/spu/common.h
modules/spu/dynamicoverlay/dynamicoverlay.h
modules/spu/mosaic.h

modules/video_chroma/copy.h
modules/video_chroma/i420_rgb.h
modules/video_chroma/i420_rgb_c.h
modules/video_chroma/i420_rgb_sse2.h
modules/video_chroma/i420_yuy2.h
modules/video_chroma/i422_yuy2.h
modules/video_chroma/orient.h
modules/video_filter/adjust_sat_hue.h
modules/video_filter/deinterlace/algo_basic.h
modules/video_filter/deinterlace/algo_ivtc.h
modules/video_filter/deinterlace/algo_phosphor.h
modules/video_filter/deinterlace/algo_x.h
modules/video_filter/deinterlace/algo_yadif.h
modules/video_filter/deinterlace/common.h
modules/video_filter/deinterlace/deinterlace.h
modules/video_filter/deinterlace/helpers.h
modules/video_filter/deinterlace/merge.h
modules/video_filter/deinterlace/yadif.h
modules/video_filter/filter_event_info.h
modules/video_filter/filter_picture.h
modules/video_filter/gradfun.h
modules/video_filter/hqdn3d.h
modules/video_filter/puzzle/puzzle.h
modules/video_filter/puzzle/puzzle_bezier.h
modules/video_filter/puzzle/puzzle_lib.h
modules/video_filter/puzzle/puzzle_mgt.h
modules/video_filter/puzzle/puzzle_pce.h
modules/video_output/opengl/egl_display.h
modules/video_output/opengl/filter.h
modules/video_output/opengl/filter_priv.h
modules/video_output/opengl/filters.h
modules/video_output/opengl/gl_api.h
modules/video_output/opengl/gl_common.h
modules/video_output/opengl/gl_scale.h
modules/video_output/opengl/gl_util.h
modules/video_output/opengl/importer.h
modules/video_output/opengl/importer_priv.h
modules/video_output/opengl/interop.h
modules/video_output/opengl/interop_sw.h
modules/video_output/opengl/picture.h
modules/video_output/opengl/renderer.h
modules/video_output/opengl/sampler.h
modules/video_output/opengl/sub_renderer.h
modules/video_output/opengl/vout_helper.h
)

set(vlcmodules_SOURCES
modules/access/amt.c
modules/access/cache.c
modules/access/concat.c
modules/access/data.c
modules/access/directory.c
modules/access/file.c
modules/access/fs.c
modules/access/ftp.c
modules/access/gopher.c
modules/access/http.c
modules/access/http/access.c
modules/access/http/chunked.c
modules/access/http/connmgr.c
modules/access/http/file.c
modules/access/http/h1conn.c
modules/access/http/h2conn.c
modules/access/http/h2frame.c
modules/access/http/h2output.c
modules/access/http/hpack.c
modules/access/http/hpackenc.c
modules/access/http/live.c
modules/access/http/message.c
modules/access/http/outfile.c
modules/access/http/ports.c
modules/access/http/resource.c
modules/access/http/tunnel.c
modules/access/idummy.c
modules/access/imem-access.c
modules/access/imem.c
modules/access/mms/asf.c
modules/access/mms/buffer.c
modules/access/mms/mms.c
modules/access/mms/mmsh.c
modules/access/mms/mmstu.c
modules/access/rtp/ac3.c
modules/access/rtp/datagram.c
modules/access/rtp/h264.c
modules/access/rtp/input.c
modules/access/rtp/mpeg12.c
modules/access/rtp/opus.c
modules/access/rtp/pcm.c
modules/access/rtp/raw.c
modules/access/rtp/rtp.c
modules/access/rtp/rtpfmt.c
modules/access/rtp/sdp.c
modules/access/rtp/session.c
modules/access/rtp/xiph.c
modules/access/satip.c
modules/access/sdp.c
modules/access/shm.c
modules/access/tcp.c
modules/access/timecode.c
modules/access/udp.c
modules/access/vdr.c
modules/access_output/dummy.c
modules/access_output/file.c
modules/access_output/http-put.c
modules/access_output/http.c
modules/audio_filter/audiobargraph_a.c
modules/audio_filter/center.c
modules/audio_filter/channel_mixer/dolby.c
modules/audio_filter/channel_mixer/headphone.c
modules/audio_filter/channel_mixer/mono.c
modules/audio_filter/channel_mixer/remap.c
modules/audio_filter/channel_mixer/simple.c
modules/audio_filter/channel_mixer/trivial.c
modules/audio_filter/chorus_flanger.c
modules/audio_filter/compressor.c
modules/audio_filter/converter/format.c
modules/audio_filter/converter/tospdif.c
modules/audio_filter/equalizer.c
modules/audio_filter/gain.c
modules/audio_filter/karaoke.c
modules/audio_filter/normvol.c
modules/audio_filter/param_eq.c
modules/audio_filter/resampler/ugly.c
modules/audio_filter/scaletempo.c
modules/audio_filter/spatializer/allpass.cpp
modules/audio_filter/spatializer/comb.cpp
modules/audio_filter/spatializer/denormals.c
modules/audio_filter/spatializer/revmodel.cpp
modules/audio_filter/spatializer/spatializer.cpp
modules/audio_filter/stereo_pan.c
modules/audio_filter/stereo_widen.c
modules/audio_mixer/float.c
modules/audio_mixer/integer.c
modules/audio_output/adummy.c
modules/audio_output/amem.c
modules/audio_output/file.c
modules/codec/adpcm.c
modules/codec/aes3.c
modules/codec/araw.c
modules/codec/atsc_a65.c
modules/codec/cc.c
modules/codec/cdg.c
modules/codec/cea708.c
modules/codec/cvdsub.c
modules/codec/ddummy.c
modules/codec/dvbsub.c
modules/codec/edummy.c
modules/codec/g711.c
modules/codec/hxxx_helper.c
modules/codec/hxxx_helper_testdec.c
modules/codec/lpcm.c
modules/codec/rawvideo.c
modules/codec/rtp-rawvid.c
modules/codec/rtpvideo.c
modules/codec/scte18.c
modules/codec/scte27.c
modules/codec/spdif.c
modules/codec/spudec/parse.c
modules/codec/spudec/spudec.c
modules/codec/stl.c
modules/codec/subsdec.c
modules/codec/substx3g.c
modules/codec/subsusf.c
modules/codec/svcdsub.c
modules/codec/t140.c
modules/codec/telx.c
modules/codec/textst.c
modules/codec/ttml/substtml.c
modules/codec/ttml/ttml.c
modules/codec/uleaddvaudio.c
## modules/codec/webvtt/CSSGrammar.c
## modules/codec/webvtt/CSSLexer.c
modules/codec/webvtt/css_parser.c
modules/codec/webvtt/css_style.c
modules/codec/webvtt/encvtt.c
modules/codec/webvtt/subsvtt.c
modules/codec/webvtt/webvtt.c
modules/control/cli/cli.c
modules/control/cli/player.c
modules/control/cli/playlist.c
modules/control/dummy.c
modules/control/gestures.c
modules/control/hotkeys.c
modules/control/motionlib.c
modules/demux/adaptive/ID.cpp
modules/demux/adaptive/PlaylistManager.cpp
modules/demux/adaptive/SegmentTracker.cpp
modules/demux/adaptive/SharedResources.cpp
modules/demux/adaptive/StreamFormat.cpp
modules/demux/adaptive/Streams.cpp
modules/demux/adaptive/adaptive.cpp
modules/demux/adaptive/encryption/CommonEncryption.cpp
modules/demux/adaptive/encryption/Keyring.cpp
modules/demux/adaptive/http/AuthStorage.cpp
modules/demux/adaptive/http/BytesRange.cpp
modules/demux/adaptive/http/Chunk.cpp
modules/demux/adaptive/http/ConnectionParams.cpp
modules/demux/adaptive/http/Downloader.cpp
modules/demux/adaptive/http/HTTPConnection.cpp
modules/demux/adaptive/http/HTTPConnectionManager.cpp
modules/demux/adaptive/logic/AbstractAdaptationLogic.cpp
modules/demux/adaptive/logic/AlwaysBestAdaptationLogic.cpp
modules/demux/adaptive/logic/AlwaysLowestAdaptationLogic.cpp
modules/demux/adaptive/logic/BufferingLogic.cpp
modules/demux/adaptive/logic/NearOptimalAdaptationLogic.cpp
modules/demux/adaptive/logic/PredictiveAdaptationLogic.cpp
modules/demux/adaptive/logic/RateBasedAdaptationLogic.cpp
modules/demux/adaptive/logic/Representationselectors.cpp
modules/demux/adaptive/logic/RoundRobinLogic.cpp
modules/demux/adaptive/mp4/AtomsReader.cpp
modules/demux/adaptive/playlist/BaseAdaptationSet.cpp
modules/demux/adaptive/playlist/BasePeriod.cpp
modules/demux/adaptive/playlist/BasePlaylist.cpp
modules/demux/adaptive/playlist/BaseRepresentation.cpp
modules/demux/adaptive/playlist/CodecDescription.cpp
modules/demux/adaptive/playlist/CommonAttributesElements.cpp
modules/demux/adaptive/playlist/Inheritables.cpp
modules/demux/adaptive/playlist/Role.cpp
modules/demux/adaptive/playlist/Segment.cpp
modules/demux/adaptive/playlist/SegmentBase.cpp
modules/demux/adaptive/playlist/SegmentBaseType.cpp
modules/demux/adaptive/playlist/SegmentChunk.cpp
modules/demux/adaptive/playlist/SegmentInformation.cpp
modules/demux/adaptive/playlist/SegmentList.cpp
modules/demux/adaptive/playlist/SegmentTemplate.cpp
modules/demux/adaptive/playlist/SegmentTimeline.cpp
modules/demux/adaptive/playlist/Url.cpp
modules/demux/adaptive/plumbing/CommandsQueue.cpp
modules/demux/adaptive/plumbing/Demuxer.cpp
modules/demux/adaptive/plumbing/FakeESOut.cpp
modules/demux/adaptive/plumbing/FakeESOutID.cpp
modules/demux/adaptive/plumbing/SourceStream.cpp
modules/demux/adaptive/tools/Conversions.cpp
modules/demux/adaptive/tools/FormatNamespace.cpp
modules/demux/adaptive/tools/Helper.cpp
modules/demux/adaptive/tools/Retrieve.cpp
modules/demux/adaptive/xml/DOMHelper.cpp
modules/demux/adaptive/xml/DOMParser.cpp
modules/demux/adaptive/xml/Node.cpp
modules/demux/aiff.c
modules/demux/asf/asf.c
modules/demux/asf/asfpacket.c
modules/demux/asf/libasf.c
modules/demux/au.c
modules/demux/avi/avi.c
modules/demux/avi/libavi.c
modules/demux/caf.c
modules/demux/cdg.c
modules/demux/dash/DASHManager.cpp
modules/demux/dash/DASHStream.cpp
modules/demux/dash/mp4/IndexReader.cpp
modules/demux/dash/mpd/AdaptationSet.cpp
modules/demux/dash/mpd/ContentDescription.cpp
modules/demux/dash/mpd/DASHCommonAttributesElements.cpp
modules/demux/dash/mpd/DASHSegment.cpp
modules/demux/dash/mpd/IsoffMainParser.cpp
modules/demux/dash/mpd/MPD.cpp
modules/demux/dash/mpd/Profile.cpp
modules/demux/dash/mpd/ProgramInformation.cpp
modules/demux/dash/mpd/Representation.cpp
modules/demux/dash/mpd/TemplatedUri.cpp
modules/demux/demuxdump.c
modules/demux/directory.c
modules/demux/dmxmus.c
modules/demux/filter/noseek.c
modules/demux/flac.c
modules/demux/hls/HLSManager.cpp
modules/demux/hls/HLSStreams.cpp
modules/demux/hls/playlist/HLSRepresentation.cpp
modules/demux/hls/playlist/HLSSegment.cpp
modules/demux/hls/playlist/M3U8.cpp
modules/demux/hls/playlist/Parser.cpp
modules/demux/hls/playlist/Tags.cpp
modules/demux/hx.c
modules/demux/image.c
## modules/demux/json/grammar.c
## modules/demux/json/lexicon.c
modules/demux/json/json.c
modules/demux/mjpeg.c
modules/demux/mock.c
modules/demux/mp4/attachments.c
modules/demux/mp4/essetup.c
modules/demux/mp4/fragments.c
modules/demux/mp4/heif.c
modules/demux/mp4/libmp4.c
modules/demux/mp4/meta.c
modules/demux/mp4/mp4.c
modules/demux/mpeg/es.c
modules/demux/mpeg/h26x.c
modules/demux/mpeg/mpgv.c
modules/demux/mpeg/ps.c
modules/demux/nsv.c
modules/demux/nuv.c
modules/demux/playlist/asx.c
modules/demux/playlist/b4s.c
modules/demux/playlist/bdmv.c
modules/demux/playlist/dvb.c
modules/demux/playlist/ifo.c
modules/demux/playlist/itml.c
modules/demux/playlist/m3u.c
modules/demux/playlist/playlist.c
modules/demux/playlist/pls.c
modules/demux/playlist/podcast.c
modules/demux/playlist/qtl.c
modules/demux/playlist/ram.c
modules/demux/playlist/sgimb.c
modules/demux/playlist/wms.c
modules/demux/playlist/wpl.c
modules/demux/playlist/xspf.c
modules/demux/pva.c
modules/demux/rawaud.c
modules/demux/rawdv.c
modules/demux/rawvid.c
modules/demux/smf.c
modules/demux/smooth/SmoothManager.cpp
modules/demux/smooth/SmoothStream.cpp
modules/demux/smooth/mp4/SmoothIndexReader.cpp
modules/demux/smooth/playlist/CodecParameters.cpp
modules/demux/smooth/playlist/ForgedInitSegment.cpp
modules/demux/smooth/playlist/Manifest.cpp
modules/demux/smooth/playlist/MemoryChunk.cpp
modules/demux/smooth/playlist/QualityLevel.cpp
modules/demux/smooth/playlist/SmoothParser.cpp
modules/demux/smooth/playlist/SmoothSegment.cpp
modules/demux/stl.c
modules/demux/subtitle.c
modules/demux/tta.c
modules/demux/ttml.c
modules/demux/ty.c
modules/demux/vc1.c
modules/demux/vobsub.c
modules/demux/voc.c
modules/demux/wav.c
modules/demux/webvtt.c
modules/demux/xa.c
modules/demux/xiph_metadata.c
modules/demux/ytdl.c
modules/keystore/file.c
modules/keystore/list_util.c
modules/keystore/memory.c
modules/logger/console.c
modules/logger/file.c
modules/logger/json.c
modules/logger/syslog.c
modules/meta_engine/folder.c
modules/misc/addons/fsstorage.c
modules/misc/addons/vorepository.c
modules/misc/audioscrobbler.c
modules/misc/fingerprinter.c
modules/misc/playlist/export.c
modules/misc/playlist/html.c
modules/misc/playlist/m3u.c
modules/misc/playlist/xspf.c
modules/misc/securetransport.c
modules/misc/stats.c
modules/misc/webservices/acoustid.c
modules/misc/webservices/json.c
modules/misc/webservices/musicbrainz.c
modules/misc/xml/libxml.c
modules/mux/asf.c
modules/mux/avi.c
modules/mux/dummy.c
modules/mux/extradata.c
modules/mux/mp4/libmp4mux.c
modules/mux/mp4/mp4.c
modules/mux/mpeg/pes.c
modules/mux/mpeg/ps.c
modules/mux/mpeg/repack.c
modules/mux/mpjpeg.c
modules/mux/wav.c
modules/packetizer/a52.c
modules/packetizer/av1.c
modules/packetizer/av1_obu.c
modules/packetizer/copy.c
modules/packetizer/dts.c
modules/packetizer/dts_header.c
modules/packetizer/flac.c
modules/packetizer/h264.c
modules/packetizer/h264_nal.c
modules/packetizer/h264_slice.c
modules/packetizer/hevc.c
modules/packetizer/hevc_nal.c
modules/packetizer/hxxx_common.c
modules/packetizer/hxxx_nal.c
modules/packetizer/hxxx_sei.c
modules/packetizer/mjpeg.c
modules/packetizer/mlp.c
modules/packetizer/mpeg4audio.c
modules/packetizer/mpeg4video.c
modules/packetizer/mpegaudio.c
modules/packetizer/mpegvideo.c
modules/packetizer/vc1.c
modules/services_discovery/podcast.c
modules/services_discovery/sap.c
modules/spu/audiobargraph_v.c
modules/spu/dynamicoverlay/dynamicoverlay.c
modules/spu/dynamicoverlay/dynamicoverlay_buffer.c
modules/spu/dynamicoverlay/dynamicoverlay_commands.c
modules/spu/dynamicoverlay/dynamicoverlay_list.c
modules/spu/dynamicoverlay/dynamicoverlay_queue.c
modules/spu/logo.c
modules/spu/marq.c
modules/spu/mosaic.c
modules/spu/rss.c
modules/spu/subsdelay.c
modules/stream_filter/adf.c
modules/stream_filter/cache_block.c
modules/stream_filter/cache_read.c
modules/stream_filter/decomp.c
modules/stream_filter/hds/hds.c
modules/stream_filter/inflate.c
modules/stream_filter/prefetch.c
modules/stream_filter/record.c
modules/stream_filter/skiptags.c
modules/stream_out/autodel.c
modules/stream_out/bridge.c
modules/stream_out/cycle.c
modules/stream_out/delay.c
modules/stream_out/display.c
modules/stream_out/dummy.c
modules/stream_out/duplicate.c
modules/stream_out/es.c
modules/stream_out/gather.c
modules/stream_out/mosaic_bridge.c
modules/stream_out/record.c
modules/stream_out/rtcp.c
modules/stream_out/rtp.c
modules/stream_out/rtpfmt.c
modules/stream_out/rtsp.c
modules/stream_out/sdp_helper.c
modules/stream_out/setid.c
modules/stream_out/smem.c
modules/stream_out/standard.c
modules/stream_out/stats.c
modules/stream_out/transcode/audio.c
modules/stream_out/transcode/encoder/audio.c
modules/stream_out/transcode/encoder/encoder.c
modules/stream_out/transcode/encoder/spu.c
modules/stream_out/transcode/encoder/video.c
modules/stream_out/transcode/pcr_helper.c
modules/stream_out/transcode/pcr_sync.c
modules/stream_out/transcode/spu.c
modules/stream_out/transcode/transcode.c
modules/stream_out/transcode/video.c
modules/stream_out/udp.c
modules/text_renderer/tdummy.c
modules/video_chroma/chain.c
modules/video_chroma/copy.c
modules/video_chroma/grey_yuv.c
modules/video_chroma/i420_nv12.c
modules/video_chroma/i420_rgb.c
modules/video_chroma/i420_rgb16.c
modules/video_chroma/i420_rgb8.c
modules/video_chroma/i420_yuy2.c
modules/video_chroma/i422_i420.c
modules/video_chroma/i422_yuy2.c
modules/video_chroma/orient.c
modules/video_chroma/rv32.c
modules/video_chroma/yuvp.c
modules/video_chroma/yuy2_i420.c
modules/video_chroma/yuy2_i422.c
modules/video_filter/adjust.c
modules/video_filter/adjust_sat_hue.c
modules/video_filter/alphamask.c
modules/video_filter/anaglyph.c
modules/video_filter/antiflicker.c
modules/video_filter/ball.c
modules/video_filter/blend.cpp
modules/video_filter/blendbench.c
modules/video_filter/bluescreen.c
modules/video_filter/canvas.c
modules/video_filter/colorthres.c
modules/video_filter/croppadd.c
modules/video_filter/deinterlace/algo_basic.c
modules/video_filter/deinterlace/algo_ivtc.c
modules/video_filter/deinterlace/algo_phosphor.c
modules/video_filter/deinterlace/algo_x.c
modules/video_filter/deinterlace/algo_yadif.c
modules/video_filter/deinterlace/common.c
modules/video_filter/deinterlace/deinterlace.c
modules/video_filter/deinterlace/glblend.c
modules/video_filter/deinterlace/helpers.c
modules/video_filter/deinterlace/merge.c
modules/video_filter/edgedetection.c
modules/video_filter/erase.c
modules/video_filter/extract.c
modules/video_filter/formatcrop.c
modules/video_filter/fps.c
modules/video_filter/freeze.c
modules/video_filter/gaussianblur.c
modules/video_filter/gradfun.c
modules/video_filter/gradient.c
modules/video_filter/grain.c
modules/video_filter/hqdn3d.c
modules/video_filter/invert.c
modules/video_filter/magnify.c
modules/video_filter/mirror.c
modules/video_filter/motionblur.c
modules/video_filter/motiondetect.c
modules/video_filter/oldmovie.c
modules/video_filter/opengl.c
modules/video_filter/posterize.c
modules/video_filter/psychedelic.c
modules/video_filter/puzzle/puzzle.c
modules/video_filter/puzzle/puzzle_bezier.c
modules/video_filter/puzzle/puzzle_lib.c
modules/video_filter/puzzle/puzzle_mgt.c
modules/video_filter/puzzle/puzzle_pce.c
modules/video_filter/ripple.c
modules/video_filter/rotate.c
modules/video_filter/scale.c
modules/video_filter/scene.c
modules/video_filter/sepia.c
modules/video_filter/sharpen.c
modules/video_filter/transform.c
modules/video_filter/vhs.c
modules/video_filter/wave.c
modules/video_output/flaschen.c
modules/video_output/opengl/display.c
modules/video_output/opengl/filter.c
modules/video_output/opengl/filter_draw.c
modules/video_output/opengl/filter_mock.c
modules/video_output/opengl/filters.c
modules/video_output/opengl/gl_api.c
modules/video_output/opengl/gl_util.c
modules/video_output/opengl/importer.c
modules/video_output/opengl/interop.c
modules/video_output/opengl/interop_sw.c
modules/video_output/opengl/picture.c
modules/video_output/opengl/renderer.c
modules/video_output/opengl/sampler.c
modules/video_output/opengl/sub_renderer.c
modules/video_output/opengl/vout_helper.c
modules/video_output/splitter.c
modules/video_output/vdummy.c
modules/video_output/vgl.c
modules/video_output/vmem.c
modules/video_output/wdummy.c
modules/video_output/wextern.c
modules/video_output/yuv.c
modules/video_splitter/clone.c
modules/video_splitter/wall.c
modules/visualization/visual/effects.c
modules/visualization/visual/fft.c
modules/visualization/visual/visual.c
modules/visualization/visual/window.c
)

set(vlcmodules_X86_SOURCES
#modules/video_filter/deinterlace/yadif_x86.asm
modules/video_chroma/i420_rgb16_x86.c
)

set(vlcmodules_ARM64_SOURCES
modules/isa/aarch64/simd/deinterlace.c
modules/isa/aarch64/simd/merge.S
)

set(vlcmodules_ARM64_SVE_SOURCES
modules/isa/aarch64/sve/deinterlace.c
modules/isa/aarch64/sve/merge.S
)

if(XCODE)
    # Needed for Xcode multi-platform builds
    list(APPEND vlcmodules_SOURCES ${vlcmodules_X86_SOURCES})
    list(JOIN vlcmodules_X86_SOURCES " " X86_FILES)
    list(APPEND vlcmodules_SOURCES ${vlcmodules_ARM64_SOURCES})
    list(JOIN vlcmodules_ARM64_SOURCES " " ARM64_FILES)
    list(APPEND vlcmodules_SOURCES ${vlcmodules_ARM64_SVE_SOURCES})
    list(JOIN vlcmodules_ARM64_SVE_SOURCES " " ARM64_SVE_FILES)
    string(JOIN " " ARM64_FILES ${ARM64_FILES} ${ARM64_SVE_FILES})
else()
    if(VLC_CPU_X86_64)
        list(APPEND vlcmodules_SOURCES ${vlcmodules_X86_SOURCES})
    endif()

    if(VLC_CPU_ARM64)
        list(APPEND vlcmodules_SOURCES ${vlcmodules_ARM64_SOURCES})
        if(HAVE_ARM64_SVE)
            list(APPEND vlcmodules_SOURCES ${vlcmodules_ARM64_SVE_SOURCES})
        endif()
    endif()
endif()

if(APPLE)
list(APPEND vlcmodules_SOURCES
modules/access/avcapture.m
modules/audio_output/coreaudio_common.c
modules/codec/audiotoolbox_midi.c
modules/codec/videotoolbox.c
modules/codec/vt_utils.c
modules/control/unimotion.c
modules/keystore/keychain.m
modules/services_discovery/bonjour.m
modules/video_chroma/cvpx.c
modules/video_filter/ci_filters.m
modules/video_output/apple/VLCCVOpenGLProvider.m
modules/video_output/opengl/interop_cvpx.m
)

## MACOS Cocoa
set(vlcmodules_APPLE_MACOS_SOURCES
modules/access/avaudiocapture.m
modules/access/cdda.c
modules/access/screen/mac.c
modules/access/screen/screen.c
modules/access/vcd/cdrom.c  ## Needs IOKit
modules/access/vcd/vcd.c
modules/audio_output/auhal.c
modules/gui/ncurses.c
modules/misc/inhibit/iokit-inhibit.c  ## Needs IOKit
modules/notify/osx_notifications.m  ## Needs Cocoa.h
modules/text_renderer/nsspeechsynthesizer.m  ## Needs Cocoa.h
modules/video_output/caopengllayer.m  ## Needs Cocoa.h
modules/video_output/macosx.m  ## Needs Cocoa.h
modules/video_output/window_macosx.m  ## Needs Cocoa.h
)
## UIKit
set(vlcmodules_APPLE_IOS_SOURCES
modules/misc/inhibit/uikit-inhibit.m  ## Needs UIKit.h
modules/video_output/apple/VLCOpenGLES2VideoView.m  ## Needs UIKit.h
modules/video_output/apple/VLCVideoUIView.m  ## Needs UIKit.h
)

if(XCODE)
    # Needed for Xcode multi-platform builds
    list(APPEND vlcmodules_SOURCES ${vlcmodules_APPLE_MACOS_SOURCES})
    list(JOIN vlcmodules_APPLE_MACOS_SOURCES " " MACOS_FILES)
    list(APPEND vlcmodules_SOURCES ${vlcmodules_APPLE_IOS_SOURCES})
    list(JOIN vlcmodules_APPLE_IOS_SOURCES " " IOS_FILES)
else()
    list(APPEND vlcmodules_SOURCES ${vlcmodules_APPLE_MACOS_SOURCES})
endif()

endif()  # if(APPLE)

# list(APPEND vlcmodules_SOURCES
# modules/codec/png.c
# modules/codec/jpeg.c
# )

# Do not move the source_group line
source_group(TREE ${CMAKE_CURRENT_SOURCE_DIR}/modules FILES
    ${vlcmodules_PRIVATE_HEADERS}
    ${vlcmodules_SOURCES})

if(BUILD_SHARED_LIBS)
    list(APPEND vlcmodules_SOURCES static-module-list.c)
endif()

add_library(vlcmodules
    ${vlcmodules_PRIVATE_HEADERS} ${vlcmodules_SOURCES}
    ${BISON_CSSGrammar_OUTPUTS}   ${FLEX_CSSLexer_OUTPUTS}
    ${BISON_JSONGrammar_OUTPUTS}  ${FLEX_JSONLexer_OUTPUTS}
)

target_include_directories(vlcmodules PRIVATE modules)

foreach(x IN LISTS vlcmodules_SOURCES)
    get_filename_component(FILENAME "${x}" NAME_WLE)
    string(REGEX MATCH "modules/([^.]+)\." MODULE_NAME ${x})
    if(CMAKE_MATCH_1)
        string(REPLACE "/" "_" MODULE_NAME ${CMAKE_MATCH_1})
        string(REPLACE "-" "_" MODULE_NAME ${MODULE_NAME})
        #message("${x} --> ${FILENAME} --> ${MODULE_NAME}")
        set_property(SOURCE ${x} APPEND PROPERTY COMPILE_DEFINITIONS
            MODULE_STRING="${FILENAME}"   # Must be double-quoted
            MODULE_NAME=${MODULE_NAME}
        )
    endif()
endforeach()

set(vlcmodules_PUBLIC_LIBRARIES
    -lncurses
    -lxml2
    -lz
    VLC::vlccore
)

if(XCODE)
    # Needed for Xcode multi-platform builds
    list(APPEND vlcmodules_PRIVATE_LIBRARIES -lvlccompat)
else()
    list(APPEND vlcmodules_PRIVATE_LIBRARIES VLC::vlccompat)
endif()

# Needed to build for Intel and ARM64
set_property(SOURCE
    modules/video_chroma/i420_rgb8.c
    modules/video_chroma/i420_rgb16.c
    APPEND PROPERTY COMPILE_DEFINITIONS
    PLUGIN_PLAIN
)

if(APPLE)
    target_compile_definitions(vlcmodules PRIVATE
        GL_SILENCE_DEPRECATION
        #GLES_SILENCE_DEPRECATION # iOS only
        #USE_OPENGL_ES2=1  # iOS only
    )

    set_source_files_properties(
        modules/text_renderer/nsspeechsynthesizer.m
        modules/video_filter/ci_filters.m
        modules/video_output/macosx.m
        modules/video_output/caopengllayer.m
        PROPERTIES COMPILE_FLAGS -fno-objc-arc
    )

    target_link_options(vlcmodules PRIVATE -Wl,-U -Wl,_vlc_entry__gui_macosx)

    if(NOT XCODE)
        list(APPEND vlcmodules_PRIVATE_LIBRARIES "-weak_framework AppKit")
        list(APPEND vlcmodules_PUBLIC_LIBRARIES
            "-framework ApplicationServices"
            "-framework IOKit"
            "-framework OpenGL"
        )
    endif()

    list(APPEND vlcmodules_PUBLIC_LIBRARIES
    "-framework AVFoundation"
    "-framework AudioToolbox"
    "-framework CoreAudio"
    "-framework CoreMedia"
    "-framework CoreVideo"
    "-framework QuartzCore"
    "-framework Security"
    "-framework VideoToolbox"
    )
endif()

target_link_libraries(vlcmodules
    PRIVATE ${vlcmodules_PRIVATE_LIBRARIES}
    PUBLIC  ${vlcmodules_PUBLIC_LIBRARIES}
)

set_target_properties(vlcmodules PROPERTIES
    VERSION ${VLC_VERSION}
    MACOSX_FRAMEWORK_IDENTIFIER "${BUNLDE_IDENTIFIER_PREFIX}.vlcmodules"
    XCODE_ATTRIBUTE_ARCHS "\$(inherited)"
    XCODE_ATTRIBUTE_ONLY_ACTIVE_ARCH "\$(inherited)"
    XCODE_ATTRIBUTE_PRODUCT_BUNDLE_IDENTIFIER "${BUNLDE_IDENTIFIER_PREFIX}.vlcmodules"
    XCODE_ATTRIBUTE_SUPPORTED_PLATFORMS "iphoneos iphonesimulator macosx appletvos appletvsimulator"
    XCODE_ATTRIBUTE_SUPPORTS_MACCATALYST YES
    XCODE_XCCONFIG ${CMAKE_CURRENT_BINARY_DIR}/vlcmodules.xcconfig
)

if(BUILD_SHARED_LIBS)
    set_target_properties(vlcmodules PROPERTIES
        FRAMEWORK TRUE
        FRAMEWORK_VERSION A
        MACOSX_FRAMEWORK_BUNDLE_VERSION ${VLC_VERSION}
        MACOSX_FRAMEWORK_SHORT_VERSION_STRING ${VLC_VERSION}
    )
endif()

if(XCODE)
    configure_file(
        ${CMAKE_CURRENT_SOURCE_DIR}/vlcmodules.xcconfig.in
        ${CMAKE_CURRENT_BINARY_DIR}/vlcmodules.xcconfig
    )
endif()

add_library(VLC::vlcmodules ALIAS vlcmodules)

# -----------------------------------------------------------------------------
# lib ==> libvlc
# -----------------------------------------------------------------------------

# Only needed for libvlc_version.h.in
set(VERSION_MAJOR ${VLC_VERSION_MAJOR})
set(VERSION_MINOR ${VLC_VERSION_MINOR})
set(VERSION_REVISION ${VLC_VERSION_REVISION})

configure_file(
    ${CMAKE_SOURCE_DIR}/include/vlc/libvlc_version.h.in
    ${DERIVED_SOURCES_DIR}/libvlc_version.h
)

file(GLOB libvlc_SOURCES CONFIGURE_DEPENDS lib/*.c)
file(GLOB libvlc_PRIVATE_HEADERS CONFIGURE_DEPENDS lib/*.h)

if(BUILD_SHARED_LIBS)
    list(APPEND vlc_SOURCES ../src/revision.c)
endif()

source_group(TREE ${CMAKE_CURRENT_SOURCE_DIR}/lib
    FILES ${libvlc_SOURCES} ${libvlc_PRIVATE_HEADERS})

add_library(libvlc
    ${libvlc_SOURCES}
    ${libvlc_PRIVATE_HEADERS}
    ${PUBLIC_HEADERS}
    ${DERIVED_SOURCES_DIR}/libvlc_version.h
    ${pluginsinclude_PUBLIC_HEADERS}
)

target_include_directories(libvlc PRIVATE lib)
if(NOT HAVE_STDBIT_H)
    target_include_directories(libvlc PRIVATE compat/stdbit)
endif()
if(NOT HAVE_STDCKDINT_H)
    target_include_directories(libvlc PRIVATE compat/stdckdint)
endif()
target_compile_definitions(libvlc PRIVATE HAVE_CONFIG_H)
if(APPLE)
    target_compile_definitions(libvlc PRIVATE _INTL_REDIRECT_MACROS)
endif()

set(libvlc_PUBLIC_LIBRARIES VLC::vlcmodules)
target_link_libraries(libvlc PUBLIC ${libvlc_PUBLIC_LIBRARIES})

set_target_properties(libvlc PROPERTIES
    PREFIX ""
    PUBLIC_HEADER "${PUBLIC_HEADERS};${DERIVED_SOURCES_DIR}/libvlc_version.h"
    VERSION ${VLC_VERSION}
    MACOSX_FRAMEWORK_IDENTIFIER "${BUNLDE_IDENTIFIER_PREFIX}.libvlc"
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

# -----------------------------------------------------------------------------
# Platform specific apps
# -----------------------------------------------------------------------------

# if(APPLE)
#     include(PlatformMac.cmake)
# endif()

# -----------------------------------------------------------------------------
# Other VLC libraries
# -----------------------------------------------------------------------------

if(EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/../libvlcpp AND
   EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/../libvlcpp/CMakeLists.txt)
    add_subdirectory(${CMAKE_CURRENT_SOURCE_DIR}/../libvlcpp libvlcpp)
endif()

if(EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/../medialibrary AND
   EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/../medialibrary/CMakeLists.txt)
    add_subdirectory(${CMAKE_CURRENT_SOURCE_DIR}/../medialibrary medialibrary)
endif()

if(APPLE)
    if(EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/../VLCKit AND
       EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/../VLCKit/CMakeLists.txt)
        add_subdirectory(${CMAKE_CURRENT_SOURCE_DIR}/../VLCKit VLCKit)
    endif()

    if(EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/../VLCMediaLibraryKit AND
       EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/../VLCMediaLibraryKit/CMakeLists.txt)
        add_subdirectory(${CMAKE_CURRENT_SOURCE_DIR}/../VLCMediaLibraryKit VLCMediaLibraryKit)
    endif()
endif()
