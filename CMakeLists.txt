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

# -----------------------------------------------------------------------------
# modules
# -----------------------------------------------------------------------------

# if (CMAKE_HOST_SYSTEM_NAME MATCHES "Darwin")
#     execute_process(
#         COMMAND brew --prefix bison
#         RESULT_VARIABLE BREW_BISON
#         OUTPUT_VARIABLE BREW_BISON_PREFIX
#         OUTPUT_STRIP_TRAILING_WHITESPACE
#     )
#     if (BREW_BISON EQUAL 0 AND EXISTS "${BREW_BISON_PREFIX}")
#         message(STATUS "Found Bison keg installed by Homebrew at ${BREW_BISON_PREFIX}")
#         set(BISON_EXECUTABLE "${BREW_BISON_PREFIX}/bin/bison" CACHE PATH "Bison executable")
#     endif()

#     execute_process(
#         COMMAND brew --prefix flex
#         RESULT_VARIABLE BREW_FLEX
#         OUTPUT_VARIABLE BREW_FLEX_PREFIX
#         OUTPUT_STRIP_TRAILING_WHITESPACE
#     )
#     if (BREW_FLEX EQUAL 0 AND EXISTS "${BREW_FLEX_PREFIX}")
#         message(STATUS "Found Flex keg installed by Homebrew at ${BREW_FLEX_PREFIX}")
#         set(FLEX_EXECUTABLE "${BREW_FLEX_PREFIX}/bin/flex" CACHE PATH "Flex executable")
#     endif()
# endif()

find_package(BISON 3.0)
find_package(FLEX)

if(BISON_FOUND AND FLEX_FOUND)
    BISON_TARGET(CSSGrammar modules/codec/webvtt/CSSGrammar.y
        ${DERIVED_SOURCES_DIR}/CSSGrammar.c
        DEFINES_FILE ${DERIVED_SOURCES_DIR}/CSSGrammar.h
        # COMPILE_FLAGS "-y"
        # COMPILE_FLAGS "-y -d -Wno-yacc"
    )
    FLEX_TARGET(CSSLexer modules/codec/webvtt/CSSLexer.l ${DERIVED_SOURCES_DIR}/CSSLexer.c)
    ADD_FLEX_BISON_DEPENDENCY(CSSLexer CSSGrammar)

    BISON_TARGET(JSONGrammar modules/demux/json/grammar.y
        ${DERIVED_SOURCES_DIR}/grammar.c
        DEFINES_FILE ${DERIVED_SOURCES_DIR}/grammar.h
        # COMPILE_FLAGS "-y"
        # COMPILE_FLAGS "-y -d -Wno-yacc"
    )
    FLEX_TARGET(JSONLexer modules/demux/json/lexicon.l ${DERIVED_SOURCES_DIR}/lexicon.c)
    ADD_FLEX_BISON_DEPENDENCY(JSONLexer JSONGrammar)
endif()

set(vlcmodules_PUBLIC_LIBRARIES VLC::vlccore)

