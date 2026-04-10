cmake_minimum_required(VERSION 3.24)

set(VLC_VERSION_MAJOR    4)
set(VLC_VERSION_MINOR    0)
set(VLC_VERSION_REVISION 0)
set(VLC_VERSION_EXTRA    0)
set(VLC_VERSION_SUFFIX   dev)
set(VLC_VERSION "${VLC_VERSION_MAJOR}.${VLC_VERSION_MINOR}.${VLC_VERSION_REVISION}")
set(VLC_CODENAME "Otto Chriek")
set(PACKAGE_NAME "vlc")
set(PACKAGE "vlc")
set(PACKAGE_VERSION_MAJOR ${VLC_VERSION_MAJOR})
set(PACKAGE_VERSION_MINOR 0)
set(PACKAGE_VERSION_REVISION 0)
set(PACKAGE_VERSION_EXTRA 0)
set(PACKAGE_VERSION_DEV "dev")
set(PACKAGE_STRING)
set(VLC_COMPILER "todo")
set(VLC_COMPILE_BY "myself")
set(VLC_COMPILE_HOST "<private>")

# libvlc .so version
set(LIBVLC_ABI_MAJOR 12)
set(LIBVLC_ABI_MINOR  0)
set(LIBVLC_ABI_MICRO  0)

set(COPYRIGHT_YEARS "1996-2024" CACHE STRING "")
set(COPYRIGHT_MESSAGE "Copyright © ${COPYRIGHT_YEARS} the VideoLAN team")
set(CONFIGURE_LINE "CMake")

set(BUNLDE_IDENTIFIER_PREFIX "org.videolan"
    CACHE STRING "Prefix used for the Xcode build setting PRODUCT_BUNDLE_IDENTIFIER, and Info.plist CFBundleIdentifier")
set(VLC_MACOSX_DEPLOYMENT_TARGET   10.11 CACHE STRING "")
set(VLC_IPHONEOS_DEPLOYMENT_TARGET 9.0   CACHE STRING "")
set(VLC_TVOS_DEPLOYMENT_TARGET     10.2  CACHE STRING "")

if(APPLE)
project(VLCcmake
    VERSION ${VLC_VERSION}
    LANGUAGES C CXX OBJC OBJCXX ASM)
else()
project(VLCcmake
    VERSION ${VLC_VERSION}
    LANGUAGES C CXX ASM)
endif()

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

include(CMakeDependentOption)

option(BUILD_SHARED_LIBS "Build shared libraries" ON)
set(VLC_CONTRIB_PREFIX_PATH ${CMAKE_CURRENT_SOURCE_DIR}/contrib/contrib-cmake-install CACHE STRING "VLC Contrib Install Prefix Path")

option(ENABLE_VLM "disable the stream manager (default enabled)" ON)
option(ENABLE_SOUT "disable streaming output (default enabled)" ON)
cmake_dependent_option(UPDATE_CHECK "update checking system (default disabled)" ON "WIN32" OFF)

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
include(CheckFunctionExists)
include(CheckSymbolExists)
include(CheckStructHasMember)
include(CheckTypeSize)

foreach( ac_kw __restrict __restrict__ _Restrict restrict )
    check_c_source_compiles(
        "
        typedef int * int_ptr;
        int foo (int_ptr ${ac_kw} ip) {
            return ip[0];
        }
        int main() {
            int s[1];
            int * ${ac_kw} t = s;
            t[0] = 0;
            return foo(t);
        }
        "
        have_restrict )

    if( have_restrict )
        set(DEF_restrict ${ac_kw})
        break()
    endif()
endforeach()

if(WIN32)
    set(UNICODE 1)
endif()

