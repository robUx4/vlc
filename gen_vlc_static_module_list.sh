#!/bin/sh

# Generate the source file with the needed array for
# the static VLC module list. This has to be compiled
# and linked into the static library

# First agrument must be a directory, or default to current working dir
INPUT=${1:-.}
# Second argument must be an output filename, or default to static-module-list.c
OUTPUT=${2:-static-module-list.c}

if [ ! -d $INPUT ]; then
    echo "First argument must be a directory."
    exit
fi

FINDSYMBOL='_vlc_entry__'

ARCH_ARM64_SYMBOLS=(
    vlc_entry__isa_aarch64_simd_deinterlace
    vlc_entry__isa_aarch64_sve_deinterlace
)

APPLE_SYMBOLS=(
    vlc_entry__access_avcapture
    vlc_entry__codec_audiotoolbox_midi
    vlc_entry__codec_videotoolbox_decoder
    vlc_entry__codec_videotoolbox_encoder
    vlc_entry__keystore_keychain
    vlc_entry__services_discovery_bonjour
    vlc_entry__video_chroma_cvpx
    vlc_entry__video_filter_ci_filters
    vlc_entry__video_output_apple_VLCCVOpenGLProvider
    vlc_entry__video_output_opengl_interop_cvpx
)

APPLE_MACOS_SYMBOLS=(
    vlc_entry__access_avaudiocapture
    vlc_entry__access_cdda
    vlc_entry__access_screen_screen
    vlc_entry__access_vcd_vcd
    vlc_entry__audio_output_auhal
    vlc_entry__gui_macosx
    vlc_entry__gui_ncurses
    vlc_entry__misc_inhibit_iokit_inhibit
    vlc_entry__notify_osx_notifications
    vlc_entry__text_renderer_nsspeechsynthesizer
    vlc_entry__video_output_caopengllayer
    vlc_entry__video_output_macosx
    vlc_entry__video_output_window_macosx
)

APPLE_IOS_SYMBOLS=(
    vlc_entry__misc_inhibit_uikit_inhibit
    vlc_entry__video_output_apple_VLCOpenGLES2VideoView
    vlc_entry__video_output_apple_VLCVideoUIView
)

#echo ${INPUT}/*.a
ALL_SYMBOLS=( $(nm ${INPUT}/*.a | grep ${FINDSYMBOL} | cut -d ' ' -f3 | sort | uniq) )
FILTERED_SYMBOLS=()
array_list=''
declarations_list=''

for s in "${ALL_SYMBOLS[@]}"; do
    symbol=${s:1}
    SHOULD_CONTINUE=0

    for i in "${ARCH_ARM64_SYMBOLS[@]}"; do
        if [ "$symbol" == "$i" ]; then
            SHOULD_CONTINUE=1
            break
        fi
    done
    if [ $SHOULD_CONTINUE -eq 1 ]; then continue; fi

    for i in "${APPLE_SYMBOLS[@]}"; do
        if [ "$symbol" == "$i" ]; then
            SHOULD_CONTINUE=1
            break
        fi
    done
    if [ $SHOULD_CONTINUE -eq 1 ]; then continue; fi

    for i in "${APPLE_MACOS_SYMBOLS[@]}"; do
        if [ "$symbol" == "$i" ]; then
            SHOULD_CONTINUE=1
            break
        fi
    done
    if [ $SHOULD_CONTINUE -eq 1 ]; then continue; fi

    FILTERED_SYMBOLS+=($symbol)
done

for symbol in "${FILTERED_SYMBOLS[@]}"; do
    declarations_list+="VLC_ENTRY_FUNC(${symbol});\\n"
    array_list+="    ${symbol},\\n"
done

###########

declarations_list+="\\n /* Arch ARM64 modules */\\n"
declarations_list+="#if defined(__arm64__) || defined(__aarch64__)\\n"

array_list+="\\n /* Arch ARM64 modules */\\n"
array_list+="#if defined(__arm64__) || defined(__aarch64__)\\n"

for symbol in "${ARCH_ARM64_SYMBOLS[@]}"; do
    declarations_list+="VLC_ENTRY_FUNC(${symbol});\\n"
    array_list+="    ${symbol},\\n"
done

declarations_list+="#endif\\n"
array_list+="#endif\\n"

###########

declarations_list+="\\n /* Apple platfom common modules */\\n"
declarations_list+="#ifdef __APPLE__\\n"

array_list+="\\n /* Apple platfom common modules */\\n"
array_list+="#ifdef __APPLE__\\n"

for symbol in "${APPLE_SYMBOLS[@]}"; do
    declarations_list+="VLC_ENTRY_FUNC(${symbol});\\n"
    array_list+="    ${symbol},\\n"
done

declarations_list+="#endif\\n"
array_list+="#endif\\n"

###########

declarations_list+="\\n /* Apple macOS modules */\\n"
declarations_list+="#if defined(TARGET_OS_OSX) && TARGET_OS_OSX\\n"

array_list+="\\n /* Apple macOS modules */\\n"
array_list+="#if defined(TARGET_OS_OSX) && TARGET_OS_OSX\\n"

for symbol in "${APPLE_MACOS_SYMBOLS[@]}"; do
    declarations_list+="VLC_ENTRY_FUNC(${symbol});\\n"
    array_list+="    ${symbol},\\n"
done

declarations_list+="#endif\\n"
array_list+="#endif\\n"

###########

declarations_list+="\\n /* Apple iOS modules */\\n"
declarations_list+="#if defined(TARGET_OS_IPHONE) && TARGET_OS_IPHONE\\n"

array_list+="\\n /* Apple iOS modules */\\n"
array_list+="#if defined(TARGET_OS_IPHONE) && TARGET_OS_IPHONE\\n"

for symbol in "${APPLE_IOS_SYMBOLS[@]}"; do
    declarations_list+="VLC_ENTRY_FUNC(${symbol});\\n"
    array_list+="    ${symbol},\\n"
done

declarations_list+="#endif\\n"
array_list+="#endif\\n"

###########

printf "\
#include <stddef.h>\\n\
\\n\
#ifdef __APPLE__\\n\
#include <TargetConditionals.h>\\n\
#endif\\n\
\\n\
#define VLC_ENTRY_FUNC(funcname)\
int funcname(int (*)(void *, void *, int, ...), void *)\\n\
%b\\n\
const void *vlc_static_modules[] = {\\n
%b
    NULL\\n
};\n" \
"$declarations_list" "$array_list" > "$OUTPUT"