set(vlcmodules_PRIVATE_HEADERS
modules/access/avio.h
modules/access/cache.h
modules/access/dcp/dcpparser.h
modules/access/disc_helper.h
modules/access/dshow/access.h
modules/access/dshow/filter.h
# modules/access/dtv/bdadefs.h
modules/access/dtv/dtv.h
modules/access/dtv/en50221.h
modules/access/dtv/en50221_capmt.h
modules/access/dvb/dvb.h
modules/access/dvb/scan.h
modules/access/dvb/scan_list.h
modules/access/fs.h
modules/access/http/conn.h
modules/access/http/connmgr.h
modules/access/http/file.h
modules/access/http/h2frame.h
modules/access/http/h2output.h
modules/access/http/hpack.h
modules/access/http/live.h
modules/access/http/message.h
modules/access/http/outfile.h
modules/access/http/resource.h
modules/access/http/transport.h
modules/access/linsys/linsys_sdi.h
modules/access/linsys/linsys_sdiaudio.h
modules/access/linsys/linsys_sdivideo.h
modules/access/live555_dtsgen.h
modules/access/mms/asf.h
modules/access/mms/buffer.h
modules/access/mms/mms.h
modules/access/mms/mmsh.h
modules/access/mms/mmstu.h
modules/access/rist.h
modules/access/rtp/fmtp.h
modules/access/rtp/h26x.h
modules/access/rtp/input.h
modules/access/rtp/rtp.h
modules/access/rtp/sdp.h
modules/access/rtp/srtp.h
modules/access/rtp/vlc_dtls.h
modules/access/screen/screen.h
modules/access/sdi.h
modules/access/smb_common.h
modules/access/srt_common.h
modules/access/v4l2/linux/v4l2-common.h
modules/access/v4l2/linux/v4l2-controls.h
modules/access/v4l2/linux/videodev2.h
modules/access/v4l2/v4l2.h
modules/access/vcd/cdrom.h
modules/access/vcd/cdrom_internals.h
modules/access/vlc_decklink.h
modules/audio_filter/channel_mixer/simple_neon.h
modules/audio_filter/equalizer_presets.h
modules/audio_filter/spatializer/denormals.h
modules/audio_filter/spatializer/tuning.h
modules/audio_output/android/audioformat_jni.h
modules/audio_output/android/device.h
modules/audio_output/android/dynamicsprocessing_jni.h
modules/audio_output/apple/avaudiosession_common.h
modules/audio_output/apple/channel_layout.h
modules/audio_output/apple/coreaudio_common.h
modules/audio_output/mmdevice.h
modules/audio_output/vlcpulse.h
modules/audio_output/volume.h
modules/audio_output/windows_audio_common.h
modules/codec/alpha_combine.h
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
modules/codec/gstreamer/gstcopypicture.h
modules/codec/gstreamer/gstvlcpictureplaneallocator.h
modules/codec/gstreamer/gstvlcvideopool.h
modules/codec/gstreamer/gstvlcvideosink.h
modules/codec/gstreamer/gst_mem.h
modules/codec/hxxx_helper.h
modules/codec/jpeg2000.h
modules/codec/mft_d3d.h
modules/codec/mft_d3d11.h
modules/codec/omxil/mediacodec.h
modules/codec/omxil/omxil.h
modules/codec/omxil/omxil_core.h
modules/codec/omxil/omxil_utils.h
modules/codec/omxil/OMX_Audio.h
modules/codec/omxil/OMX_Broadcom.h
modules/codec/omxil/OMX_Component.h
modules/codec/omxil/OMX_Core.h
modules/codec/omxil/OMX_Image.h
modules/codec/omxil/OMX_Index.h
modules/codec/omxil/OMX_IVCommon.h
modules/codec/omxil/OMX_Other.h
modules/codec/omxil/OMX_Types.h
modules/codec/omxil/OMX_Video.h
modules/codec/omxil/qcom.h
modules/codec/opus_header.h
modules/codec/scte18.h
modules/codec/spudec/spudec.h
modules/codec/substext.h
# modules/codec/synchro.h
modules/codec/ttml/imageupdater.h
modules/codec/ttml/ttml.h
modules/codec/ttml/ttmlpes.h
modules/codec/videotoolbox/dpb.h
modules/codec/videotoolbox/pacer.h
modules/codec/vt_utils.h
modules/codec/webvtt/css_bridge.h
modules/codec/webvtt/css_parser.h
modules/codec/webvtt/css_style.h
modules/codec/webvtt/helpers.h
modules/codec/webvtt/webvtt.h
modules/control/cli/cli.h
modules/control/dbus/dbus_common.h
modules/control/dbus/dbus_introspect.h
modules/control/dbus/dbus_player.h
modules/control/dbus/dbus_root.h
modules/control/dbus/dbus_tracklist.h
modules/control/intromsg.h
modules/control/motionlib.h
modules/demux/adaptive/http/Chunk.h
modules/demux/adaptive/http/HTTPConnectionManager.h
modules/demux/adaptive/logic/AbstractAdaptationLogic.h
modules/demux/adaptive/logic/AlwaysBestAdaptationLogic.h
modules/demux/adaptive/logic/IDownloadRateObserver.h
modules/demux/adaptive/logic/RateBasedAdaptationLogic.h
modules/demux/adaptive/playlist/BaseAdaptationSet.h
modules/demux/adaptive/playlist/BasePeriod.h
modules/demux/adaptive/playlist/BaseRepresentation.h
modules/demux/adaptive/playlist/CommonAttributesElements.h
modules/demux/adaptive/playlist/Segment.h
modules/demux/adaptive/playlist/SegmentBase.h
modules/demux/adaptive/playlist/SegmentList.h
modules/demux/adaptive/playlist/SegmentTemplate.h
modules/demux/adaptive/playlist/SegmentTimeline.h
modules/demux/adaptive/PlaylistManager.h
modules/demux/adaptive/tools/Helper.h
modules/demux/adaptive/xml/DOMHelper.h
modules/demux/adaptive/xml/DOMParser.h
modules/demux/adaptive/xml/Node.h
modules/demux/asf/asfpacket.h
modules/demux/asf/libasf.h
modules/demux/asf/libasf_guid.h
modules/demux/av1_unpack.h
modules/demux/avformat/avformat.h
modules/demux/avi/bitmapinfoheader.h
modules/demux/avi/libavi.h
modules/demux/dash/DASHManager.h
modules/demux/dash/mpd/AdaptationSet.h
modules/demux/dash/mpd/ContentDescription.h
modules/demux/dash/mpd/DASHCommonAttributesElements.h
modules/demux/dash/mpd/DASHSegment.h
modules/demux/dash/mpd/IsoffMainParser.h
modules/demux/dash/mpd/MPD.h
modules/demux/dash/mpd/ProgramInformation.h
modules/demux/dash/mpd/Representation.h
modules/demux/dvb-text.h
modules/demux/json/json.h
modules/demux/mkv/vlc_colors.h
modules/demux/moving_avg.h
modules/demux/mp4/attachments.h
modules/demux/mp4/avci.h
modules/demux/mp4/coreaudio.h
modules/demux/mp4/fragments.h
modules/demux/mp4/heif.h
modules/demux/mp4/languages.h
modules/demux/mp4/libmp4.h
modules/demux/mp4/meta.h
modules/demux/mp4/minibox.h
modules/demux/mp4/mp4.h
# modules/demux/mp4/mpeg4.h
modules/demux/mp4/qt_palette.h
modules/demux/mpeg/mpeg4_iod.h
modules/demux/mpeg/pes.h
modules/demux/mpeg/ps.h
modules/demux/mpeg/sections.h
modules/demux/mpeg/timestamps.h
modules/demux/mpeg/ts.h
modules/demux/mpeg/ts_arib.h
modules/demux/mpeg/ts_decoders.h
modules/demux/mpeg/ts_descriptions.h
modules/demux/mpeg/ts_hotfixes.h
modules/demux/mpeg/ts_metadata.h
modules/demux/mpeg/ts_pes.h
modules/demux/mpeg/ts_pid.h
modules/demux/mpeg/ts_pid_fwd.h
modules/demux/mpeg/ts_psi.h
modules/demux/mpeg/ts_psip.h
modules/demux/mpeg/ts_psip_dvbpsi_fixes.h
modules/demux/mpeg/ts_scte.h
modules/demux/mpeg/ts_si.h
modules/demux/mpeg/ts_sl.h
modules/demux/mpeg/ts_streams.h
modules/demux/mpeg/ts_streams_private.h
modules/demux/mpeg/ts_streamwrapper.h
modules/demux/mpeg/ts_strings.h
modules/demux/mxpeg_helper.h
modules/demux/ogg.h
modules/demux/oggseek.h
modules/demux/ogg_granule.h
modules/demux/opus.h
modules/demux/playlist/itml.h
modules/demux/playlist/playlist.h
modules/demux/rawdv.h
modules/demux/subtitle_helper.h
modules/demux/timestamps_filter.h
modules/demux/vobsub.h
modules/demux/windows_audio_commons.h
modules/demux/xiph.h
modules/demux/xiph_metadata.h
modules/gui/macosx/coreinteraction/VLCHotkeysController.h
modules/gui/macosx/coreinteraction/VLCVideoFilterHelper.h
modules/gui/macosx/extensions/NSArray+VLCAdditions.h
modules/gui/macosx/extensions/NSColor+VLCAdditions.h
modules/gui/macosx/extensions/NSFont+VLCAdditions.h
modules/gui/macosx/extensions/NSGradient+VLCAdditions.h
modules/gui/macosx/extensions/NSImage+VLCAdditions.h
modules/gui/macosx/extensions/NSIndexSet+VLCAdditions.h
modules/gui/macosx/extensions/NSMenu+VLCAdditions.h
modules/gui/macosx/extensions/NSPasteboardItem+VLCAdditions.h
modules/gui/macosx/extensions/NSScreen+VLCAdditions.h
modules/gui/macosx/extensions/NSString+Helpers.h
modules/gui/macosx/extensions/NSView+VLCAdditions.h
modules/gui/macosx/extensions/NSWindow+VLCAdditions.h
modules/gui/macosx/extensions/VLCHexNumberFormatter.h
modules/gui/macosx/extensions/VLCPositionFormatter.h
modules/gui/macosx/imported/AppleRemote/AppleRemote.h
modules/gui/macosx/imported/SPMediaKeyTap/SPMediaKeyTap.h
modules/gui/macosx/library/audio-library/VLCLibraryAlbumTableCellView.h
# modules/gui/macosx/library/audio-library/VLCLibraryAlbumTracksDataSource.h
modules/gui/macosx/library/audio-library/VLCLibraryAlbumTracksTableViewDelegate.h
modules/gui/macosx/library/audio-library/VLCLibraryAllAudioGroupsMediaLibraryItem.h
modules/gui/macosx/library/audio-library/VLCLibraryAudioDataSource.h
modules/gui/macosx/library/audio-library/VLCLibraryAudioGroupDataSource.h
# modules/gui/macosx/library/audio-library/VLCLibraryAudioGroupHeaderView.h
modules/gui/macosx/library/audio-library/VLCLibraryAudioGroupTableViewDelegate.h
modules/gui/macosx/library/audio-library/VLCLibraryAudioTableViewDelegate.h
modules/gui/macosx/library/audio-library/VLCLibraryAudioViewController.h
# modules/gui/macosx/library/audio-library/VLCLibraryCollectionViewAlbumSupplementaryDetailView.h
modules/gui/macosx/library/audio-library/VLCLibrarySongsTableViewSongPlayingTableCellView.h
modules/gui/macosx/library/audio-library/VLCLibrarySongTableCellView.h
modules/gui/macosx/library/home-library/VLCLibraryHomeViewAudioCarouselContainerView.h
modules/gui/macosx/library/home-library/VLCLibraryHomeViewBaseCarouselContainerView.h
modules/gui/macosx/library/home-library/VLCLibraryHomeViewContainerView.h
modules/gui/macosx/library/home-library/VLCLibraryHomeViewController.h
modules/gui/macosx/library/home-library/VLCLibraryHomeViewStackViewController.h
modules/gui/macosx/library/home-library/VLCLibraryHomeViewVideoCarouselContainerView.h
modules/gui/macosx/library/home-library/VLCLibraryHomeViewVideoContainerView.h
modules/gui/macosx/library/home-library/VLCLibraryHomeViewVideoContainerViewDataSource.h
modules/gui/macosx/library/home-library/VLCLibraryHomeViewVideoGridContainerView.h
modules/gui/macosx/library/media-source/VLCLibraryMediaSourceViewController.h
modules/gui/macosx/library/media-source/VLCMediaSource.h
modules/gui/macosx/library/media-source/VLCMediaSourceBaseDataSource.h
modules/gui/macosx/library/media-source/VLCMediaSourceCollectionViewItem.h
modules/gui/macosx/library/media-source/VLCMediaSourceDataSource.h
modules/gui/macosx/library/media-source/VLCMediaSourceDeviceCollectionViewItem.h
modules/gui/macosx/library/media-source/VLCMediaSourceProvider.h
modules/gui/macosx/library/video-library/VLCLibraryVideoDataSource.h
modules/gui/macosx/library/video-library/VLCLibraryVideoGroupDescriptor.h
modules/gui/macosx/library/video-library/VLCLibraryVideoTableViewDelegate.h
modules/gui/macosx/library/video-library/VLCLibraryVideoViewController.h
modules/gui/macosx/library/VLCInputItem.h
modules/gui/macosx/library/VLCInputNodePathControl.h
modules/gui/macosx/library/VLCInputNodePathControlItem.h
modules/gui/macosx/library/VLCLibraryCarouselViewItemView.h
modules/gui/macosx/library/VLCLibraryCollectionViewDataSource.h
modules/gui/macosx/library/VLCLibraryCollectionViewDelegate.h
modules/gui/macosx/library/VLCLibraryCollectionViewFlowLayout.h
modules/gui/macosx/library/VLCLibraryCollectionViewItem.h
modules/gui/macosx/library/VLCLibraryCollectionViewMediaItemSupplementaryDetailView.h
modules/gui/macosx/library/VLCLibraryCollectionViewSupplementaryDetailView.h
modules/gui/macosx/library/VLCLibraryCollectionViewSupplementaryElementView.h
modules/gui/macosx/library/VLCLibraryController.h
modules/gui/macosx/library/VLCLibraryDataTypes.h
modules/gui/macosx/library/VLCLibraryHeroView.h
modules/gui/macosx/library/VLCLibraryImageCache.h
modules/gui/macosx/library/VLCLibraryMenuController.h
modules/gui/macosx/library/VLCLibraryModel.h
modules/gui/macosx/library/VLCLibraryModelChangeDelegate.h
# modules/gui/macosx/library/VLCLibraryNavigationStack.h
# modules/gui/macosx/library/VLCLibraryNavigationState.h
modules/gui/macosx/library/VLCLibraryRepresentedItem.h
modules/gui/macosx/library/VLCLibrarySegment.h
modules/gui/macosx/library/VLCLibrarySortingMenuController.h
modules/gui/macosx/library/VLCLibraryTableCellView.h
modules/gui/macosx/library/VLCLibraryTableCellViewProtocol.h
modules/gui/macosx/library/VLCLibraryTableView.h
modules/gui/macosx/library/VLCLibraryTableViewDataSource.h
modules/gui/macosx/library/VLCLibraryTableViewDelegate.h
modules/gui/macosx/library/VLCLibraryTwoPaneSplitViewDelegate.h
modules/gui/macosx/library/VLCLibraryUIUnits.h
modules/gui/macosx/library/VLCLibraryWindow.h
modules/gui/macosx/library/VLCLibraryWindowController.h
modules/gui/macosx/library/VLCLibraryWindowNavigationSidebarViewController.h
modules/gui/macosx/library/VLCLibraryWindowPersistentPreferences.h
# modules/gui/macosx/library/VLCLibraryWindowPlaylistSidebarViewController.h
modules/gui/macosx/library/VLCLibraryWindowSplitViewController.h
modules/gui/macosx/library/VLCLibraryWindowToolbarDelegate.h
modules/gui/macosx/main/CompatibilityFixes.h
modules/gui/macosx/main/VLCApplication.h
modules/gui/macosx/main/VLCMain+OldPrefs.h
modules/gui/macosx/main/VLCMain.h
modules/gui/macosx/menus/renderers/VLCRendererDiscovery.h
modules/gui/macosx/menus/renderers/VLCRendererItem.h
modules/gui/macosx/menus/renderers/VLCRendererMenuController.h
modules/gui/macosx/menus/VLCMainMenu.h
modules/gui/macosx/menus/VLCStatusBarIcon.h
modules/gui/macosx/os-integration/applescript.h
modules/gui/macosx/os-integration/iTunes.h
modules/gui/macosx/os-integration/Spotify.h
modules/gui/macosx/os-integration/VLCClickerManager.h
modules/gui/macosx/os-integration/VLCDocumentController.h
modules/gui/macosx/os-integration/VLCKeyboardBacklightControl.h
modules/gui/macosx/os-integration/VLCRemoteControlService.h
modules/gui/macosx/os-integration/VLCSystemVolume.h
modules/gui/macosx/panels/bookmarks/VLCBookmark.h
modules/gui/macosx/panels/bookmarks/VLCBookmarksTableViewDataSource.h
modules/gui/macosx/panels/bookmarks/VLCBookmarksTableViewDelegate.h
modules/gui/macosx/panels/dialogs/VLCCoreDialogProvider.h
modules/gui/macosx/panels/dialogs/VLCCustomCropArWindowController.h
modules/gui/macosx/panels/dialogs/VLCPopupPanelController.h
modules/gui/macosx/panels/dialogs/VLCResumeDialogController.h
modules/gui/macosx/panels/dialogs/VLCTextfieldPanelController.h
modules/gui/macosx/panels/VLCAudioEffectsWindowController.h
modules/gui/macosx/panels/VLCBookmarksWindowController.h
modules/gui/macosx/panels/VLCInformationWindowController.h
modules/gui/macosx/panels/VLCTimeSelectionPanelController.h
modules/gui/macosx/panels/VLCTrackSynchronizationWindowController.h
modules/gui/macosx/panels/VLCVideoEffectsWindowController.h
# modules/gui/macosx/playlist/VLCPlaybackContinuityController.h
# modules/gui/macosx/playlist/VLCPlayerController.h
# modules/gui/macosx/playlist/VLCPlaylistController.h
# modules/gui/macosx/playlist/VLCPlaylistDataSource.h
# modules/gui/macosx/playlist/VLCPlaylistItem.h
# modules/gui/macosx/playlist/VLCPlaylistMenuController.h
# modules/gui/macosx/playlist/VLCPlaylistModel.h
# modules/gui/macosx/playlist/VLCPlaylistSortingMenuController.h
# modules/gui/macosx/playlist/VLCPlaylistTableCellView.h
# modules/gui/macosx/playlist/VLCPlaylistTableView.h
modules/gui/macosx/preferences/prefs.h
modules/gui/macosx/preferences/prefs_widgets.h
modules/gui/macosx/preferences/VLCHotkeyChangeWindow.h
modules/gui/macosx/preferences/VLCSimplePrefsController.h
modules/gui/macosx/preferences/VLCSimplePrefsWindow.h
modules/gui/macosx/views/iCarousel/iCarousel.h
modules/gui/macosx/views/VLCBasicView.h
modules/gui/macosx/views/VLCBottomBarView.h
modules/gui/macosx/views/VLCCustomWindowButton.h
modules/gui/macosx/views/VLCDefaultValueSlider.h
modules/gui/macosx/views/VLCDefaultValueSliderCell.h
modules/gui/macosx/views/VLCDragDropView.h
# modules/gui/macosx/views/VLCHUDOutlineView.h
# modules/gui/macosx/views/VLCHUDTableCornerView.h
# modules/gui/macosx/views/VLCHUDTableView.h
modules/gui/macosx/views/VLCImageButton.h
modules/gui/macosx/views/VLCImageView.h
modules/gui/macosx/views/VLCLinearProgressIndicator.h
modules/gui/macosx/views/VLCLoadingOverlayView.h
modules/gui/macosx/views/VLCNoResultsLabel.h
modules/gui/macosx/views/VLCPlaybackProgressSlider.h
modules/gui/macosx/views/VLCPlaybackProgressSliderCell.h
modules/gui/macosx/views/VLCRoundedCornerTextField.h
modules/gui/macosx/views/VLCScrollingClipView.h
modules/gui/macosx/views/VLCSettingTextField.h
modules/gui/macosx/views/VLCSubScrollView.h
modules/gui/macosx/views/VLCTimeField.h
modules/gui/macosx/views/VLCTrackingView.h
modules/gui/macosx/views/VLCVolumeSlider.h
modules/gui/macosx/views/VLCVolumeSliderCell.h
# modules/gui/macosx/views/VLCWrappableTextField.h
modules/gui/macosx/windows/addons/VLCAddonListItem.h
modules/gui/macosx/windows/addons/VLCAddonsWindowController.h
modules/gui/macosx/windows/controlsbar/VLCControlsBarCommon.h
modules/gui/macosx/windows/controlsbar/VLCMainVideoViewControlsBar.h
modules/gui/macosx/windows/controlsbar/VLCMainWindowControlsBar.h
modules/gui/macosx/windows/convertandsave/VLCConvertAndSaveWindowController.h
modules/gui/macosx/windows/convertandsave/VLCOutput.h
modules/gui/macosx/windows/extensions/VLCExtensionsDialogProvider.h
modules/gui/macosx/windows/extensions/VLCExtensionsManager.h
modules/gui/macosx/windows/extensions/VLCUIWidgets.h
modules/gui/macosx/windows/logging/VLCLogMessage.h
modules/gui/macosx/windows/logging/VLCLogWindowController.h
modules/gui/macosx/windows/video/VLCAspectRatioRetainingVideoWindow.h
modules/gui/macosx/windows/video/VLCFullVideoViewWindow.h
modules/gui/macosx/windows/video/VLCMainVideoViewAudioMediaDecorativeView.h
modules/gui/macosx/windows/video/VLCMainVideoViewController.h
modules/gui/macosx/windows/video/VLCMainVideoViewOverlayView.h
modules/gui/macosx/windows/video/VLCVideoOutputProvider.h
modules/gui/macosx/windows/video/VLCVideoWindowCommon.h
modules/gui/macosx/windows/video/VLCVoutView.h
modules/gui/macosx/windows/video/VLCWindow.h
modules/gui/macosx/windows/VLCAboutWindowController.h
modules/gui/macosx/windows/VLCDetachedAudioWindow.h
modules/gui/macosx/windows/VLCErrorWindowController.h
modules/gui/macosx/windows/VLCHelpWindowController.h
modules/gui/macosx/windows/VLCOpenInputMetadata.h
modules/gui/macosx/windows/VLCOpenWindowController.h
modules/gui/minimal_macosx/intf.h
modules/gui/minimal_macosx/misc.h
modules/gui/minimal_macosx/VLCMinimalVoutWindow.h
modules/gui/qt/maininterface/compositor_wayland_module.h
modules/gui/qt/style/gtkthemeprovider/gtk_compat.h
modules/gui/qt/style/gtkthemeprovider/gtk_util.h
modules/gui/qt/style/gtkthemeprovider/nav_button_provider_gtk.h
modules/gui/qt/style/gtkthemeprovider/scoped_gobject.h
modules/gui/qt/util/fast_gaussian_blur_template.h
modules/gui/skins2/src/ft2_err.h
modules/hw/amf/amf_helper.h
modules/hw/d3d11/d3d11_filters.h
modules/hw/d3d11/d3d11_processor.h
modules/hw/d3d9/d3d9_filters.h
modules/hw/mmal/mmal_cma.h
modules/hw/mmal/mmal_picture.h
modules/hw/mmal/subpic.h
modules/hw/nvdec/hw_pool.h
modules/hw/nvdec/nvdec_fmt.h
modules/hw/nvdec/nvdec_priv.h
modules/hw/vaapi/filters.h
modules/hw/vaapi/vlc_vaapi.h
modules/hw/vdpau/vlc_vdpau.h
modules/isa/arm/neon/chroma_neon.h
modules/keystore/file_crypt.h
modules/keystore/list_util.h
modules/lua/extension.h
modules/lua/libs/input.h
modules/lua/libs/misc.h
modules/lua/libs/variables.h
modules/lua/libs.h
modules/lua/vlc.h
modules/meta_engine/ID3Genres.h
modules/meta_engine/ID3Meta.h
modules/meta_engine/ID3Tag.h
modules/meta_engine/ID3Text.h
modules/misc/addons/xmlreading.h
modules/misc/medialibrary/fs/device.h
modules/misc/medialibrary/fs/devicelister.h
modules/misc/medialibrary/fs/directory.h
modules/misc/medialibrary/fs/file.h
modules/misc/medialibrary/fs/fs.h
modules/misc/medialibrary/fs/util.h
modules/misc/medialibrary/medialibrary.h
modules/misc/webservices/acoustid.h
# modules/misc/webservices/json.h
modules/misc/webservices/json_helper.h
modules/misc/webservices/musicbrainz.h
modules/mux/av1_pack.h
modules/mux/extradata.h
modules/mux/mp4/libmp4mux.h
modules/mux/mpeg/bits.h
modules/mux/mpeg/csa.h
modules/mux/mpeg/dvbpsi_compat.h
modules/mux/mpeg/pes.h
modules/mux/mpeg/repack.h
modules/mux/mpeg/streams.h
modules/mux/mpeg/tables.h
modules/mux/mpeg/tsutil.h
modules/packetizer/a52.h
modules/packetizer/av1.h
modules/packetizer/av1_obu.h
modules/packetizer/avparser.h
modules/packetizer/dts_header.h
modules/packetizer/flac.h
modules/packetizer/h264_nal.h
modules/packetizer/h264_slice.h
modules/packetizer/hevc_nal.h
modules/packetizer/hxxx_common.h
modules/packetizer/hxxx_ep3b.h
modules/packetizer/hxxx_nal.h
modules/packetizer/hxxx_sei.h
modules/packetizer/iso_color_tables.h
modules/packetizer/mpeg4audio.h
modules/packetizer/mpegaudio.h
modules/packetizer/mpegvideo.h
modules/packetizer/packetizer_helper.h
modules/packetizer/startcode_helper.h
modules/spu/common.h
modules/spu/dynamicoverlay/dynamicoverlay.h
modules/spu/mosaic.h
modules/stream_out/chromaprint_data.h
modules/stream_out/chromecast/chromecast.h
modules/stream_out/chromecast/chromecast_common.h
modules/stream_out/hls/codecs.h
modules/stream_out/hls/hls.h
modules/stream_out/hls/segments.h
modules/stream_out/hls/storage.h
modules/stream_out/hls/variant_maps.h
modules/stream_out/rtp.h
modules/stream_out/sdp_helper.h
modules/stream_out/transcode/encoder/encoder.h
modules/stream_out/transcode/encoder/encoder_priv.h
modules/stream_out/transcode/pcr_helper.h
modules/stream_out/transcode/pcr_sync.h
modules/stream_out/transcode/transcode.h
modules/text_renderer/freetype/blend/blend.h
modules/text_renderer/freetype/blend/rgb.h
modules/text_renderer/freetype/blend/yuv.h
modules/text_renderer/freetype/fonts/backends.h
modules/text_renderer/freetype/freetype.h
modules/text_renderer/freetype/ftcache.h
modules/text_renderer/freetype/lru.h
modules/text_renderer/freetype/platform_fonts.h
modules/text_renderer/freetype/text_layout.h
modules/video_chroma/copy.h
modules/video_chroma/d3d11_fmt.h
modules/video_chroma/d3d9_fmt.h
modules/video_chroma/dxgi_fmt.h
modules/video_chroma/i420_rgb.h
modules/video_chroma/i420_rgb_c.h
modules/video_chroma/i420_rgb_sse2.h
# modules/video_chroma/i420_yuy2.h
# modules/video_chroma/i422_yuy2.h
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
modules/video_output/android/env.h
modules/video_output/android/utils.h
modules/video_output/drm/vlc_drm.h
modules/video_output/libplacebo/instance.h
modules/video_output/libplacebo/utils.h
modules/video_output/vulkan/instance.h
modules/video_output/vulkan/platform.h
modules/video_output/wasync_resize_compressor.h
modules/video_output/wayland/input.h
modules/video_output/wayland/output.h
modules/video_output/wayland/registry.h
modules/video_output/win32/builtin_shaders.h
modules/video_output/win32/common.h
modules/video_output/win32/d3d11_quad.h
modules/video_output/win32/d3d11_scaler.h
modules/video_output/win32/d3d11_shaders.h
modules/video_output/win32/d3d11_swapchain.h
modules/video_output/win32/d3d11_tonemap.h
modules/video_output/win32/d3d_dynamic_shader.h
modules/video_output/win32/d3d_shaders.h
modules/video_output/win32/dxgi_swapchain.h
modules/video_output/win32/events.h
modules/video_output/win32/sensors.h
modules/video_output/win32/win32touch.h
modules/video_output/xcb/events.h
modules/video_output/xcb/keysym.h
modules/video_output/xcb/pictures.h
modules/video_output/xcb/vlc_xkb.h
modules/video_output/xcb/xcb_keysym.h
modules/visualization/cyclic_buffer.h
modules/visualization/visual/fft.h
modules/visualization/visual/visual.h
modules/visualization/visual/window.h
modules/visualization/visual/window_presets.h
)