check_c_source_compiles("
    int main() {
        struct __attribute__((__packed__)) foo { int a; } b; (void)b;
        return 0;
    }" HAVE_ATTRIBUTE_PACKED)

# -----------------------------------------------------------------------------
# compat detection
# -----------------------------------------------------------------------------
set(compat_SOURCES
    compat/dummy.c
)
check_include_file(arpa/inet.h HAVE_ARPA_INET_H)
check_include_file(syslog.h HAVE_SYSLOG)
check_include_file(zlib.h HAVE_ZLIB)
check_include_file(gcrypt.h HAVE_GCRYPT)
if(WIN32)
    check_include_file(glew.h HAVE_GLEW_H)
endif()

set(AC_LIBOBJS "${CMAKE_CURRENT_SOURCE_DIR}/compat")

if(WIN32)
    set(_common_headers "stdlib.h;stdio.h;time.h;string.h;process.h")
else()
    set(_common_headers "stdlib.h;stdio.h;time.h;string.h")
endif()
function(replace_func func_name)
    string(TOUPPER ${func_name} func_upper)
    set(func_var_found "HAVE_${func_upper}")
    check_symbol_exists(${func_name} "${_common_headers}" "${func_var_found}")
    # message(STATUS "${func_name} = ${func_var_found} ${ARGV0}  ${ARGV1}")
    if(NOT ${func_var_found})
        list(APPEND compat_SOURCES "${AC_LIBOBJS}/${func_name}.c")
        set(compat_SOURCES ${compat_SOURCES} PARENT_SCOPE)
        # message(STATUS "NOT found ${func_name} - ${compat_SOURCES}")
    # else()
    #     message(STATUS "found ${func_name}")
    endif()
endfunction()

function(ac_replace_funcs)
    foreach(ARG IN LISTS ARGN)
        # message(STATUS "checking ${ARG}")
        replace_func(${ARG})
    endforeach()
    set(compat_SOURCES ${compat_SOURCES} PARENT_SCOPE)
endfunction()

check_symbol_exists(getenv "stdlib.h" HAVE_GETENV)
check_symbol_exists(lldiv "stdlib.h" HAVE_LLDIV)
check_symbol_exists(strcasecmp "strings.h" HAVE_STRCASECMP)
check_type_size(max_align_t MAX_ALIGN_T)
check_symbol_exists(nanf "math.h" HAVE_NANF) # missing -lm need check
check_struct_has_member("struct timespec" tv_sec "time.h" HAVE_STRUCT_TIMESPEC)


AC_REPLACE_FUNCS(aligned_alloc asprintf atof atoll dirfd fdopendir flockfile fsync getdelim getpid gmtime_r lfind lldiv localtime_r memrchr nrand48 poll posix_memalign readv recvmsg rewind sendmsg setenv strcasecmp strcasestr strdup strlcpy strndup strnlen strnstr strsep strtof strtok_r strtoll swab tdestroy tfind timegm timespec_get strverscmp vasprintf writev gettimeofday)
AC_REPLACE_FUNCS(clock_gettime clock_nanosleep clock_getres)
AC_REPLACE_FUNCS(realpath)
if(LINUX)
    AC_REPLACE_FUNCS(getauxval)
endif()

replace_func(nanf)

# message(STATUS "using compat - ${compat_SOURCES}")

check_function_exists(aligned_alloc HAVE_ALIGNED_ALLOC)
check_function_exists(strsep HAVE_STRSEP)
check_function_exists(strtok_r HAVE_STRTOK_R)
check_function_exists(strcasestr HAVE_STRCASESTR)
check_include_file(threads.h HAVE_THREADS_H)
check_include_file(poll.h HAVE_POLL_H)
check_function_exists(poll HAVE_POLL)
check_symbol_exists(_lockfile "stdio.h" HAVE__LOCK_FILE)
check_symbol_exists(fdatasync "unistd.h" HAVE_FDATASYNC)
if("${HAVE_FDATASYNC}" STREQUAL "")
    set(fdatasync "fsync")
endif()
check_type_size(ssize_t check_ssize_t)
if(NOT HAVE_check_ssize_t)
    set(ssize_t ptrdiff_t)
    set(SSIZE_MAX PTRDIFF_MAX)
endif()
check_symbol_exists(strndup "string.h" HAVE_STRNDUP)
check_symbol_exists(strdup "string.h" HAVE_STRDUP)
check_symbol_exists(rewind "stdio.h" HAVE_REWIND)
check_symbol_exists(strnlen "string.h" HAVE_STRNLEN)

check_c_source_compiles("_Thread_local int foo = 0; int main() {}" HAVE_THREAD_LOCAL)

if(WIN32)
    set(SOCKET_LIBS "ws2_32;iphlpapi")
endif()

if (WIN32)
    check_symbol_exists(swab "stdlib.h" HAVE_SWAB)
    check_symbol_exists(getpid "process.h" HAVE_GETPID)
    check_struct_has_member("struct pollfd" fd "sys/types.h;winsock2.h" HAVE_STRUCT_POLLFD)
    set(CMAKE_REQUIRED_LIBRARIES "${SOCKET_LIBS}")
    check_symbol_exists(inet_pton "ws2tcpip.h;windows.h" HAVE_INET_PTON)
    check_symbol_exists(if_nameindex "windows.h;iphlpapi.h" HAVE_IF_NAMEINDEX)
    check_symbol_exists(if_nametoindex "windows.h;iphlpapi.h" HAVE_IF_NAMETOINDEX)
    unset(CMAKE_REQUIRED_LIBRARIES)
else()
    check_symbol_exists(swab "unistd.h" HAVE_SWAB)
    check_symbol_exists(getpid "unistd.h" HAVE_GETPID)
    check_symbol_exists(inet_pton "arpa/inet.h" HAVE_INET_PTON)
    if (HAVE_POLL_H)
        check_struct_has_member("struct pollfd" fd "sys/types.h;poll.h" HAVE_STRUCT_POLLFD)
    else()
        check_struct_has_member("struct pollfd" fd "sys/types.h" HAVE_STRUCT_POLLFD)
    endif()
    check_symbol_exists(if_nameindex "netif.h" HAVE_IF_NAMEINDEX)
    check_symbol_exists(if_nametoindex "netif.h" HAVE_IF_NAMETOINDEX)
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

set(pluginsinclude_PUBLIC_HEADERS
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_access.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_actions.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_addons.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_ancillary.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_aout.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_aout_volume.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_arrays.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_atomic.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_avcodec.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_bits.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_block.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_block_helper.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_boxes.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_charset.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_clock.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_codec.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_codecs.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_common.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_config_cat.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_config.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_configuration.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_cpu.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_decoder.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_demux.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_dialog.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_diffutil.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_epg.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_es.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_es_out.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_executor.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_extensions.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_filter.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_fingerprinter.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_fixups.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_fourcc.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_frame.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_fs.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_gcrypt.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_hash.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_httpd.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_http.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_image.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_inhibit.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_input.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_input_item.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_interface.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_interrupt.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_intf_strings.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_iso_lang.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_keystore.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_list.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_media_library.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_media_source.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_memstream.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_messages.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_meta_fetcher.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_meta.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_mime.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_modules.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_mouse.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_network.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_objects.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_opengl_filter.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_opengl.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_opengl_interop.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_pgpkey.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_picture_fifo.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_picture.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_picture_pool.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_player.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_playlist_export.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_playlist.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_plugin.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_poll.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_preparser.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_probe.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_queue.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_rand.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_renderer_discovery.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_services_discovery.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_sort.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_sout.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_spawn.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_spu.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_stream_extractor.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_stream.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_strings.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_subpicture.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_text_style.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_threads.h
    # ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_thumbnailer.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_tick.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_timestamp_helper.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_tls.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_tracer.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_update.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_url.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_variables.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_vector.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_video_splitter.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_viewpoint.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_vlm.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_vout_display.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_vout.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_vout_osd.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_window.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_xlib.h
    ${CMAKE_CURRENT_SOURCE_DIR}/include/vlc_xml.h
)

source_group(TREE ${CMAKE_CURRENT_SOURCE_DIR}/include
    PREFIX include
    FILES  ${pluginsinclude_PUBLIC_HEADERS} ${PUBLIC_HEADERS}
)

add_library(libvlc_interface INTERFACE ${pluginsinclude_PUBLIC_HEADERS} ${PUBLIC_HEADERS})

# -----------------------------------------------------------------------------
# compat ==> libcompat.a
# -----------------------------------------------------------------------------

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
if(WIN32 AND NOT MINGW)
    target_include_directories(vlccompat PUBLIC compat/windows)
endif()
target_compile_definitions(vlccompat PRIVATE HAVE_CONFIG_H)
if(APPLE)
    target_compile_definitions(vlccompat PRIVATE _INTL_REDIRECT_MACROS)
endif()
set_target_properties(vlccompat PROPERTIES
    VERSION ${VLC_VERSION}
    XCODE_ATTRIBUTE_ARCHS "\$(inherited)"
    XCODE_ATTRIBUTE_ONLY_ACTIVE_ARCH "\$(inherited)"
    XCODE_ATTRIBUTE_SUPPORTED_PLATFORMS "iphoneos iphonesimulator macosx appletvos appletvsimulator"
    XCODE_ATTRIBUTE_SUPPORTS_MACCATALYST YES
)
target_link_libraries(vlccompat
    PRIVATE ${SOCKET_LIBS}
)

add_library(VLC::vlccompat ALIAS vlccompat)

# -----------------------------------------------------------------------------
# src ==> vlccore
# -----------------------------------------------------------------------------

#### Generate `revision.c`
find_package(Git)
if(GIT_FOUND AND EXISTS "${CMAKE_CURRENT_LIST_DIR}/.git")
    execute_process(
        COMMAND ${GIT_EXECUTABLE} -C "${CMAKE_CURRENT_LIST_DIR}" describe --tags --long --match "?.*.*" --always
        RESULT_VARIABLE GIT_DESCRIBE_RESULT
        OUTPUT_VARIABLE GIT_DESCRIBE_REVISION
        ERROR_QUIET
        OUTPUT_STRIP_TRAILING_WHITESPACE
        )
else()
    message(WARNING "Could not find Git and/or `.git` folder")
endif()

if(GIT_DESCRIBE_RESULT EQUAL 0)
    set(PACKAGE_VERSION ${GIT_DESCRIBE_REVISION})
else()
    set(PACKAGE_VERSION ${VLC_VERSION}-${VLC_VERSION_SUFFIX})
endif()
set(PACKAGE_STRING "${PACKAGE} ${VLC_VERSION}-${VLC_VERSION_SUFFIX}")
set(VERSION "${PACKAGE_VERSION}")
set(VERSION_MESSAGE "${PACKAGE_VERSION} ${VLC_CODENAME}")

message(STATUS "VLC revision: ${PACKAGE_VERSION}")
message(STATUS "VLC message: ${VERSION_MESSAGE}")

set(HAVE_VLC_PROCESS_SPAWN FALSE)

set(vlccore_PRIVATE_HEADERS
    ${CMAKE_CURRENT_SOURCE_DIR}/src/libvlc.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/audio_output/aout_internal.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/clock/clock.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/clock/clock_internal.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/clock/input_clock.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/config/ansi_term.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/config/configuration.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/config/vlc_getopt.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/config/vlc_jaro_winkler.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/decoder.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/demux.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/es_out.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/event.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/info.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/input_interface.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/input_internal.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/item.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/mrl_helpers.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/resource.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/source.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/stream.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/vlm_event.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/vlm_internal.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/media_source/media_source.h
    # ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/ancillary.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/fourcc_list.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/interrupt.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/picture.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/rcu.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/subpicture.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/threads.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/update.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/variables.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/modules/modules.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/player/player.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/randomizer.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/preparse.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/playlist.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/player.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/notify.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/item.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/control.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/content.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/preparser/fetcher.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/preparser/art.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/stream_output/stream_output.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/text/iso-639_def.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/vout_wrapper.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/vout_spuregion_helper.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/vout_private.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/vout_internal.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/video_window.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/statistic.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/snapshot.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/inhibit.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/display.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/control.h
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/chrono.h
)

if(WIN32)
list(APPEND vlccore_PRIVATE_HEADERS
    ${CMAKE_CURRENT_SOURCE_DIR}/src/win32/mta_holder.h
)
endif()

set(vlccore_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/src/libvlc.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/libvlc-module.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/missing.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/version.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/audio_output/common.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/audio_output/dec.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/audio_output/filters.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/audio_output/meter.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/audio_output/output.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/audio_output/volume.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/clock/clock.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/clock/clock_internal.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/clock/input_clock.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/config/cat.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/config/chain.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/config/cmdline.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/config/core.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/config/dirs.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/config/file.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/config/getopt.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/config/help.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/config/intf.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/config/jaro_winkler.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/extras/libc.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/access.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/attachment.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/decoder.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/decoder_device.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/decoder_helpers.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/decoder_prevframe.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/demux.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/demux_chained.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/es_out.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/es_out_source.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/es_out_timeshift.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/input.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/item.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/meta.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/parse.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/resource.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/replay_gain.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/services_discovery.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/source.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/stats.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/stream.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/stream_extractor.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/stream_fifo.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/stream_filter.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/stream_memory.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/subtitles.c
    # ${CMAKE_CURRENT_SOURCE_DIR}/src/input/thumbnailer.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/var.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/interface/dialog.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/interface/interface.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/media_source/media_source.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/media_source/media_tree.c
#   ${CMAKE_CURRENT_SOURCE_DIR}/src/media_source/test.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/actions.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/chroma_probe.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/exit.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/messages.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/probe.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/threads.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/addons.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/extensions.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/frame.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/mime.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/queue.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/tracer.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/ancillary.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/fifo.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/httpcookies.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/mtime.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/rand.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/cpu.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/filesystem.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/image.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/objects.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/rcu.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/diffutil.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/filter.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/interrupt.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/objres.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/renderer_discovery.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/variables.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/epg.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/filter_chain.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/keystore.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/picture.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/sort.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/viewpoint.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/es_format.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/fingerprinter.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/md5.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/picture_fifo.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/subpicture.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/xml.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/executor.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/fourcc.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/medialibrary.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/picture_pool.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/text_style.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/modules/bank.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/modules/cache.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/modules/entry.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/modules/modules.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/modules/textdomain.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/network/getaddrinfo.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/network/httpd.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/network/http_auth.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/network/io.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/network/rootbind.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/network/stream.c
    # ${CMAKE_CURRENT_SOURCE_DIR}/src/network/tcp.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/network/tls.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/network/udp.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/player/aout.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/player/input.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/player/medialib.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/player/metadata.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/player/osd.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/player/player.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/player/timer.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/player/title.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/player/track.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/player/vout.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/content.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/control.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/export.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/item.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/notify.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/player.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/playlist.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/preparse.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/randomizer.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/request.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/shuffle.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/sort.c
#   ${CMAKE_CURRENT_SOURCE_DIR}/src/playlist/test.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/preparser/art.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/preparser/external.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/preparser/fetcher.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/preparser/internal.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/preparser/ipc.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/preparser/preparser.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/stream_output/sap.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/stream_output/stream_output.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/text/charset.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/text/filesystem.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/text/iso_lang.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/text/memstream.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/text/strings.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/text/unicode.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/text/url.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/control.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/display.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/inhibit.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/interlacing.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/opengl.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/snapshot.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/video_epg.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/video_output.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/video_text.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/video_widgets.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/video_window.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/vout_intf.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/vout_subpictures.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/vout_wrapper.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/video_output/window.c
)

if(LINUX)
    list(APPEND vlccore_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/src/linux/cpu.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/linux/dirs.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/linux/thread.c
    )
    if(NOT ANDROID)
        list(APPEND vlccore_SOURCES
        ${CMAKE_CURRENT_SOURCE_DIR}/src/linux/filesystem.c
        )
    endif()
endif()
if(ANDROID)
    list(APPEND vlccore_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/src/android/error.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/android/specific.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/android/thread.c
    )
endif()

if(EMSCRIPTEN)
    list(APPEND vlccore_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/src/emscripten/netconf.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/emscripten/thread.c
    )
endif()

if(CMAKE_SYSTEM_NAME MATCHES "OS2")
    list(APPEND vlccore_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/src/os2/dirs.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/os2/filesystem.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/os2/getaddrinfo.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/os2/netconf.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/os2/plugin.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/os2/rand.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/os2/specific.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/os2/thread.c
    )
endif()

if(CMAKE_SYSTEM_NAME MATCHES "FreeBSD")
    list(APPEND vlccore_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/src/freebsd/cpu.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/freebsd/thread.c
    )
endif()

if(ENABLE_VLM)
    list(APPEND vlccore_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/vlm.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/vlmshell.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/input/vlm_event.c
    )
endif()

if(UNIX)
    list(APPEND vlccore_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/src/posix/filesystem.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/posix/plugin.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/posix/rand.c
    ${CMAKE_CURRENT_SOURCE_DIR}/src/posix/timer.c
    )
    if(NOT LINUX)
        list(APPEND vlccore_SOURCES
        ${CMAKE_CURRENT_SOURCE_DIR}/src/posix/wait.c
        )
    endif()
    if(NOT ANDROID AND NOT EMSCRIPTEN)
        list(APPEND vlccore_SOURCES
        ${CMAKE_CURRENT_SOURCE_DIR}/src/posix/sort.c
        )
    endif()
    if(NOT ANDROID)
        list(APPEND vlccore_SOURCES
        ${CMAKE_CURRENT_SOURCE_DIR}/src/posix/thread.c
        )
    endif()
    if(NOT APPLE)
        if(NOT EMSCRIPTEN)
            list(APPEND vlccore_SOURCES
            ${CMAKE_CURRENT_SOURCE_DIR}/src/posix/netconf.c
            )
        endif()
        list(APPEND vlccore_SOURCES
        ${CMAKE_CURRENT_SOURCE_DIR}/src/posix/dirs.c
        ${CMAKE_CURRENT_SOURCE_DIR}/src/posix/error.c
        ${CMAKE_CURRENT_SOURCE_DIR}/src/posix/picture.c
        ${CMAKE_CURRENT_SOURCE_DIR}/src/posix/spawn.c
        ${CMAKE_CURRENT_SOURCE_DIR}/src/posix/specific.c
        )
    endif()
endif()

if(LINUX AND NOT ANDROID)
    set(CMAKE_REQUIRED_LIBRARIES "anl")
    check_symbol_exists(getaddrinfo_a "netdb.h" HAVE_LIBANL)
    unset(CMAKE_REQUIRED_LIBRARIES)

    set(HAVE_VLC_PROCESS_SPAWN TRUE)
    if(HAVE_LIBANL)
        list(APPEND vlccore_SOURCES
        ${CMAKE_CURRENT_SOURCE_DIR}/src/linux/getaddrinfo.c
        )
    else()
        list(APPEND vlccore_SOURCES
        ${CMAKE_CURRENT_SOURCE_DIR}/src/posix/getaddrinfo.c
        )
    endif()
endif()

if(APPLE)
    set(HAVE_VLC_PROCESS_SPAWN TRUE)
    list(APPEND vlccore_SOURCES
     ${CMAKE_CURRENT_SOURCE_DIR}/src/darwin/dirs.m
     ${CMAKE_CURRENT_SOURCE_DIR}/src/darwin/error.c
     ${CMAKE_CURRENT_SOURCE_DIR}/src/darwin/netconf.m
     ${CMAKE_CURRENT_SOURCE_DIR}/src/darwin/specific.c
     ${CMAKE_CURRENT_SOURCE_DIR}/src/darwin/thread.c
    )
endif()
if(WIN32)
    set(HAVE_VLC_PROCESS_SPAWN TRUE)
    list(APPEND vlccore_SOURCES
     ${CMAKE_CURRENT_SOURCE_DIR}/src/win32/dirs-common.c
     ${CMAKE_CURRENT_SOURCE_DIR}/src/win32/error.c
     ${CMAKE_CURRENT_SOURCE_DIR}/src/win32/filesystem.c
     ${CMAKE_CURRENT_SOURCE_DIR}/src/win32/netconf.c
     ${CMAKE_CURRENT_SOURCE_DIR}/src/win32/plugin.c
     ${CMAKE_CURRENT_SOURCE_DIR}/src/win32/rand.c
     ${CMAKE_CURRENT_SOURCE_DIR}/src/win32/specific.c
     ${CMAKE_CURRENT_SOURCE_DIR}/src/win32/thread.c
     ${CMAKE_CURRENT_SOURCE_DIR}/src/win32/process.c
     )
     if(CMAKE_SYSTEM_NAME MATCHES "WindowsStore")
        list(APPEND vlccore_SOURCES
        ${CMAKE_CURRENT_SOURCE_DIR}/src/posix/timer.c
        ${CMAKE_CURRENT_SOURCE_DIR}/src/win32/dirs-uap.c
        )
     else()
        list(APPEND vlccore_SOURCES
        ${CMAKE_CURRENT_SOURCE_DIR}/src/win32/dirs.c
        ${CMAKE_CURRENT_SOURCE_DIR}/src/win32/spawn.c
        ${CMAKE_CURRENT_SOURCE_DIR}/src/win32/timer.c
        )
    endif()
endif()

if(UPDATE_CHECK)
    list(APPEND vlccore_SOURCES
        ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/update.h
        ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/update.c
        ${CMAKE_CURRENT_SOURCE_DIR}/src/misc/update_crypto.c
    )
endif()

source_group(TREE ${CMAKE_CURRENT_SOURCE_DIR}/src
    FILES ${vlccore_SOURCES} ${vlccore_PRIVATE_HEADERS})

add_library(vlccore
    ${vlccore_SOURCES}
    ${vlccore_PRIVATE_HEADERS}
    ${DERIVED_SOURCES_DIR}/fourcc_tables.h
    ${DERIVED_SOURCES_DIR}/revision.c
)

add_dependencies(vlccore
    fourcc_tables_h
    gen_vlc_about_h
)

list(APPEND pluginsinclude_PUBLIC_HEADERS ${CMAKE_BINARY_DIR}/vlc/include/vlc_about.h)

target_include_directories(vlccore
    PRIVATE src
    PUBLIC  ${DERIVED_SOURCES_DIR} include
)
if(WIN32 AND NOT MINGW)
    target_include_directories(vlccore PUBLIC compat/windows)
endif()

target_compile_definitions(vlccore PRIVATE
    HAVE_CONFIG_H
    MODULE_STRING="core"
    SYSDATADIR="${SYSDATADIR}"
    LIBDIR="${LIBDIR}"
    LIBEXECDIR="${LIBEXECDIR}"
    LOCALEDIR="${LOCALEDIR}"
    PKGDATADIR="${PKGDATADIR}"
    PKGLIBDIR="${PKGLIBDIR}"
    PKGLIBEXECDIR="${PKGLIBEXECDIR}"
)
if(APPLE)
    target_compile_definitions(vlccore PRIVATE _INTL_REDIRECT_MACROS)
endif()
if(BUILD_SHARED_LIBS)
    target_compile_definitions(vlccore PRIVATE HAVE_DYNAMIC_PLUGINS)
endif()
if(UPDATE_CHECK)
    target_compile_definitions(vlccore PRIVATE UPDATE_CHECK)
    # list(APPEND vlccore_PRIVATE_LIBRARIES gcrypt::gcrypt)
endif()

if(NOT(WIN32 OR NOT MINGW))
set(vlccore_PUBLIC_LIBRARIES
    -liconv
)
endif()

if(XCODE)
# Needed for Xcode multi-platform builds
list(APPEND vlccore_PRIVATE_LIBRARIES -lvlccompat)
else()
list(APPEND vlccore_PRIVATE_LIBRARIES VLC::vlccompat)
endif()
list(APPEND vlccore_PRIVATE_LIBRARIES ${SOCKET_LIBS})
if(WIN32)
    list(APPEND vlccore_PRIVATE_LIBRARIES "normaliz;bcrypt")
    list(APPEND vlccore_PRIVATE_LIBRARIES "synchronization") # TODO: only for Win8+
    if(CMAKE_SYSTEM_NAME MATCHES "WindowsStore")
        list(APPEND vlccore_PRIVATE_LIBRARIES "runtimeobject")
    else()
        list(APPEND vlccore_PRIVATE_LIBRARIES "winmm")
    endif()
endif()

if(APPLE)
    list(APPEND vlccore_PUBLIC_LIBRARIES
    "-framework CoreFoundation"
    "-framework CoreServices"
    "-framework Foundation"
    )
endif()

if(NOT(WIN32 OR NOT MINGW))
    target_link_options(vlccore PRIVATE -Wl,-U -Wl,_vlc_static_modules)
endif()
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
    OUTPUT_NAME libvlccore
)