if(HAVE_GL)
list(APPEND vlcmodules_PRIVATE_HEADERS
     modules/video_output/opengl/egl_display.h
     modules/video_output/opengl/filter_priv.h
     modules/video_output/opengl/filters.h
     modules/video_output/opengl/gl_api.h
     modules/video_output/opengl/gl_common.h
     modules/video_output/opengl/gl_scale.h
     modules/video_output/opengl/gl_util.h
     modules/video_output/opengl/importer_priv.h
     modules/video_output/opengl/importer.h
     modules/video_output/opengl/interop.h
     modules/video_output/opengl/picture.h
     modules/video_output/opengl/renderer.h
     modules/video_output/opengl/sampler.h
     modules/video_output/opengl/sub_renderer.h
     modules/video_output/opengl/vout_helper.h
)
endif()

set(vlcmodules_SOURCES
# modules/access/alsa.c
# modules/access/amt.c
# modules/access/avio.c
# modules/access/bluray.c
# modules/access/cache.c
# modules/access/cdda.c
# modules/access/concat.c
# modules/access/data.c
# modules/access/dc1394.c
# modules/access/decklink.cpp
# modules/access/directory.c
# modules/access/dcp/dcp.cpp
# modules/access/dcp/dcpdecrypt.cpp
# modules/access/dcp/dcpparser.cpp
# modules/access/dshow/crossbar.cpp
# modules/access/dshow/dshow.cpp
# modules/access/dshow/filter.cpp
# modules/access/dsm/access.c
# modules/access/dsm/sd.c
# modules/access/dtv/access.c
# modules/access/dtv/bdagraph.cpp
# modules/access/dtv/en50221.c
# modules/access/dtv/linux.c
# modules/access/dv.c
# modules/access/dvb/access.c
# modules/access/dvb/linux_dvb.c
# modules/access/dvb/scan.c
# modules/access/dvb/scan_list.c
# modules/access/dvdnav.c
# modules/access/dvdread.c
# modules/access/emjsfile.c
# modules/access/file.c
# modules/access/fs.c
# modules/access/ftp.c
# modules/access/gopher.c
# modules/access/http/access.c
# modules/access/http/chunked.c
# modules/access/http/chunked_test.c
# modules/access/http/connmgr.c
# modules/access/http/file.c
# modules/access/http/file_test.c
# modules/access/http/h1conn.c
# modules/access/http/h1conn_test.c
# modules/access/http/h2conn.c
# modules/access/http/h2conn_test.c
# modules/access/http/h2frame.c
# modules/access/http/h2frame_test.c
# modules/access/http/h2output.c
# modules/access/http/h2output_test.c
# modules/access/http/hpack.c
# modules/access/http/hpackenc.c
# modules/access/http/live.c
# modules/access/http/message.c
# modules/access/http/message_test.c
# modules/access/http/outfile.c
# modules/access/http/ports.c
# modules/access/http/resource.c
# modules/access/http/tunnel.c
# modules/access/http/tunnel_test.c
# modules/access/http.c
# modules/access/idummy.c
# modules/access/imem-access.c
# modules/access/imem.c
# modules/access/jack.c
# modules/access/live555.cpp
# modules/access/linsys/linsys_hdsdi.c
# modules/access/linsys/linsys_sdi.c
# modules/access/mms/asf.c
# modules/access/mms/buffer.c
# modules/access/mms/mms.c
# modules/access/mms/mmsh.c
# modules/access/mms/mmstu.c
# modules/access/mtp.c
# modules/access/nfs.c
# modules/access/oss.c
# modules/access/pulse.c
# modules/access/rdp.c
# modules/access/rist.c
# modules/access/rtp/ac3.c
# modules/access/rtp/datagram.c
# modules/access/rtp/h264.c
# modules/access/rtp/h265.c
# modules/access/rtp/input.c
# modules/access/rtp/mpeg12.c
# modules/access/rtp/opus.c
# modules/access/rtp/pcm.c
# modules/access/rtp/raw.c
# modules/access/rtp/rtp.c
# modules/access/rtp/rtpfmt.c
# modules/access/rtp/sdp.c
# modules/access/rtp/session.c
# modules/access/rtp/srtp.c
# modules/access/rtp/test/rtpfmt.c
# modules/access/rtp/test/sdp.c
# modules/access/rtp/test/srtp-aes.c
# modules/access/rtp/test/srtp-recv.c
# modules/access/rtp/xiph.c
# modules/access/samba.c
# modules/access/satip.c
# modules/access/screen/mac.c
# modules/access/screen/screen.c
# modules/access/screen/dxgi.cpp
# modules/access/screen/wayland.c
# modules/access/screen/win32.c
# modules/access/screen/xcb.c
# modules/access/sdi.c
# modules/access/sdp.c
# modules/access/sftp.c
# modules/access/shm.c
# modules/access/smb2.c
# modules/access/srt.c
# modules/access/srt_common.c
# modules/access/tcp.c
# modules/access/timecode.c
# modules/access/udp.c
# modules/access/unc.c
# modules/access/v4l2/access.c
# modules/access/v4l2/buffers.c
# modules/access/v4l2/controls.c
# modules/access/v4l2/demux.c
# modules/access/v4l2/lib.c
# modules/access/v4l2/radio.c
# modules/access/v4l2/v4l2.c
# modules/access/v4l2/vbi.c
# modules/access/v4l2/video.c
# modules/access/vcd/cdrom.c
# modules/access/vcd/vcd.c
# modules/access/vdr.c
# modules/access/vnc.c
# modules/access/wasapi.c
# modules/access_output/dummy.c
# modules/access_output/file.c
# modules/access_output/http-put.c
# modules/access_output/http.c
# modules/access_output/livehttp.c
# modules/access_output/rist.c
# modules/access_output/shout.c
# modules/access_output/srt.c

modules/audio_filter/audiobargraph_a.c
modules/audio_filter/center.c
modules/audio_filter/channel_mixer/dolby.c
modules/audio_filter/channel_mixer/headphone.c
modules/audio_filter/channel_mixer/mono.c
modules/audio_filter/channel_mixer/remap.c
modules/audio_filter/channel_mixer/simple.c
# modules/audio_filter/channel_mixer/spatialaudio.cpp
modules/audio_filter/channel_mixer/trivial.c
modules/audio_filter/chorus_flanger.c
modules/audio_filter/compressor.c
modules/audio_filter/converter/format.c
modules/audio_filter/converter/tospdif.c
modules/audio_filter/equalizer.c
modules/audio_filter/gain.c
modules/audio_filter/karaoke.c
# modules/audio_filter/libebur128.c
modules/audio_filter/normvol.c
modules/audio_filter/param_eq.c
# modules/audio_filter/resampler/soxr.c
# modules/audio_filter/resampler/speex.c
# modules/audio_filter/resampler/src.c
modules/audio_filter/resampler/ugly.c
# modules/audio_filter/rnnoise.c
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
# modules/audio_output/adummy.c
# modules/audio_output/alsa.c
# modules/audio_output/amem.c
# modules/audio_output/android/aaudio.c
# modules/audio_output/android/audioformat_jni.c
# modules/audio_output/android/audiotrack.c
# modules/audio_output/android/device.c
# modules/audio_output/android/dynamicsprocessing_jni.c
# modules/audio_output/android/opensles.c
# modules/audio_output/apple/auhal.c
# modules/audio_output/apple/channel_layout.c
# modules/audio_output/apple/coreaudio_common.c
# modules/audio_output/file.c
# modules/audio_output/jack.c
# modules/audio_output/kai.c
# modules/audio_output/mmdevice.c
# modules/audio_output/oss.c
# modules/audio_output/pulse.c
# modules/audio_output/sndio.c
# modules/audio_output/vlcpulse.c
# modules/audio_output/wasapi.c
# modules/audio_output/waveout.c
# modules/audio_output/winstore.c
# modules/codec/a52.c
# modules/codec/adpcm.c
# modules/codec/aes3.c
# modules/codec/alpha_d3d11.cpp
# modules/codec/aom.c
# modules/codec/araw.c
# modules/codec/arib/aribsub.c
# modules/codec/arib/libaribcaption.c
# modules/codec/atsc_a65.c
# modules/codec/audiotoolbox_midi.c
# modules/codec/avcodec/audio.c
# modules/codec/avcodec/avcodec.c
# modules/codec/avcodec/chroma.c
# modules/codec/avcodec/d3d11va.c
# modules/codec/avcodec/directx_va.c
# modules/codec/avcodec/dxva2.c
# modules/codec/avcodec/dxva_blocklist.c
# modules/codec/avcodec/encoder.c
# modules/codec/avcodec/fourcc.c
# modules/codec/avcodec/subtitle.c
# modules/codec/avcodec/va.c
# modules/codec/avcodec/vaapi.c
# modules/codec/avcodec/va_surface.c
# modules/codec/avcodec/video.c
# modules/codec/bpg.c
# modules/codec/cc.c
# modules/codec/cdg.c
# modules/codec/cea708.c
# modules/codec/cvdsub.c
# modules/codec/daala.c
# modules/codec/dav1d.c
# modules/codec/davs2.c
# modules/codec/dca.c
# modules/codec/ddummy.c
# modules/codec/dmo/buffer.c
# modules/codec/dmo/dmo.c
# modules/codec/dvbsub.c
# modules/codec/edummy.c
# modules/codec/faad.c
# modules/codec/fdkaac.c
# modules/codec/flac.c
# modules/codec/fluidsynth.c
# modules/codec/g711.c
# modules/codec/gstreamer/fourcc.c
# modules/codec/gstreamer/gstcopypicture.c
# modules/codec/gstreamer/gstdecode.c
# modules/codec/gstreamer/gstvlcpictureplaneallocator.c
# modules/codec/gstreamer/gstvlcvideopool.c
# modules/codec/gstreamer/gstvlcvideosink.c
# modules/codec/hxxx_helper.c
# modules/codec/hxxx_helper_testdec.c
# modules/codec/jpeg.c
# modules/codec/kate.c
# modules/codec/libass.c
# modules/codec/libmpeg2.c
# modules/codec/lpcm.c
# modules/codec/mad.c
# modules/codec/mft.cpp
# modules/codec/mft_d3d.cpp
# modules/codec/mft_d3d11.cpp
# modules/codec/mpg123.c
# modules/codec/oggspots.c
# modules/codec/omxil/mediacodec.c
# modules/codec/omxil/mediacodec_jni.c
# modules/codec/omxil/mediacodec_ndk.c
# modules/codec/omxil/omxil.c
# modules/codec/omxil/omxil_core.c
# modules/codec/omxil/qcom.c
# modules/codec/omxil/utils.c
# modules/codec/opus.c
# modules/codec/opus_header.c
# modules/codec/png.c
# modules/codec/qsv.c
# modules/codec/rav1e.c
# modules/codec/rawvideo.c
# modules/codec/rtp-rawvid.c
# modules/codec/rtpvideo.c
# modules/codec/schroedinger.c
# modules/codec/scte18.c
# modules/codec/scte27.c
# modules/codec/shine.c
# modules/codec/spdif.c
# modules/codec/speex.c
modules/codec/spudec/parse.c
modules/codec/spudec/spudec.c
# modules/codec/stl.c
# modules/codec/subsdec.c
# modules/codec/substx3g.c
# modules/codec/subsusf.c
# modules/codec/svcdsub.c
# modules/codec/svg.c
# modules/codec/synchro.c
# modules/codec/t140.c
# modules/codec/telx.c
# modules/codec/textst.c
# modules/codec/theora.c
# modules/codec/ttml/encttml.c
# modules/codec/ttml/genttml.c
# modules/codec/ttml/substtml.c
# modules/codec/ttml/ttml.c
# modules/codec/twolame.c
# modules/codec/uleaddvaudio.c
# modules/codec/videotoolbox/decoder.c
# modules/codec/videotoolbox/dpb.c
# modules/codec/videotoolbox/dpb_test.c
# modules/codec/videotoolbox/encoder.c
# modules/codec/videotoolbox/pacer.c
# modules/codec/vorbis.c
# modules/codec/vpx.c
# modules/codec/vpx_alpha.c
# modules/codec/vt_utils.c
# modules/codec/webvtt/css_parser.c
# modules/codec/webvtt/css_style.c
# modules/codec/webvtt/css_test.c
# modules/codec/webvtt/encvtt.c
# modules/codec/webvtt/subsvtt.c
# modules/codec/webvtt/webvtt.c
# modules/codec/x264.c
# modules/codec/x265.c
# modules/codec/xwd.c
# modules/codec/zvbi.c
# modules/control/cli/cli.c
# modules/control/cli/player.c
# modules/control/cli/playlist.c
# modules/control/dbus/dbus.c
# modules/control/dbus/dbus_player.c
# modules/control/dbus/dbus_root.c
# modules/control/dbus/dbus_tracklist.c
# modules/control/dummy.c
# modules/control/gestures.c
# modules/control/globalhotkeys/win32.c
# modules/control/globalhotkeys/xcb.c
# modules/control/hotkeys.c
# modules/control/lirc.c
# modules/control/motionlib.c
# modules/control/netsync.c
# modules/control/ntservice.c
# modules/control/win_msg.c
# modules/demux/aiff.c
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
modules/demux/adaptive/ID.cpp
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
modules/demux/adaptive/PlaylistManager.cpp
modules/demux/adaptive/plumbing/CommandsQueue.cpp
modules/demux/adaptive/plumbing/Demuxer.cpp
modules/demux/adaptive/plumbing/FakeESOut.cpp
modules/demux/adaptive/plumbing/FakeESOutID.cpp
modules/demux/adaptive/plumbing/SourceStream.cpp
modules/demux/adaptive/SegmentTracker.cpp
modules/demux/adaptive/SharedResources.cpp
modules/demux/adaptive/StreamFormat.cpp
modules/demux/adaptive/Streams.cpp
modules/demux/adaptive/test/logic/BufferingLogic.cpp
modules/demux/adaptive/test/playlist/Inheritables.cpp
modules/demux/adaptive/test/playlist/M3U8.cpp
modules/demux/adaptive/test/playlist/SegmentBase.cpp
modules/demux/adaptive/test/playlist/SegmentList.cpp
modules/demux/adaptive/test/playlist/SegmentTemplate.cpp
modules/demux/adaptive/test/playlist/SegmentTimeline.cpp
modules/demux/adaptive/test/playlist/TemplatedUri.cpp
modules/demux/adaptive/test/plumbing/CommandsQueue.cpp
modules/demux/adaptive/test/plumbing/FakeEsOut.cpp
modules/demux/adaptive/test/SegmentTracker.cpp
modules/demux/adaptive/test/test.cpp
modules/demux/adaptive/test/tools/Conversions.cpp
modules/demux/adaptive/tools/Conversions.cpp
modules/demux/adaptive/tools/FormatNamespace.cpp
modules/demux/adaptive/tools/Helper.cpp
modules/demux/adaptive/tools/Retrieve.cpp
modules/demux/adaptive/xml/DOMHelper.cpp
modules/demux/adaptive/xml/DOMParser.cpp
modules/demux/adaptive/xml/Namespaces.cpp
modules/demux/adaptive/xml/Node.cpp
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
modules/demux/hls/HLSManager.cpp
modules/demux/hls/HLSStreams.cpp
modules/demux/hls/playlist/HLSRepresentation.cpp
modules/demux/hls/playlist/HLSSegment.cpp
modules/demux/hls/playlist/M3U8.cpp
modules/demux/hls/playlist/Parser.cpp
modules/demux/hls/playlist/Tags.cpp
# modules/demux/mkv/chapters.cpp
# modules/demux/mkv/chapter_command.cpp
# modules/demux/mkv/demux.cpp
# modules/demux/mkv/Ebml_parser.cpp
# modules/demux/mkv/events.cpp
# modules/demux/mkv/matroska_segment.cpp
# modules/demux/mkv/matroska_segment_parse.cpp
# modules/demux/mkv/matroska_segment_seeker.cpp
# modules/demux/mkv/mkv.cpp
# modules/demux/mkv/stream_io_callback.cpp
# modules/demux/mkv/util.cpp
# modules/demux/mkv/virtual_segment.cpp
modules/demux/asf/asf.c
modules/demux/asf/asfpacket.c
modules/demux/asf/libasf.c
# modules/demux/au.c
# modules/demux/avformat/avformat.c
# modules/demux/avformat/demux.c
# modules/demux/avformat/mux.c
modules/demux/avi/avi.c
modules/demux/avi/libavi.c
# modules/demux/caf.c
# modules/demux/cdg.c
# modules/demux/demuxdump.c
# modules/demux/directory.c
# modules/demux/dmxmus.c
# modules/demux/filter/noseek.c
# modules/demux/flac.c
# modules/demux/gme.c
# modules/demux/hx.c
# modules/demux/image.c
modules/demux/json/json.c
# modules/demux/mjpeg.c
# modules/demux/mkv/vlc_colors.c
# modules/demux/mock.c
# modules/demux/mod.c
modules/demux/mp4/attachments.c
modules/demux/mp4/essetup.c
modules/demux/mp4/fragments.c
modules/demux/mp4/heif.c
modules/demux/mp4/libmp4.c
modules/demux/mp4/meta.c
modules/demux/mp4/mp4.c
# modules/demux/mpc.c
# modules/demux/mpeg/es.c
# modules/demux/mpeg/h26x.c
# modules/demux/mpeg/mpeg4_iod.c
# modules/demux/mpeg/mpgv.c
# modules/demux/mpeg/ps.c
# modules/demux/mpeg/sections.c
# modules/demux/mpeg/ts.c
# modules/demux/mpeg/ts_arib.c
# modules/demux/mpeg/ts_decoders.c
# modules/demux/mpeg/ts_hotfixes.c
# modules/demux/mpeg/ts_metadata.c
# modules/demux/mpeg/ts_pes.c
# modules/demux/mpeg/ts_pid.c
# modules/demux/mpeg/ts_psi.c
# modules/demux/mpeg/ts_psip.c
# modules/demux/mpeg/ts_psip_dvbpsi_fixes.c
# modules/demux/mpeg/ts_scte.c
# modules/demux/mpeg/ts_si.c
# modules/demux/mpeg/ts_sl.c
# modules/demux/mpeg/ts_streams.c
# modules/demux/nsv.c
# modules/demux/nuv.c
# modules/demux/ogg.c
# modules/demux/oggseek.c
# modules/demux/ogg_granule.c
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
# modules/demux/pva.c
# modules/demux/rawaud.c
# modules/demux/rawdv.c
# modules/demux/rawvid.c
# modules/demux/sid.cpp
# modules/demux/smf.c
modules/demux/smooth/mp4/SmoothIndexReader.cpp
modules/demux/smooth/playlist/CodecParameters.cpp
modules/demux/smooth/playlist/ForgedInitSegment.cpp
modules/demux/smooth/playlist/Manifest.cpp
modules/demux/smooth/playlist/MemoryChunk.cpp
modules/demux/smooth/playlist/QualityLevel.cpp
modules/demux/smooth/playlist/SmoothParser.cpp
modules/demux/smooth/playlist/SmoothSegment.cpp
modules/demux/smooth/SmoothManager.cpp
modules/demux/smooth/SmoothStream.cpp
# modules/demux/stl.c
# modules/demux/subtitle.c
# modules/demux/tta.c
# modules/demux/ttml.c
# modules/demux/ty.c
# modules/demux/vc1.c
# modules/demux/vobsub.c
# modules/demux/voc.c
# modules/demux/wav.c
# modules/demux/webvtt.c
# modules/demux/xa.c
# modules/demux/xiph_metadata.c
# modules/demux/xiph_test.c
# modules/gui/eject.c
# modules/gui/minimal_macosx/macosx.c
# modules/gui/ncurses.c
# modules/gui/qt/maininterface/compositor_wayland_module.c
# modules/gui/qt/dialogs/bookmarks/bookmarks.cpp
# modules/gui/qt/dialogs/dialogs/dialogmodel.cpp
# modules/gui/qt/dialogs/dialogs_provider.cpp
# modules/gui/qt/dialogs/epg/epg.cpp
# modules/gui/qt/dialogs/epg/EPGChannels.cpp
# modules/gui/qt/dialogs/epg/EPGItem.cpp
# modules/gui/qt/dialogs/epg/EPGProgram.cpp
# modules/gui/qt/dialogs/epg/EPGRuler.cpp
# modules/gui/qt/dialogs/epg/EPGView.cpp
# modules/gui/qt/dialogs/epg/EPGWidget.cpp
# modules/gui/qt/dialogs/errors/errors.cpp
# modules/gui/qt/dialogs/extended/extended.cpp
# modules/gui/qt/dialogs/extended/extended_panels.cpp
# modules/gui/qt/dialogs/extensions/extensions.cpp
# modules/gui/qt/dialogs/extensions/extensions_manager.cpp
# modules/gui/qt/dialogs/fingerprint/chromaprint.cpp
# modules/gui/qt/dialogs/fingerprint/fingerprintdialog.cpp
# modules/gui/qt/dialogs/firstrun/firstrunwizard.cpp
# modules/gui/qt/dialogs/gototime/gototime.cpp
# modules/gui/qt/dialogs/help/aboutmodel.cpp
# modules/gui/qt/dialogs/help/help.cpp
# modules/gui/qt/dialogs/mediainfo/info_panels.cpp
# modules/gui/qt/dialogs/mediainfo/info_widgets.cpp
# modules/gui/qt/dialogs/mediainfo/mediainfo.cpp
# modules/gui/qt/dialogs/messages/messages.cpp
# modules/gui/qt/dialogs/open/open.cpp
# modules/gui/qt/dialogs/open/openurl.cpp
# modules/gui/qt/dialogs/open/open_panels.cpp
# modules/gui/qt/dialogs/playlists/playlists.cpp
# modules/gui/qt/dialogs/plugins/addons_manager.cpp
# modules/gui/qt/dialogs/plugins/plugins.cpp
# modules/gui/qt/dialogs/podcast/podcast_configuration.cpp
# modules/gui/qt/dialogs/preferences/complete_preferences.cpp
# modules/gui/qt/dialogs/preferences/expert_model.cpp
# modules/gui/qt/dialogs/preferences/expert_view.cpp
# modules/gui/qt/dialogs/preferences/preferences.cpp
# modules/gui/qt/dialogs/preferences/preferences_widgets.cpp
# modules/gui/qt/dialogs/preferences/simple_preferences.cpp
# modules/gui/qt/dialogs/sout/convert.cpp
# modules/gui/qt/dialogs/sout/profile_selector.cpp
# modules/gui/qt/dialogs/sout/sout.cpp
# modules/gui/qt/dialogs/sout/sout_widgets.cpp
# modules/gui/qt/dialogs/toolbar/controlbar_profile.cpp
# modules/gui/qt/dialogs/toolbar/controlbar_profile_model.cpp
# modules/gui/qt/dialogs/vlm/vlm.cpp
# modules/gui/qt/maininterface/compositor.cpp
# modules/gui/qt/maininterface/compositor_accessibility.cpp
# modules/gui/qt/maininterface/compositor_common.cpp
# modules/gui/qt/maininterface/compositor_dcomp.cpp
# modules/gui/qt/maininterface/compositor_dcomp_acrylicsurface.cpp
# modules/gui/qt/maininterface/compositor_dummy.cpp
# modules/gui/qt/maininterface/compositor_wayland.cpp
# modules/gui/qt/maininterface/compositor_win7.cpp
# modules/gui/qt/maininterface/compositor_x11.cpp
# modules/gui/qt/maininterface/compositor_x11_renderclient.cpp
# modules/gui/qt/maininterface/compositor_x11_renderwindow.cpp
# modules/gui/qt/maininterface/compositor_x11_uisurface.cpp
# modules/gui/qt/maininterface/compositor_x11_utils.cpp
# modules/gui/qt/maininterface/interface_window_handler.cpp
# modules/gui/qt/maininterface/kwindowsystem_module.cpp
# modules/gui/qt/maininterface/mainctx.cpp
# modules/gui/qt/maininterface/mainctx_win32.cpp
# modules/gui/qt/maininterface/mainui.cpp
# modules/gui/qt/maininterface/videosurface.cpp
# modules/gui/qt/maininterface/video_window_handler.cpp
# modules/gui/qt/maininterface/win32windoweffects_module.cpp
# modules/gui/qt/medialibrary/medialib.cpp
# modules/gui/qt/medialibrary/mlalbum.cpp
# modules/gui/qt/medialibrary/mlalbummodel.cpp
# modules/gui/qt/medialibrary/mlalbumtrack.cpp
# modules/gui/qt/medialibrary/mlalbumtrackmodel.cpp
# modules/gui/qt/medialibrary/mlartist.cpp
# modules/gui/qt/medialibrary/mlartistmodel.cpp
# modules/gui/qt/medialibrary/mlbasemodel.cpp
# modules/gui/qt/medialibrary/mlbookmarkmodel.cpp
# modules/gui/qt/medialibrary/mlcustomcover.cpp
# modules/gui/qt/medialibrary/mlfolder.cpp
# modules/gui/qt/medialibrary/mlfoldersmodel.cpp
# modules/gui/qt/medialibrary/mlgenre.cpp
# modules/gui/qt/medialibrary/mlgenremodel.cpp
# modules/gui/qt/medialibrary/mlgroup.cpp
# modules/gui/qt/medialibrary/mlhelper.cpp
# modules/gui/qt/medialibrary/mlplaylist.cpp
# modules/gui/qt/medialibrary/mlplaylistlistmodel.cpp
# modules/gui/qt/medialibrary/mlplaylistmedia.cpp
# modules/gui/qt/medialibrary/mlplaylistmodel.cpp
# modules/gui/qt/medialibrary/mlqueryparams.cpp
# modules/gui/qt/medialibrary/mlrecentsmodel.cpp
# modules/gui/qt/medialibrary/mlrecentsvideomodel.cpp
# modules/gui/qt/medialibrary/mlthreadpool.cpp
# modules/gui/qt/medialibrary/mlurlmodel.cpp
# modules/gui/qt/medialibrary/mlvideo.cpp
# modules/gui/qt/medialibrary/mlvideofoldersmodel.cpp
# modules/gui/qt/medialibrary/mlvideogroupsmodel.cpp
# modules/gui/qt/medialibrary/mlvideomodel.cpp
# modules/gui/qt/medialibrary/thumbnailcollector.cpp
# modules/gui/qt/menus/custom_menus.cpp
# modules/gui/qt/menus/menus.cpp
# modules/gui/qt/menus/qml_menu_wrapper.cpp
# modules/gui/qt/network/devicesourceprovider.cpp
# modules/gui/qt/network/mediatreelistener.cpp
# modules/gui/qt/network/networkdevicemodel.cpp
# modules/gui/qt/network/networkmediamodel.cpp
# modules/gui/qt/network/networksourcesmodel.cpp
# modules/gui/qt/network/servicesdiscoverymodel.cpp
# modules/gui/qt/network/standardpathmodel.cpp
# modules/gui/qt/player/control_list_filter.cpp
# modules/gui/qt/player/control_list_model.cpp
# modules/gui/qt/player/delay_estimator.cpp
# modules/gui/qt/player/input_models.cpp
# modules/gui/qt/player/player_controlbar_model.cpp
# modules/gui/qt/player/player_controller.cpp
# modules/gui/qt/playlist/playlist_controller.cpp
# modules/gui/qt/playlist/playlist_item.cpp
# modules/gui/qt/playlist/playlist_model.cpp
# modules/gui/qt/qt.cpp
# modules/gui/qt/style/colorcontext.cpp
# modules/gui/qt/style/gtkthemeprovider/gtkthemeprovider.cpp
# modules/gui/qt/style/gtkthemeprovider/gtk_compat.cpp
# modules/gui/qt/style/gtkthemeprovider/gtk_util.cpp
# modules/gui/qt/style/gtkthemeprovider/nav_button_provider_gtk.cpp
# modules/gui/qt/style/systempalette.cpp
# modules/gui/qt/style/systempalettethemeprovider.cpp
# modules/gui/qt/style/windowsthemeprovider.cpp
# modules/gui/qt/tests/qml_test.cpp
# modules/gui/qt/tests/test_base_model.cpp
# modules/gui/qt/util/audio_device_model.cpp
# modules/gui/qt/util/base_model.cpp
# modules/gui/qt/util/color_scheme_model.cpp
# modules/gui/qt/util/color_svg_image_provider.cpp
# modules/gui/qt/util/covergenerator.cpp
# modules/gui/qt/util/csdbuttonmodel.cpp
# modules/gui/qt/util/dismiss_popup_event_filter.cpp
# modules/gui/qt/util/effects_image_provider.cpp
# modules/gui/qt/util/flickable_scroll_handler.cpp
# modules/gui/qt/util/imagehelper.cpp
# modules/gui/qt/util/imageluminanceextractor.cpp
# modules/gui/qt/util/item_key_event_filter.cpp
# modules/gui/qt/util/keyhelper.cpp
# modules/gui/qt/util/list_selection_model.cpp
# modules/gui/qt/util/navigation_history.cpp
# modules/gui/qt/util/qsgroundedrectangularimagenode.cpp
# modules/gui/qt/util/qt_dirs.cpp
# modules/gui/qt/util/registry.cpp
# modules/gui/qt/util/renderer_manager.cpp
# modules/gui/qt/util/soutchain.cpp
# modules/gui/qt/util/validators.cpp
# modules/gui/qt/util/varchoicemodel.cpp
# modules/gui/qt/util/variables.cpp
# modules/gui/qt/util/vlcaccess_image_provider.cpp
# modules/gui/qt/util/vlctick.cpp
# modules/gui/qt/util/workerthreadset.cpp
# modules/gui/qt/vlc-qt-check.cpp
# modules/gui/qt/widgets/native/animators.cpp
# modules/gui/qt/widgets/native/csdthemeimage.cpp
# modules/gui/qt/widgets/native/customwidgets.cpp
# modules/gui/qt/widgets/native/interface_widgets.cpp
# modules/gui/qt/widgets/native/mlfolderseditor.cpp
# modules/gui/qt/widgets/native/navigation_attached.cpp
# modules/gui/qt/widgets/native/qvlcframe.cpp
# modules/gui/qt/widgets/native/roundimage.cpp
# modules/gui/qt/widgets/native/searchlineedit.cpp
# modules/gui/qt/widgets/native/viewblockingrectangle.cpp
# modules/gui/skins2/commands/async_queue.cpp
# modules/gui/skins2/commands/cmd_add_item.cpp
# modules/gui/skins2/commands/cmd_audio.cpp
# modules/gui/skins2/commands/cmd_change_skin.cpp
# modules/gui/skins2/commands/cmd_dvd.cpp
# modules/gui/skins2/commands/cmd_fullscreen.cpp
# modules/gui/skins2/commands/cmd_input.cpp
# modules/gui/skins2/commands/cmd_layout.cpp
# modules/gui/skins2/commands/cmd_minimize.cpp
# modules/gui/skins2/commands/cmd_muxer.cpp
# modules/gui/skins2/commands/cmd_on_top.cpp
# modules/gui/skins2/commands/cmd_playlist.cpp
# modules/gui/skins2/commands/cmd_playtree.cpp
# modules/gui/skins2/commands/cmd_quit.cpp
# modules/gui/skins2/commands/cmd_resize.cpp
# modules/gui/skins2/commands/cmd_snapshot.cpp
# modules/gui/skins2/commands/cmd_vars.cpp
# modules/gui/skins2/controls/ctrl_button.cpp
# modules/gui/skins2/controls/ctrl_checkbox.cpp
# modules/gui/skins2/controls/ctrl_generic.cpp
# modules/gui/skins2/controls/ctrl_image.cpp
# modules/gui/skins2/controls/ctrl_list.cpp
# modules/gui/skins2/controls/ctrl_move.cpp
# modules/gui/skins2/controls/ctrl_radialslider.cpp
# modules/gui/skins2/controls/ctrl_resize.cpp
# modules/gui/skins2/controls/ctrl_slider.cpp
# modules/gui/skins2/controls/ctrl_text.cpp
# modules/gui/skins2/controls/ctrl_tree.cpp
# modules/gui/skins2/controls/ctrl_video.cpp
# modules/gui/skins2/events/evt_input.cpp
# modules/gui/skins2/events/evt_key.cpp
# modules/gui/skins2/events/evt_mouse.cpp
# modules/gui/skins2/events/evt_scroll.cpp
# modules/gui/skins2/events/evt_special.cpp
# modules/gui/skins2/os2/os2_dragdrop.cpp
# modules/gui/skins2/os2/os2_factory.cpp
# modules/gui/skins2/os2/os2_graphics.cpp
# modules/gui/skins2/os2/os2_loop.cpp
# modules/gui/skins2/os2/os2_popup.cpp
# modules/gui/skins2/os2/os2_timer.cpp
# modules/gui/skins2/os2/os2_tooltip.cpp
# modules/gui/skins2/os2/os2_window.cpp
# modules/gui/skins2/parser/builder.cpp
# modules/gui/skins2/parser/expr_evaluator.cpp
# modules/gui/skins2/parser/interpreter.cpp
# modules/gui/skins2/parser/skin_parser.cpp
# modules/gui/skins2/parser/xmlparser.cpp
# modules/gui/skins2/src/anchor.cpp
# modules/gui/skins2/src/anim_bitmap.cpp
# modules/gui/skins2/src/art_manager.cpp
# modules/gui/skins2/src/bitmap_font.cpp
# modules/gui/skins2/src/dialogs.cpp
# modules/gui/skins2/src/file_bitmap.cpp
# modules/gui/skins2/src/fsc_window.cpp
# modules/gui/skins2/src/ft2_bitmap.cpp
# modules/gui/skins2/src/ft2_font.cpp
# modules/gui/skins2/src/generic_bitmap.cpp
# modules/gui/skins2/src/generic_layout.cpp
# modules/gui/skins2/src/generic_window.cpp
# modules/gui/skins2/src/ini_file.cpp
# modules/gui/skins2/src/logger.cpp
# modules/gui/skins2/src/os_factory.cpp
# modules/gui/skins2/src/popup.cpp
# modules/gui/skins2/src/scaled_bitmap.cpp
# modules/gui/skins2/src/skin_main.cpp
# modules/gui/skins2/src/theme.cpp
# modules/gui/skins2/src/theme_loader.cpp
# modules/gui/skins2/src/theme_repository.cpp
# modules/gui/skins2/src/tooltip.cpp
# modules/gui/skins2/src/top_window.cpp
# modules/gui/skins2/src/var_manager.cpp
# modules/gui/skins2/src/vlcproc.cpp
# modules/gui/skins2/src/vout_manager.cpp
# modules/gui/skins2/src/vout_window.cpp
# modules/gui/skins2/src/window_manager.cpp
# modules/gui/skins2/utils/bezier.cpp
# modules/gui/skins2/utils/fsm.cpp
# modules/gui/skins2/utils/position.cpp
# modules/gui/skins2/utils/ustring.cpp
# modules/gui/skins2/utils/var_bool.cpp
# modules/gui/skins2/utils/var_list.cpp
# modules/gui/skins2/utils/var_percent.cpp
# modules/gui/skins2/utils/var_string.cpp
# modules/gui/skins2/utils/var_text.cpp
# modules/gui/skins2/utils/var_tree.cpp
# modules/gui/skins2/vars/equalizer.cpp
# modules/gui/skins2/vars/playtree.cpp
# modules/gui/skins2/vars/time.cpp
# modules/gui/skins2/vars/volume.cpp
# modules/gui/skins2/win32/win32_dragdrop.cpp
# modules/gui/skins2/win32/win32_factory.cpp
# modules/gui/skins2/win32/win32_graphics.cpp
# modules/gui/skins2/win32/win32_loop.cpp
# modules/gui/skins2/win32/win32_popup.cpp
# modules/gui/skins2/win32/win32_timer.cpp
# modules/gui/skins2/win32/win32_tooltip.cpp
# modules/gui/skins2/win32/win32_window.cpp
# modules/gui/skins2/x11/x11_display.cpp
# modules/gui/skins2/x11/x11_dragdrop.cpp
# modules/gui/skins2/x11/x11_factory.cpp
# modules/gui/skins2/x11/x11_graphics.cpp
# modules/gui/skins2/x11/x11_loop.cpp
# modules/gui/skins2/x11/x11_popup.cpp
# modules/gui/skins2/x11/x11_timer.cpp
# modules/gui/skins2/x11/x11_tooltip.cpp
# modules/gui/skins2/x11/x11_window.cpp
# modules/gui/skins2/src/ft2_err.c
# modules/hw/amf/amf_helper.c
# modules/hw/d3d11/d3d11_deinterlace.c
# modules/hw/d3d11/d3d11_device.c
# modules/hw/d3d11/d3d11_decoder.cpp
# modules/hw/d3d11/d3d11_filters.c
# modules/hw/d3d11/d3d11_processor.c
# modules/hw/d3d11/d3d11_surface.c
# modules/hw/d3d9/d3d9_device.c
# modules/hw/d3d9/d3d9_filters.c
# modules/hw/d3d9/dxa9.c
# modules/hw/d3d9/dxva2_deinterlace.c
# modules/hw/mmal/codec.c
# modules/hw/mmal/converter.c
# modules/hw/mmal/decoder_device.c
# modules/hw/mmal/deinterlace.c
# modules/hw/mmal/mmal_cma.c
# modules/hw/mmal/mmal_picture.c
# modules/hw/mmal/subpic.c
# modules/hw/mmal/vout.c
# modules/hw/nvdec/chroma.c
# modules/hw/nvdec/hw_pool.c
# modules/hw/nvdec/nvdec.c
# modules/hw/nvdec/nvdec_gl.c
# modules/hw/vaapi/chroma.c
# modules/hw/vaapi/decoder_device.c
# modules/hw/vaapi/filters.c
# modules/hw/vaapi/vlc_vaapi.c
# modules/hw/vdpau/adjust.c
# modules/hw/vdpau/avcodec.c
# modules/hw/vdpau/chroma.c
# modules/hw/vdpau/deinterlace.c
# modules/hw/vdpau/device.c
# modules/hw/vdpau/picture.c
# modules/hw/vdpau/sharpen.c
# modules/hw/vdpau/vlc_vdpau.c
# modules/isa/aarch64/simd/deinterlace.c
# modules/isa/aarch64/sve/deinterlace.c
# modules/isa/arm/neon/chroma_yuv.c
# modules/isa/arm/neon/deinterlace.c
# modules/isa/arm/neon/volume.c
# modules/isa/arm/neon/yuv_rgb.c
# modules/isa/arm/simd/deinterlace.c
# modules/isa/riscv/deinterlace.c
# modules/isa/riscv/mixer.c
# modules/isa/riscv/transform.c
# modules/keystore/file.c
# modules/keystore/file_crypt_android.c
# modules/keystore/file_crypt_win32.c
# modules/keystore/kwallet.c
# modules/keystore/list_util.c
# modules/keystore/memory.c
# modules/keystore/secret.c
# modules/logger/android.c
# modules/logger/console.c
# modules/logger/emscripten.c
# modules/logger/file.c
# modules/logger/journal.c
# modules/logger/json.c
# modules/logger/syslog.c
# modules/lua/extension.c
# modules/lua/extension_thread.c
# modules/lua/intf.c
# modules/lua/libs/configuration.c
# modules/lua/libs/dialog.c
# modules/lua/libs/equalizer.c
# modules/lua/libs/errno.c
# modules/lua/libs/gettext.c
# modules/lua/libs/httpd.c
# modules/lua/libs/input.c
# modules/lua/libs/io.c
# modules/lua/libs/medialibrary.c
# modules/lua/libs/messages.c
# modules/lua/libs/misc.c
# modules/lua/libs/net.c
# modules/lua/libs/objects.c
# modules/lua/libs/osd.c
# modules/lua/libs/playlist.c
# modules/lua/libs/rand.c
# modules/lua/libs/renderers.c
# modules/lua/libs/sd.c
# modules/lua/libs/stream.c
# modules/lua/libs/strings.c
# modules/lua/libs/variables.c
# modules/lua/libs/video.c
# modules/lua/libs/vlm.c
# modules/lua/libs/volume.c
# modules/lua/libs/win.c
# modules/lua/libs/xml.c
# modules/lua/meta.c
# modules/lua/services_discovery.c
# modules/lua/stream_filter.c
# modules/lua/vlc.c
modules/meta_engine/folder.c
# modules/meta_engine/taglib.cpp
modules/misc/addons/fsstorage.c
modules/misc/addons/vorepository.c
# modules/misc/audioscrobbler.c
# modules/misc/fingerprinter.c
# modules/misc/gnutls.c
# modules/misc/inhibit/dbus.c
# modules/misc/inhibit/iokit-inhibit.c
# modules/misc/inhibit/wl-idle-inhibit.c
# modules/misc/inhibit/xdg.c
# modules/misc/medialibrary/entities.cpp
# modules/misc/medialibrary/fs/device.cpp
# modules/misc/medialibrary/fs/devicelister.cpp
# modules/misc/medialibrary/fs/directory.cpp
# modules/misc/medialibrary/fs/file.cpp
# modules/misc/medialibrary/fs/fs.cpp
# modules/misc/medialibrary/fs/util.cpp
# modules/misc/medialibrary/medialibrary.cpp
# modules/misc/medialibrary/MetadataExtractor.cpp
# modules/misc/medialibrary/Thumbnailer.cpp
modules/misc/playlist/export.c
modules/misc/playlist/html.c
modules/misc/playlist/m3u.c
modules/misc/playlist/xspf.c
# modules/misc/securetransport.c
# modules/misc/stats.c
# modules/misc/xml/libxml.c
modules/mux/asf.c
modules/mux/avi.c
modules/mux/dummy.c
modules/mux/extradata.c
modules/mux/mp4/libmp4mux.c
modules/mux/mp4/mp4.c
# modules/mux/mpeg/csa.c
modules/mux/mpeg/pes.c
modules/mux/mpeg/ps.c
modules/mux/mpeg/repack.c
# modules/mux/mpeg/tables.c
# modules/mux/mpeg/ts.c
# modules/mux/mpeg/tsutil.c
modules/mux/mpjpeg.c
# modules/mux/ogg.c
modules/mux/wav.c
modules/mux/webvtt.c
# modules/notify/notify.c
modules/packetizer/a52.c
modules/packetizer/av1.c
modules/packetizer/av1_obu.c
# modules/packetizer/avparser.c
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
# modules/services_discovery/avahi.c
# modules/services_discovery/microdns.c
# modules/services_discovery/mtp.c
# modules/services_discovery/os2drive.c
modules/services_discovery/podcast.c
# modules/services_discovery/pulse.c
# modules/services_discovery/sap.c
# modules/services_discovery/udev.c
# modules/services_discovery/udisks.c
# modules/services_discovery/upnp-wrapper.cpp
# modules/services_discovery/upnp.cpp
# modules/services_discovery/windrive.c
# modules/services_discovery/winvolumes.c
# modules/services_discovery/xcb_apps.c
modules/spu/audiobargraph_v.c
modules/spu/dynamicoverlay/dynamicoverlay.c
modules/spu/dynamicoverlay/dynamicoverlay_buffer.c
modules/spu/dynamicoverlay/dynamicoverlay_commands.c
modules/spu/dynamicoverlay/dynamicoverlay_queue.c
modules/spu/logo.c
modules/spu/marq.c
modules/spu/mosaic.c
modules/spu/rss.c
modules/spu/subsdelay.c
# modules/stream_extractor/archive.c
modules/stream_filter/accesstweaks.c
modules/stream_filter/adf.c
# modules/stream_filter/aribcam.c
modules/stream_filter/cache_read.c
# modules/stream_filter/decomp.c
modules/stream_filter/hds/hds.c
modules/stream_filter/prefetch.c
modules/stream_filter/record.c
modules/stream_filter/skiptags.c
modules/stream_out/autodel.c
modules/stream_out/bridge.c
# modules/stream_out/chromaprint.c
# modules/stream_out/chromecast/cast.cpp
# modules/stream_out/chromecast/chromecast_communication.cpp
# modules/stream_out/chromecast/chromecast_ctrl.cpp
# modules/stream_out/chromecast/chromecast_demux.cpp
modules/stream_out/cycle.c
# modules/stream_out/dlna/dlna.cpp
modules/stream_out/delay.c
modules/stream_out/display.c
modules/stream_out/dummy.c
modules/stream_out/duplicate.c
modules/stream_out/es.c
modules/stream_out/gather.c
modules/stream_out/hls/codecs.c
modules/stream_out/hls/hls.c
modules/stream_out/hls/segments.c
modules/stream_out/hls/storage.c
modules/stream_out/hls/subtitles_segmenter.c
modules/stream_out/hls/variant_maps.c
modules/stream_out/mosaic_bridge.c
modules/stream_out/record.c
modules/stream_out/rtcp.c
modules/stream_out/rtp.c
modules/stream_out/rtpfmt.c
modules/stream_out/rtsp.c
# modules/stream_out/sdp_helper.c
# modules/stream_out/setid.c
modules/stream_out/smem.c
modules/stream_out/standard.c
modules/stream_out/stats.c
modules/stream_out/trace.c
modules/stream_out/renderer_common.cpp
# modules/stream_out/sdi/AES3Audio.cpp
# modules/stream_out/sdi/Ancillary.cpp
# modules/stream_out/sdi/DBMHelper.cpp
# modules/stream_out/sdi/DBMSDIOutput.cpp
# modules/stream_out/sdi/SDIAudioMultiplex.cpp
# modules/stream_out/sdi/SDIGenerator.cpp
# modules/stream_out/sdi/sdiout.cpp
# modules/stream_out/sdi/SDIOutput.cpp
# modules/stream_out/sdi/SDIStream.cpp
# modules/stream_out/sdi/V210.cpp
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
# modules/text_renderer/freetype/fonts/android.c
# modules/text_renderer/freetype/fonts/darwin.c
# modules/text_renderer/freetype/fonts/dwrite.cpp
# modules/text_renderer/freetype/fonts/fontconfig.c
# modules/text_renderer/freetype/fonts/win32.c
# modules/text_renderer/freetype/freetype.c
# modules/text_renderer/freetype/ftcache.c
# modules/text_renderer/freetype/lru.c
# modules/text_renderer/freetype/platform_fonts.c
# modules/text_renderer/freetype/text_layout.c
# modules/text_renderer/sapi.cpp
# modules/text_renderer/svg.c
modules/text_renderer/tdummy.c
modules/video_chroma/chain.c
modules/video_chroma/copy.c
# modules/video_chroma/cvpx.c
# modules/video_chroma/d3d9_fmt.c
# modules/video_chroma/dxgi_fmt.c
# modules/video_chroma/grey_yuv.c
# modules/video_chroma/gst_mem.c
# modules/video_chroma/i420_nv12.c
# modules/video_chroma/i420_rgb.c
# modules/video_chroma/i420_rgb16.c
# modules/video_chroma/i420_rgb16_x86.c
# modules/video_chroma/i420_rgb8.c
# modules/video_chroma/i420_yuy2.c
# modules/video_chroma/i422_i420.c
# modules/video_chroma/i422_yuy2.c
modules/video_chroma/orient.c
# modules/video_chroma/rv32.c
# modules/video_chroma/swscale.c
# modules/video_chroma/yuvp.c
# modules/video_chroma/yuy2_i420.c
# modules/video_chroma/yuy2_i422.c
modules/video_filter/adjust.c
modules/video_filter/adjust_sat_hue.c
modules/video_filter/alphamask.c
# modules/video_filter/amf_vqenhancer.c
modules/video_filter/anaglyph.c
modules/video_filter/antiflicker.c
modules/video_filter/ball.c
modules/video_filter/blendbench.c
modules/video_filter/blend.cpp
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
# modules/video_filter/deinterlace/glblend.c
modules/video_filter/deinterlace/helpers.c
modules/video_filter/deinterlace/merge.c
modules/video_filter/edgedetection.c
# modules/video_filter/egl_pbuffer.c
# modules/video_filter/egl_surfacetexture.c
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
# modules/video_filter/opencv_example.cpp
# modules/video_filter/opencv_wrapper.c
# modules/video_filter/opengl.c
modules/video_filter/posterize.c
# modules/video_filter/postproc.c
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
# modules/video_output/android/display.c
# modules/video_output/android/env.c
# modules/video_output/android/utils.c
# modules/video_output/android/window.c
# modules/video_output/caca.c
# modules/video_output/drawable_os2.c
# modules/video_output/drm/buffers.c
# modules/video_output/drm/display.c
# modules/video_output/drm/fourcc.c
# modules/video_output/drm/planes.c
# modules/video_output/flaschen.c
# modules/video_output/glx.c
# modules/video_output/kms.c
# modules/video_output/kva.c
# modules/video_output/libplacebo/display.c
# modules/video_output/libplacebo/instance.c
# modules/video_output/libplacebo/instance_opengl.c
# modules/video_output/libplacebo/instance_vulkan.c
# modules/video_output/libplacebo/utils.c
# modules/video_output/opengl/display.c
# modules/video_output/opengl/egl.c
# modules/video_output/opengl/egl_display.c
# modules/video_output/opengl/egl_display_gbm.c
# modules/video_output/opengl/egl_display_generic.c
# modules/video_output/opengl/egl_gbm.c
# modules/video_output/opengl/filter.c
# modules/video_output/opengl/filters.c
# modules/video_output/opengl/filter_draw.c
# modules/video_output/opengl/filter_mock.c
# modules/video_output/opengl/gl_api.c
# modules/video_output/opengl/gl_util.c
# modules/video_output/opengl/importer.c
# modules/video_output/opengl/interop.c
# modules/video_output/opengl/interop_android.c
# modules/video_output/opengl/interop_dxva2.c
# modules/video_output/opengl/interop_gst_mem.c
# modules/video_output/opengl/interop_sw.c
# modules/video_output/opengl/interop_vaapi.c
# modules/video_output/opengl/interop_vdpau.c
# modules/video_output/opengl/picture.c
# modules/video_output/opengl/pl_scale.c
# modules/video_output/opengl/renderer.c
# modules/video_output/opengl/sampler.c
# modules/video_output/opengl/sub_renderer.c
# modules/video_output/opengl/vout_helper.c
modules/video_output/splitter.c
modules/video_output/vdummy.c
# modules/video_output/vgl.c
modules/video_output/vmem.c
# modules/video_output/vulkan/platform.c
# modules/video_output/vulkan/platform_android.c
# modules/video_output/vulkan/platform_win32.c
# modules/video_output/vulkan/platform_xcb.c
# modules/video_output/wayland/input.c
# modules/video_output/wayland/output.c
# modules/video_output/wayland/registry.c
# modules/video_output/wayland/shm.c
# modules/video_output/wayland/vulkan.c
# modules/video_output/wayland/xdg-shell.c
modules/video_output/wdummy.c
modules/video_output/wextern.c
# modules/video_output/decklink.cpp
# modules/video_output/win32/d3d11_quad.cpp
# modules/video_output/win32/d3d11_scaler.cpp
# modules/video_output/win32/d3d11_shaders.cpp
# modules/video_output/win32/d3d11_swapchain.cpp
# modules/video_output/win32/d3d11_tonemap.cpp
# modules/video_output/win32/direct3d11.cpp
# modules/video_output/win32/dxgi_swapchain.cpp
# modules/video_output/win32/sensors.cpp
# modules/video_output/win32/common.c
# modules/video_output/win32/d3d_dynamic_shader.c
# modules/video_output/win32/d3d_shaders.c
# modules/video_output/win32/direct3d9.c
# modules/video_output/win32/drawable.c
# modules/video_output/win32/events.c
# modules/video_output/win32/glwin32.c
# modules/video_output/win32/inhibit.c
# modules/video_output/win32/wgl.c
# modules/video_output/win32/win32touch.c
# modules/video_output/win32/window.c
# modules/video_output/win32/wingdi.c
# modules/video_output/window_os2.c
# modules/video_output/xcb/events.c
# modules/video_output/xcb/keysym.c
# modules/video_output/xcb/pictures.c
# modules/video_output/xcb/render.c
# modules/video_output/xcb/window.c
# modules/video_output/xcb/x11.c
# modules/video_output/xcb/xkb.c
modules/video_output/yuv.c
modules/video_splitter/clone.c
modules/video_splitter/panoramix.c
modules/video_splitter/wall.c
# modules/visualization/glspectrum.c
# modules/visualization/goom.c
# modules/visualization/projectm.cpp
# modules/visualization/vsxu.cpp
# modules/visualization/visual/effects.c
# modules/visualization/visual/fft.c
# modules/visualization/visual/visual.c
# modules/visualization/visual/window.c
)

find_package(ZLIB)
find_package(LibXml2)
if(LIBXML2_FOUND)
    list(APPEND vlcmodules_SOURCES modules/misc/xml/libxml.c)
endif()
find_package(Curses)

find_package(Matroska)
if(MATROSKA_FOUND)
list(APPEND vlcmodules_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/demux/mkv/chapter_command.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/demux/mkv/Ebml_parser.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/demux/mkv/matroska_segment_parse.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/demux/mkv/stream_io_callback.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/demux/mkv/chapters.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/demux/mkv/events.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/demux/mkv/matroska_segment_seeker.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/demux/mkv/util.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/demux/mkv/demux.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/demux/mkv/matroska_segment.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/demux/mkv/mkv.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/demux/mkv/virtual_segment.cpp
)
endif()

if(BISON_FOUND AND FLEX_FOUND)
list(APPEND vlcmodules_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/demux/ttml.c
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/codec/ttml/encttml.c
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/codec/ttml/genttml.c
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/codec/ttml/substtml.c
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/codec/ttml/ttml.c
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/codec/webvtt/css_parser.c
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/codec/webvtt/css_style.c
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/codec/webvtt/encvtt.c
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/codec/webvtt/subsvtt.c
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/codec/webvtt/webvtt.c
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/demux/webvtt.c

    ${CMAKE_CURRENT_SOURCE_DIR}/modules/misc/webservices/acoustid.c
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/misc/webservices/json.c
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/misc/webservices/musicbrainz.c
    ${CMAKE_CURRENT_SOURCE_DIR}/modules/misc/fingerprinter.c
)
endif()