if(BUILD_SHARED_LIBS)
    set_target_properties(vlccore PROPERTIES
        FRAMEWORK TRUE
        FRAMEWORK_VERSION A
        MACOSX_FRAMEWORK_BUNDLE_VERSION ${VLC_VERSION}
        MACOSX_FRAMEWORK_SHORT_VERSION_STRING ${VLC_VERSION}
    )
    target_compile_definitions(vlccore PRIVATE
        VLC_DLL_EXPORT
    )
endif()

add_library(VLC::vlccore ALIAS vlccore)

add_subdirectory(modules)

# -----------------------------------------------------------------------------
# config.h file
# -----------------------------------------------------------------------------

configure_file(
    ${CMAKE_CURRENT_SOURCE_DIR}/config.h.cmake.in
    ${DERIVED_SOURCES_DIR}/config.h
)

set(VCS_TAG "${PACKAGE_VERSION}")
configure_file(
    ${CMAKE_CURRENT_SOURCE_DIR}/src/revision.c.in
    ${DERIVED_SOURCES_DIR}/revision.c
)

#### Generate `vlc_about.h`
add_custom_command(
    OUTPUT ${CMAKE_BINARY_DIR}/vlc/include/vlc_about.h
    WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
    COMMAND ./buildsystem/gen-vlc-about.py
        ${CMAKE_CURRENT_SOURCE_DIR}/COPYING ${CMAKE_CURRENT_SOURCE_DIR}/THANKS ${CMAKE_CURRENT_SOURCE_DIR}/AUTHORS
        ${CMAKE_BINARY_DIR}/vlc/include/vlc_about.h
    VERBATIM
)
add_custom_target(gen_vlc_about_h DEPENDS ${CMAKE_BINARY_DIR}/vlc/include/vlc_about.h)