list(APPEND vlcmodules_SOURCES
modules/access/amt.c
modules/access/cache.c
modules/access/concat.c
modules/access/data.c
modules/access/directory.c
modules/access/dtv/access.c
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
modules/audio_filter/equalizer.c
modules/audio_filter/gain.c
modules/audio_filter/karaoke.c
modules/audio_filter/normvol.c
modules/audio_filter/param_eq.c
modules/audio_filter/resampler/ugly.c
modules/audio_filter/scaletempo.c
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
modules/codec/stl.c
modules/codec/subsdec.c
modules/codec/substx3g.c
modules/codec/subsusf.c
modules/codec/svcdsub.c
modules/codec/t140.c
modules/codec/telx.c
modules/codec/textst.c
modules/codec/uleaddvaudio.c
modules/control/dummy.c
modules/control/gestures.c
modules/control/hotkeys.c
modules/control/motionlib.c
modules/demux/aiff.c
modules/demux/au.c
modules/demux/caf.c
modules/demux/cdg.c
modules/demux/demuxdump.c
modules/demux/directory.c
modules/demux/dmxmus.c
modules/demux/filter/noseek.c
modules/demux/flac.c
modules/demux/hx.c
modules/demux/image.c
modules/demux/mjpeg.c
modules/demux/mock.c
modules/demux/mpeg/es.c
modules/demux/mpeg/h26x.c
modules/demux/mpeg/mpgv.c
modules/demux/mpeg/ps.c
modules/demux/nsv.c
modules/demux/nuv.c
modules/demux/pva.c
modules/demux/rawaud.c
modules/demux/rawdv.c
modules/demux/rawvid.c
modules/demux/smf.c
modules/demux/stl.c
modules/demux/subtitle.c
modules/demux/tta.c
modules/demux/ty.c
modules/demux/vc1.c
modules/demux/vobsub.c
modules/demux/voc.c
modules/demux/wav.c
modules/demux/xa.c
modules/demux/xiph_metadata.c
modules/keystore/file.c
modules/keystore/list_util.c
modules/keystore/memory.c
modules/logger/console.c
modules/logger/file.c
modules/logger/json.c
modules/meta_engine/folder.c
modules/misc/audioscrobbler.c
modules/misc/stats.c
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
modules/stream_filter/adf.c
modules/stream_filter/cache_read.c
modules/stream_filter/hds/hds.c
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
modules/stream_out/udp.c
modules/text_renderer/tdummy.c
modules/video_chroma/chain.c
modules/video_chroma/copy.c
modules/video_chroma/grey_yuv.c
modules/video_chroma/i420_nv12.c
modules/video_chroma/i420_rgb.c
modules/video_chroma/i420_rgb16.c
modules/video_chroma/i420_rgb8.c
# modules/video_chroma/i420_yuy2.c
modules/video_chroma/i422_i420.c
# modules/video_chroma/i422_yuy2.c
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
modules/video_output/splitter.c
modules/video_output/vdummy.c
modules/video_output/vgl.c
modules/video_output/vmem.c
modules/video_output/wdummy.c
modules/video_output/wextern.c
modules/video_output/yuv.c
modules/video_splitter/clone.c
modules/video_splitter/wall.c
)

if(HAVE_GL)
list(APPEND vlcmodules_SOURCES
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
    modules/video_filter/opengl.c
    modules/video_filter/deinterlace/glblend.c
)
endif()

if (HAVE_ZLIB)
list(APPEND vlcmodules_SOURCES
     modules/stream_filter/inflate.c
)
endif()

if (HAVE_SYSLOG)
list(APPEND vlcmodules_SOURCES
     modules/logger/syslog.c
)
endif()

if (NOT WIN32 AND NOT ANDROID AND NOT EMSCRIPTEN)
list(APPEND vlcmodules_SOURCES
     modules/demux/ytdl.c
)
endif()

if (NOT WIN32 AND NOT CMAKE_SYSTEM_NAME MATCHES "tvOS")
list(APPEND vlcmodules_SOURCES
    modules/stream_filter/decomp.c
)
endif()

if (LINUX AND NOT ANDROID)
list(APPEND vlcmodules_SOURCES
    modules/access/dtv/en50221.c
    modules/access/dtv/linux.c
)
endif()

if (APPLE)
list(APPEND vlcmodules_SOURCES
    modules/misc/securetransport.c
)
endif()

# TODO: compile plugin with -DPLUGIN_SSE2
# set(vlcmodules_X86_SOURCES
# #modules/video_filter/deinterlace/yadif_x86.asm
# modules/video_chroma/i420_rgb16_x86.c
# )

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
modules/codec/videotoolbox/dpb.c
modules/codec/videotoolbox/pacer.c
modules/codec/videotoolbox/decoder.c
modules/codec/videotoolbox/encoder.c
modules/codec/vt_utils.c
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
modules/control/cli/cli.c
modules/control/cli/player.c
modules/control/cli/playlist.c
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
modules/audio_output/audiounit_ios.m  ## CoreAudio + AVFoundation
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