#### Generate `fourcc_tables.h`
add_executable(fourcc_gen src/misc/fourcc_gen.c src/misc/fourcc_list.h include/vlc_fourcc.h)
target_include_directories(fourcc_gen PRIVATE src)
add_custom_command(
    OUTPUT ${DERIVED_SOURCES_DIR}/fourcc_tables.h
    COMMAND fourcc_gen > ${DERIVED_SOURCES_DIR}/fourcc_tables.h
    DEPENDS fourcc_gen
)
add_custom_target(fourcc_tables_h DEPENDS ${DERIVED_SOURCES_DIR}/fourcc_tables.h)

add_subdirectory(lib)

# -----------------------------------------------------------------------------
# Platform specific apps
# -----------------------------------------------------------------------------

if(APPLE)
    include(PlatformMac.cmake)
endif()

# -----------------------------------------------------------------------------
# Other VLC libraries
# -----------------------------------------------------------------------------

# if(EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/../libvlcpp AND
#    EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/../libvlcpp/CMakeLists.txt)
#     add_subdirectory(${CMAKE_CURRENT_SOURCE_DIR}/../libvlcpp libvlcpp)
# endif()

# TODO enable medialibrary contrib
# if(EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/../medialibrary AND
#    EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/../medialibrary/CMakeLists.txt)
#     add_subdirectory(${CMAKE_CURRENT_SOURCE_DIR}/../medialibrary medialibrary)
# endif()

# enable with VLCKit
# if(APPLE)
#     if(EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/../VLCKit AND
#        EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/../VLCKit/CMakeLists.txt)
#         add_subdirectory(${CMAKE_CURRENT_SOURCE_DIR}/../VLCKit VLCKit)
#     endif()

#     if(EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/../VLCMediaLibraryKit AND
#        EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/../VLCMediaLibraryKit/CMakeLists.txt)
#         add_subdirectory(${CMAKE_CURRENT_SOURCE_DIR}/../VLCMediaLibraryKit VLCMediaLibraryKit)
#     endif()
# endif()