if(WIN32)
    list(APPEND vlcmodules_SOURCES
        modules/keystore/file_crypt_win32.c
        modules/access/dtv/bdagraph.cpp
    )
    list(APPEND vlcmodules_PUBLIC_LIBRARIES strmiids crypt32)
elseif(ANDROID)
    list(APPEND vlcmodules_SOURCES modules/keystore/file_crypt_android.c)
endif()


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

if(ZLIB_FOUND)
    list(APPEND vlcmodules_PUBLIC_LIBRARIES ZLIB::ZLIB)
endif()
if(LIBXML2_FOUND)
    list(APPEND vlcmodules_PUBLIC_LIBRARIES LibXml2::LibXml2)
endif()
if(NCURSES_FOUND)
    list(APPEND vlcmodules_PUBLIC_LIBRARIES Curses::Curses)
endif()
list(APPEND vlcmodules_PRIVATE_LIBRARIES ${SOCKET_LIBS})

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
)

target_compile_definitions(vlcmodules PRIVATE HAVE_CONFIG_H)
if(APPLE)
    target_compile_definitions(vlcmodules PRIVATE _INTL_REDIRECT_MACROS)
endif()

if(APPLE)
    target_compile_definitions(vlcmodules PRIVATE
        GL_SILENCE_DEPRECATION
        #GLES_SILENCE_DEPRECATION # iOS only
        #USE_OPENGL_ES2=1  # iOS only
    )

    set_source_files_properties(
        modules/audio_output/audiounit_ios.m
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
        MACOSX_FRAMEWORK_IDENTIFIER "${BUNLDE_IDENTIFIER_PREFIX}.vlcmodules"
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

# -----------------------------------------------------------------------------
# lib ==> libvlc
# -----------------------------------------------------------------------------

set(libvlc_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/audio.c
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/core.c
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/dialog.c
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/error.c
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/event.c
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/log.c
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/media.c
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/media_discoverer.c
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/media_list.c
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/media_list_player.c
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/media_player.c
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/media_track.c
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/picture.c
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/renderer_discoverer.c
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/video.c
)
set(libvlc_PRIVATE_HEADERS
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/libvlc_internal.h
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/media_internal.h
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/media_list_internal.h
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/media_list_path.h
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/media_player_internal.h
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/picture_internal.h
    ${CMAKE_CURRENT_SOURCE_DIR}/lib/renderer_discoverer_internal.h
)

source_group(TREE ${CMAKE_CURRENT_SOURCE_DIR}/lib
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
