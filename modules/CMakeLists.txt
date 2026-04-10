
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
    BISON_TARGET(CSSGrammar codec/webvtt/CSSGrammar.y
        ${DERIVED_SOURCES_DIR}/CSSGrammar.c
        DEFINES_FILE ${DERIVED_SOURCES_DIR}/CSSGrammar.h
        # COMPILE_FLAGS "-y"
        # COMPILE_FLAGS "-y -d -Wno-yacc"
    )
    FLEX_TARGET(CSSLexer codec/webvtt/CSSLexer.l ${DERIVED_SOURCES_DIR}/CSSLexer.c)
    ADD_FLEX_BISON_DEPENDENCY(CSSLexer CSSGrammar)

    BISON_TARGET(JSONGrammar demux/json/grammar.y
        ${DERIVED_SOURCES_DIR}/grammar.c
        DEFINES_FILE ${DERIVED_SOURCES_DIR}/grammar.h
        # COMPILE_FLAGS "-y"
        # COMPILE_FLAGS "-y -d -Wno-yacc"
    )
    FLEX_TARGET(JSONLexer demux/json/lexicon.l ${DERIVED_SOURCES_DIR}/lexicon.c)
    ADD_FLEX_BISON_DEPENDENCY(JSONLexer JSONGrammar)
endif()

set(vlcmodules_PUBLIC_LIBRARIES VLC::vlccore)

set(vlcmodules_PRIVATE_HEADERS
access/avio.h
access/cache.h
access/dcp/dcpparser.h
access/disc_helper.h
access/dshow/access.h
access/dshow/filter.h
# access/dtv/bdadefs.h
access/dtv/dtv.h
access/dtv/en50221.h
access/dtv/en50221_capmt.h
access/dvb/dvb.h
access/dvb/scan.h
access/dvb/scan_list.h
access/fs.h
access/http/conn.h
access/http/connmgr.h
access/http/file.h
access/http/h2frame.h
access/http/h2output.h
access/http/hpack.h
access/http/live.h
access/http/message.h
access/http/outfile.h
access/http/resource.h
access/http/transport.h
access/linsys/linsys_sdi.h
access/linsys/linsys_sdiaudio.h
access/linsys/linsys_sdivideo.h
access/live555_dtsgen.h
access/mms/asf.h
access/mms/buffer.h
access/mms/mms.h
access/mms/mmsh.h
access/mms/mmstu.h
access/rist.h
access/rtp/fmtp.h
access/rtp/h26x.h
access/rtp/input.h
access/rtp/rtp.h
access/rtp/sdp.h
access/rtp/srtp.h
access/rtp/vlc_dtls.h
access/screen/screen.h
access/sdi.h
access/smb_common.h
access/srt_common.h
access/v4l2/linux/v4l2-common.h
access/v4l2/linux/v4l2-controls.h
access/v4l2/linux/videodev2.h
access/v4l2/v4l2.h
access/vcd/cdrom.h
access/vcd/cdrom_internals.h
access/vlc_decklink.h
audio_filter/channel_mixer/simple_neon.h
audio_filter/equalizer_presets.h
audio_filter/spatializer/denormals.h
audio_filter/spatializer/tuning.h
audio_output/android/audioformat_jni.h
audio_output/android/device.h
audio_output/android/dynamicsprocessing_jni.h
audio_output/apple/avaudiosession_common.h
audio_output/apple/channel_layout.h
audio_output/apple/coreaudio_common.h
audio_output/mmdevice.h
audio_output/vlcpulse.h
audio_output/volume.h
audio_output/windows_audio_common.h
codec/alpha_combine.h
codec/arib/substext.h
codec/atsc_a65.h
codec/avcodec/avcodec.h
codec/avcodec/avcommon.h
codec/avcodec/avcommon_compat.h
codec/avcodec/chroma.h
codec/avcodec/directx_va.h
codec/avcodec/va.h
codec/avcodec/va_surface.h
codec/cc.h
codec/cea708.h
codec/dmo/dmo.h
codec/gstreamer/gstcopypicture.h
codec/gstreamer/gstvlcpictureplaneallocator.h
codec/gstreamer/gstvlcvideopool.h
codec/gstreamer/gstvlcvideosink.h
codec/gstreamer/gst_mem.h
codec/hxxx_helper.h
codec/jpeg2000.h
codec/mft_d3d.h
codec/mft_d3d11.h
codec/omxil/mediacodec.h
codec/omxil/omxil.h
codec/omxil/omxil_core.h
codec/omxil/omxil_utils.h
codec/omxil/OMX_Audio.h
codec/omxil/OMX_Broadcom.h
codec/omxil/OMX_Component.h
codec/omxil/OMX_Core.h
codec/omxil/OMX_Image.h
codec/omxil/OMX_Index.h
codec/omxil/OMX_IVCommon.h
codec/omxil/OMX_Other.h
codec/omxil/OMX_Types.h
codec/omxil/OMX_Video.h
codec/omxil/qcom.h
codec/opus_header.h
codec/scte18.h
codec/spudec/spudec.h
codec/substext.h
# codec/synchro.h
codec/ttml/imageupdater.h
codec/ttml/ttml.h
codec/ttml/ttmlpes.h
codec/videotoolbox/dpb.h
codec/videotoolbox/pacer.h
codec/vt_utils.h
codec/webvtt/css_bridge.h
codec/webvtt/css_parser.h
codec/webvtt/css_style.h
codec/webvtt/helpers.h
codec/webvtt/webvtt.h
control/cli/cli.h
control/dbus/dbus_common.h
control/dbus/dbus_introspect.h
control/dbus/dbus_player.h
control/dbus/dbus_root.h
control/dbus/dbus_tracklist.h
control/intromsg.h
control/motionlib.h
demux/adaptive/http/Chunk.h
demux/adaptive/http/HTTPConnectionManager.h
demux/adaptive/logic/AbstractAdaptationLogic.h
demux/adaptive/logic/AlwaysBestAdaptationLogic.h
demux/adaptive/logic/IDownloadRateObserver.h
demux/adaptive/logic/RateBasedAdaptationLogic.h
demux/adaptive/playlist/BaseAdaptationSet.h
demux/adaptive/playlist/BasePeriod.h
demux/adaptive/playlist/BaseRepresentation.h
demux/adaptive/playlist/CommonAttributesElements.h
demux/adaptive/playlist/Segment.h
demux/adaptive/playlist/SegmentBase.h
demux/adaptive/playlist/SegmentList.h
demux/adaptive/playlist/SegmentTemplate.h
demux/adaptive/playlist/SegmentTimeline.h
demux/adaptive/PlaylistManager.h
demux/adaptive/tools/Helper.h
demux/adaptive/xml/DOMHelper.h
demux/adaptive/xml/DOMParser.h
demux/adaptive/xml/Node.h
demux/asf/asfpacket.h
demux/asf/libasf.h
demux/asf/libasf_guid.h
demux/av1_unpack.h
demux/avformat/avformat.h
demux/avi/bitmapinfoheader.h
demux/avi/libavi.h
demux/dash/DASHManager.h
demux/dash/mpd/AdaptationSet.h
demux/dash/mpd/ContentDescription.h
demux/dash/mpd/DASHCommonAttributesElements.h
demux/dash/mpd/DASHSegment.h
demux/dash/mpd/IsoffMainParser.h
demux/dash/mpd/MPD.h
demux/dash/mpd/ProgramInformation.h
demux/dash/mpd/Representation.h
demux/dvb-text.h
demux/json/json.h
demux/mkv/vlc_colors.h
demux/moving_avg.h
demux/mp4/attachments.h
demux/mp4/avci.h
demux/mp4/coreaudio.h
demux/mp4/fragments.h
demux/mp4/heif.h
demux/mp4/languages.h
demux/mp4/libmp4.h
demux/mp4/meta.h
demux/mp4/minibox.h
demux/mp4/mp4.h
# demux/mp4/mpeg4.h
demux/mp4/qt_palette.h
demux/mpeg/mpeg4_iod.h
demux/mpeg/pes.h
demux/mpeg/ps.h
demux/mpeg/sections.h
demux/mpeg/timestamps.h
demux/mpeg/ts.h
demux/mpeg/ts_arib.h
demux/mpeg/ts_decoders.h
demux/mpeg/ts_descriptions.h
demux/mpeg/ts_hotfixes.h
demux/mpeg/ts_metadata.h
demux/mpeg/ts_pes.h
demux/mpeg/ts_pid.h
demux/mpeg/ts_pid_fwd.h
demux/mpeg/ts_psi.h
demux/mpeg/ts_psip.h
demux/mpeg/ts_psip_dvbpsi_fixes.h
demux/mpeg/ts_scte.h
demux/mpeg/ts_si.h
demux/mpeg/ts_sl.h
demux/mpeg/ts_streams.h
demux/mpeg/ts_streams_private.h
demux/mpeg/ts_streamwrapper.h
demux/mpeg/ts_strings.h
demux/mxpeg_helper.h
demux/ogg.h
demux/oggseek.h
demux/ogg_granule.h
demux/opus.h
demux/playlist/itml.h
demux/playlist/playlist.h
demux/rawdv.h
demux/subtitle_helper.h
demux/timestamps_filter.h
demux/vobsub.h
demux/windows_audio_commons.h
demux/xiph.h
demux/xiph_metadata.h
gui/macosx/coreinteraction/VLCHotkeysController.h
gui/macosx/coreinteraction/VLCVideoFilterHelper.h
gui/macosx/extensions/NSArray+VLCAdditions.h
gui/macosx/extensions/NSColor+VLCAdditions.h
gui/macosx/extensions/NSFont+VLCAdditions.h
gui/macosx/extensions/NSGradient+VLCAdditions.h
gui/macosx/extensions/NSImage+VLCAdditions.h
gui/macosx/extensions/NSIndexSet+VLCAdditions.h
gui/macosx/extensions/NSMenu+VLCAdditions.h
gui/macosx/extensions/NSPasteboardItem+VLCAdditions.h
gui/macosx/extensions/NSScreen+VLCAdditions.h
gui/macosx/extensions/NSString+Helpers.h
gui/macosx/extensions/NSView+VLCAdditions.h
gui/macosx/extensions/NSWindow+VLCAdditions.h
gui/macosx/extensions/VLCHexNumberFormatter.h
gui/macosx/extensions/VLCPositionFormatter.h
gui/macosx/imported/AppleRemote/AppleRemote.h
gui/macosx/imported/SPMediaKeyTap/SPMediaKeyTap.h
gui/macosx/library/audio-library/VLCLibraryAlbumTableCellView.h
# gui/macosx/library/audio-library/VLCLibraryAlbumTracksDataSource.h
gui/macosx/library/audio-library/VLCLibraryAlbumTracksTableViewDelegate.h
gui/macosx/library/audio-library/VLCLibraryAllAudioGroupsMediaLibraryItem.h
gui/macosx/library/audio-library/VLCLibraryAudioDataSource.h
gui/macosx/library/audio-library/VLCLibraryAudioGroupDataSource.h
# gui/macosx/library/audio-library/VLCLibraryAudioGroupHeaderView.h
gui/macosx/library/audio-library/VLCLibraryAudioGroupTableViewDelegate.h
gui/macosx/library/audio-library/VLCLibraryAudioTableViewDelegate.h
gui/macosx/library/audio-library/VLCLibraryAudioViewController.h
# gui/macosx/library/audio-library/VLCLibraryCollectionViewAlbumSupplementaryDetailView.h
gui/macosx/library/audio-library/VLCLibrarySongsTableViewSongPlayingTableCellView.h
gui/macosx/library/audio-library/VLCLibrarySongTableCellView.h
gui/macosx/library/home-library/VLCLibraryHomeViewAudioCarouselContainerView.h
gui/macosx/library/home-library/VLCLibraryHomeViewBaseCarouselContainerView.h
gui/macosx/library/home-library/VLCLibraryHomeViewContainerView.h
gui/macosx/library/home-library/VLCLibraryHomeViewController.h
gui/macosx/library/home-library/VLCLibraryHomeViewStackViewController.h
gui/macosx/library/home-library/VLCLibraryHomeViewVideoCarouselContainerView.h
gui/macosx/library/home-library/VLCLibraryHomeViewVideoContainerView.h
gui/macosx/library/home-library/VLCLibraryHomeViewVideoContainerViewDataSource.h
gui/macosx/library/home-library/VLCLibraryHomeViewVideoGridContainerView.h
gui/macosx/library/media-source/VLCLibraryMediaSourceViewController.h
gui/macosx/library/media-source/VLCMediaSource.h
gui/macosx/library/media-source/VLCMediaSourceBaseDataSource.h
gui/macosx/library/media-source/VLCMediaSourceCollectionViewItem.h
gui/macosx/library/media-source/VLCMediaSourceDataSource.h
gui/macosx/library/media-source/VLCMediaSourceDeviceCollectionViewItem.h
gui/macosx/library/media-source/VLCMediaSourceProvider.h
gui/macosx/library/video-library/VLCLibraryVideoDataSource.h
gui/macosx/library/video-library/VLCLibraryVideoGroupDescriptor.h
gui/macosx/library/video-library/VLCLibraryVideoTableViewDelegate.h
gui/macosx/library/video-library/VLCLibraryVideoViewController.h
gui/macosx/library/VLCInputItem.h
gui/macosx/library/VLCInputNodePathControl.h
gui/macosx/library/VLCInputNodePathControlItem.h
gui/macosx/library/VLCLibraryCarouselViewItemView.h
gui/macosx/library/VLCLibraryCollectionViewDataSource.h
gui/macosx/library/VLCLibraryCollectionViewDelegate.h
gui/macosx/library/VLCLibraryCollectionViewFlowLayout.h
gui/macosx/library/VLCLibraryCollectionViewItem.h
gui/macosx/library/VLCLibraryCollectionViewMediaItemSupplementaryDetailView.h
gui/macosx/library/VLCLibraryCollectionViewSupplementaryDetailView.h
gui/macosx/library/VLCLibraryCollectionViewSupplementaryElementView.h
gui/macosx/library/VLCLibraryController.h
gui/macosx/library/VLCLibraryDataTypes.h
gui/macosx/library/VLCLibraryHeroView.h
gui/macosx/library/VLCLibraryImageCache.h
gui/macosx/library/VLCLibraryMenuController.h
gui/macosx/library/VLCLibraryModel.h
gui/macosx/library/VLCLibraryModelChangeDelegate.h
# gui/macosx/library/VLCLibraryNavigationStack.h
# gui/macosx/library/VLCLibraryNavigationState.h
gui/macosx/library/VLCLibraryRepresentedItem.h
gui/macosx/library/VLCLibrarySegment.h
gui/macosx/library/VLCLibrarySortingMenuController.h
gui/macosx/library/VLCLibraryTableCellView.h
gui/macosx/library/VLCLibraryTableCellViewProtocol.h
gui/macosx/library/VLCLibraryTableView.h
gui/macosx/library/VLCLibraryTableViewDataSource.h
gui/macosx/library/VLCLibraryTableViewDelegate.h
gui/macosx/library/VLCLibraryTwoPaneSplitViewDelegate.h
gui/macosx/library/VLCLibraryUIUnits.h
gui/macosx/library/VLCLibraryWindow.h
gui/macosx/library/VLCLibraryWindowController.h
gui/macosx/library/VLCLibraryWindowNavigationSidebarViewController.h
gui/macosx/library/VLCLibraryWindowPersistentPreferences.h
# gui/macosx/library/VLCLibraryWindowPlaylistSidebarViewController.h
gui/macosx/library/VLCLibraryWindowSplitViewController.h
gui/macosx/library/VLCLibraryWindowToolbarDelegate.h
gui/macosx/main/CompatibilityFixes.h
gui/macosx/main/VLCApplication.h
gui/macosx/main/VLCMain+OldPrefs.h
gui/macosx/main/VLCMain.h
gui/macosx/menus/renderers/VLCRendererDiscovery.h
gui/macosx/menus/renderers/VLCRendererItem.h
gui/macosx/menus/renderers/VLCRendererMenuController.h
gui/macosx/menus/VLCMainMenu.h
gui/macosx/menus/VLCStatusBarIcon.h
gui/macosx/os-integration/applescript.h
gui/macosx/os-integration/iTunes.h
gui/macosx/os-integration/Spotify.h
gui/macosx/os-integration/VLCClickerManager.h
gui/macosx/os-integration/VLCDocumentController.h
gui/macosx/os-integration/VLCKeyboardBacklightControl.h
gui/macosx/os-integration/VLCRemoteControlService.h
gui/macosx/os-integration/VLCSystemVolume.h
gui/macosx/panels/bookmarks/VLCBookmark.h
gui/macosx/panels/bookmarks/VLCBookmarksTableViewDataSource.h
gui/macosx/panels/bookmarks/VLCBookmarksTableViewDelegate.h
gui/macosx/panels/dialogs/VLCCoreDialogProvider.h
gui/macosx/panels/dialogs/VLCCustomCropArWindowController.h
gui/macosx/panels/dialogs/VLCPopupPanelController.h
gui/macosx/panels/dialogs/VLCResumeDialogController.h
gui/macosx/panels/dialogs/VLCTextfieldPanelController.h
gui/macosx/panels/VLCAudioEffectsWindowController.h
gui/macosx/panels/VLCBookmarksWindowController.h
gui/macosx/panels/VLCInformationWindowController.h
gui/macosx/panels/VLCTimeSelectionPanelController.h
gui/macosx/panels/VLCTrackSynchronizationWindowController.h
gui/macosx/panels/VLCVideoEffectsWindowController.h
# gui/macosx/playlist/VLCPlaybackContinuityController.h
# gui/macosx/playlist/VLCPlayerController.h
# gui/macosx/playlist/VLCPlaylistController.h
# gui/macosx/playlist/VLCPlaylistDataSource.h
# gui/macosx/playlist/VLCPlaylistItem.h
# gui/macosx/playlist/VLCPlaylistMenuController.h
# gui/macosx/playlist/VLCPlaylistModel.h
# gui/macosx/playlist/VLCPlaylistSortingMenuController.h
# gui/macosx/playlist/VLCPlaylistTableCellView.h
# gui/macosx/playlist/VLCPlaylistTableView.h
gui/macosx/preferences/prefs.h
gui/macosx/preferences/prefs_widgets.h
gui/macosx/preferences/VLCHotkeyChangeWindow.h
gui/macosx/preferences/VLCSimplePrefsController.h
gui/macosx/preferences/VLCSimplePrefsWindow.h
gui/macosx/views/iCarousel/iCarousel.h
gui/macosx/views/VLCBasicView.h
gui/macosx/views/VLCBottomBarView.h
gui/macosx/views/VLCCustomWindowButton.h
gui/macosx/views/VLCDefaultValueSlider.h
gui/macosx/views/VLCDefaultValueSliderCell.h
gui/macosx/views/VLCDragDropView.h
# gui/macosx/views/VLCHUDOutlineView.h
# gui/macosx/views/VLCHUDTableCornerView.h
# gui/macosx/views/VLCHUDTableView.h
gui/macosx/views/VLCImageButton.h
gui/macosx/views/VLCImageView.h
gui/macosx/views/VLCLinearProgressIndicator.h
gui/macosx/views/VLCLoadingOverlayView.h
gui/macosx/views/VLCNoResultsLabel.h
gui/macosx/views/VLCPlaybackProgressSlider.h
gui/macosx/views/VLCPlaybackProgressSliderCell.h
gui/macosx/views/VLCRoundedCornerTextField.h
gui/macosx/views/VLCScrollingClipView.h
gui/macosx/views/VLCSettingTextField.h
gui/macosx/views/VLCSubScrollView.h
gui/macosx/views/VLCTimeField.h
gui/macosx/views/VLCTrackingView.h
gui/macosx/views/VLCVolumeSlider.h
gui/macosx/views/VLCVolumeSliderCell.h
# gui/macosx/views/VLCWrappableTextField.h
gui/macosx/windows/addons/VLCAddonListItem.h
gui/macosx/windows/addons/VLCAddonsWindowController.h
gui/macosx/windows/controlsbar/VLCControlsBarCommon.h
gui/macosx/windows/controlsbar/VLCMainVideoViewControlsBar.h
gui/macosx/windows/controlsbar/VLCMainWindowControlsBar.h
gui/macosx/windows/convertandsave/VLCConvertAndSaveWindowController.h
gui/macosx/windows/convertandsave/VLCOutput.h
gui/macosx/windows/extensions/VLCExtensionsDialogProvider.h
gui/macosx/windows/extensions/VLCExtensionsManager.h
gui/macosx/windows/extensions/VLCUIWidgets.h
gui/macosx/windows/logging/VLCLogMessage.h
gui/macosx/windows/logging/VLCLogWindowController.h
gui/macosx/windows/video/VLCAspectRatioRetainingVideoWindow.h
gui/macosx/windows/video/VLCFullVideoViewWindow.h
gui/macosx/windows/video/VLCMainVideoViewAudioMediaDecorativeView.h
gui/macosx/windows/video/VLCMainVideoViewController.h
gui/macosx/windows/video/VLCMainVideoViewOverlayView.h
gui/macosx/windows/video/VLCVideoOutputProvider.h
gui/macosx/windows/video/VLCVideoWindowCommon.h
gui/macosx/windows/video/VLCVoutView.h
gui/macosx/windows/video/VLCWindow.h
gui/macosx/windows/VLCAboutWindowController.h
gui/macosx/windows/VLCDetachedAudioWindow.h
gui/macosx/windows/VLCErrorWindowController.h
gui/macosx/windows/VLCHelpWindowController.h
gui/macosx/windows/VLCOpenInputMetadata.h
gui/macosx/windows/VLCOpenWindowController.h
gui/minimal_macosx/intf.h
gui/minimal_macosx/misc.h
gui/minimal_macosx/VLCMinimalVoutWindow.h
gui/qt/maininterface/compositor_wayland_module.h
gui/qt/style/gtkthemeprovider/gtk_compat.h
gui/qt/style/gtkthemeprovider/gtk_util.h
gui/qt/style/gtkthemeprovider/nav_button_provider_gtk.h
gui/qt/style/gtkthemeprovider/scoped_gobject.h
gui/qt/util/fast_gaussian_blur_template.h
gui/skins2/src/ft2_err.h
hw/amf/amf_helper.h
hw/d3d11/d3d11_filters.h
hw/d3d11/d3d11_processor.h
hw/d3d9/d3d9_filters.h
hw/mmal/mmal_cma.h
hw/mmal/mmal_picture.h
hw/mmal/subpic.h
hw/nvdec/hw_pool.h
hw/nvdec/nvdec_fmt.h
hw/nvdec/nvdec_priv.h
hw/vaapi/filters.h
hw/vaapi/vlc_vaapi.h
hw/vdpau/vlc_vdpau.h
isa/arm/neon/chroma_neon.h
keystore/file_crypt.h
keystore/list_util.h
lua/extension.h
lua/libs/input.h
lua/libs/misc.h
lua/libs/variables.h
lua/libs.h
lua/vlc.h
meta_engine/ID3Genres.h
meta_engine/ID3Meta.h
meta_engine/ID3Tag.h
meta_engine/ID3Text.h
misc/addons/xmlreading.h
misc/medialibrary/fs/device.h
misc/medialibrary/fs/devicelister.h
misc/medialibrary/fs/directory.h
misc/medialibrary/fs/file.h
misc/medialibrary/fs/fs.h
misc/medialibrary/fs/util.h
misc/medialibrary/medialibrary.h
misc/webservices/acoustid.h
# misc/webservices/json.h
misc/webservices/json_helper.h
misc/webservices/musicbrainz.h
mux/av1_pack.h
mux/extradata.h
mux/mp4/libmp4mux.h
mux/mpeg/bits.h
mux/mpeg/csa.h
mux/mpeg/dvbpsi_compat.h
mux/mpeg/pes.h
mux/mpeg/repack.h
mux/mpeg/streams.h
mux/mpeg/tables.h
mux/mpeg/tsutil.h
packetizer/a52.h
packetizer/av1.h
packetizer/av1_obu.h
packetizer/avparser.h
packetizer/dts_header.h
packetizer/flac.h
packetizer/h264_nal.h
packetizer/h264_slice.h
packetizer/hevc_nal.h
packetizer/hxxx_common.h
packetizer/hxxx_ep3b.h
packetizer/hxxx_nal.h
packetizer/hxxx_sei.h
packetizer/iso_color_tables.h
packetizer/mpeg4audio.h
packetizer/mpegaudio.h
packetizer/mpegvideo.h
packetizer/packetizer_helper.h
packetizer/startcode_helper.h
spu/common.h
spu/dynamicoverlay/dynamicoverlay.h
spu/mosaic.h
stream_out/chromaprint_data.h
stream_out/chromecast/chromecast.h
stream_out/chromecast/chromecast_common.h
stream_out/hls/codecs.h
stream_out/hls/hls.h
stream_out/hls/segments.h
stream_out/hls/storage.h
stream_out/hls/variant_maps.h
stream_out/rtp.h
stream_out/sdp_helper.h
stream_out/transcode/encoder/encoder.h
stream_out/transcode/encoder/encoder_priv.h
stream_out/transcode/pcr_helper.h
stream_out/transcode/pcr_sync.h
stream_out/transcode/transcode.h
text_renderer/freetype/blend/blend.h
text_renderer/freetype/blend/rgb.h
text_renderer/freetype/blend/yuv.h
text_renderer/freetype/fonts/backends.h
text_renderer/freetype/freetype.h
text_renderer/freetype/ftcache.h
text_renderer/freetype/lru.h
text_renderer/freetype/platform_fonts.h
text_renderer/freetype/text_layout.h
video_chroma/copy.h
video_chroma/d3d11_fmt.h
video_chroma/d3d9_fmt.h
video_chroma/dxgi_fmt.h
video_chroma/i420_rgb.h
video_chroma/i420_rgb_c.h
video_chroma/i420_rgb_sse2.h
# video_chroma/i420_yuy2.h
# video_chroma/i422_yuy2.h
video_chroma/orient.h
video_filter/adjust_sat_hue.h
video_filter/deinterlace/algo_basic.h
video_filter/deinterlace/algo_ivtc.h
video_filter/deinterlace/algo_phosphor.h
video_filter/deinterlace/algo_x.h
video_filter/deinterlace/algo_yadif.h
video_filter/deinterlace/common.h
video_filter/deinterlace/deinterlace.h
video_filter/deinterlace/helpers.h
video_filter/deinterlace/merge.h
video_filter/deinterlace/yadif.h
video_filter/filter_event_info.h
video_filter/filter_picture.h
video_filter/gradfun.h
video_filter/hqdn3d.h
video_filter/puzzle/puzzle.h
video_filter/puzzle/puzzle_bezier.h
video_filter/puzzle/puzzle_lib.h
video_filter/puzzle/puzzle_mgt.h
video_filter/puzzle/puzzle_pce.h
video_output/android/env.h
video_output/android/utils.h
video_output/drm/vlc_drm.h
video_output/libplacebo/instance.h
video_output/libplacebo/utils.h
video_output/vulkan/instance.h
video_output/vulkan/platform.h
video_output/wasync_resize_compressor.h
video_output/wayland/input.h
video_output/wayland/output.h
video_output/wayland/registry.h
video_output/win32/builtin_shaders.h
video_output/win32/common.h
video_output/win32/d3d11_quad.h
video_output/win32/d3d11_scaler.h
video_output/win32/d3d11_shaders.h
video_output/win32/d3d11_swapchain.h
video_output/win32/d3d11_tonemap.h
video_output/win32/d3d_dynamic_shader.h
video_output/win32/d3d_shaders.h
video_output/win32/dxgi_swapchain.h
video_output/win32/events.h
video_output/win32/sensors.h
video_output/win32/win32touch.h
video_output/xcb/events.h
video_output/xcb/keysym.h
video_output/xcb/pictures.h
video_output/xcb/vlc_xkb.h
video_output/xcb/xcb_keysym.h
visualization/cyclic_buffer.h
visualization/visual/fft.h
visualization/visual/visual.h
visualization/visual/window.h
visualization/visual/window_presets.h
)

if(HAVE_GL)
list(APPEND vlcmodules_PRIVATE_HEADERS
     video_output/opengl/egl_display.h
     video_output/opengl/filter_priv.h
     video_output/opengl/filters.h
     video_output/opengl/gl_api.h
     video_output/opengl/gl_common.h
     video_output/opengl/gl_scale.h
     video_output/opengl/gl_util.h
     video_output/opengl/importer_priv.h
     video_output/opengl/importer.h
     video_output/opengl/interop.h
     video_output/opengl/picture.h
     video_output/opengl/renderer.h
     video_output/opengl/sampler.h
     video_output/opengl/sub_renderer.h
     video_output/opengl/vout_helper.h
)
endif()

set(vlcmodules_SOURCES
# access/alsa.c
# access/amt.c
# access/avio.c
# access/bluray.c
# access/cache.c
# access/cdda.c
# access/concat.c
# access/data.c
# access/dc1394.c
# access/decklink.cpp
# access/directory.c
# access/dcp/dcp.cpp
# access/dcp/dcpdecrypt.cpp
# access/dcp/dcpparser.cpp
# access/dshow/crossbar.cpp
# access/dshow/dshow.cpp
# access/dshow/filter.cpp
# access/dsm/access.c
# access/dsm/sd.c
# access/dtv/access.c
# access/dtv/bdagraph.cpp
# access/dtv/en50221.c
# access/dtv/linux.c
# access/dv.c
# access/dvb/access.c
# access/dvb/linux_dvb.c
# access/dvb/scan.c
# access/dvb/scan_list.c
# access/dvdnav.c
# access/dvdread.c
# access/emjsfile.c
# access/file.c
# access/fs.c
# access/ftp.c
# access/gopher.c
# access/http/access.c
# access/http/chunked.c
# access/http/chunked_test.c
# access/http/connmgr.c
# access/http/file.c
# access/http/file_test.c
# access/http/h1conn.c
# access/http/h1conn_test.c
# access/http/h2conn.c
# access/http/h2conn_test.c
# access/http/h2frame.c
# access/http/h2frame_test.c
# access/http/h2output.c
# access/http/h2output_test.c
# access/http/hpack.c
# access/http/hpackenc.c
# access/http/live.c
# access/http/message.c
# access/http/message_test.c
# access/http/outfile.c
# access/http/ports.c
# access/http/resource.c
# access/http/tunnel.c
# access/http/tunnel_test.c
# access/http.c
# access/idummy.c
# access/imem-access.c
# access/imem.c
# access/jack.c
# access/live555.cpp
# access/linsys/linsys_hdsdi.c
# access/linsys/linsys_sdi.c
# access/mms/asf.c
# access/mms/buffer.c
# access/mms/mms.c
# access/mms/mmsh.c
# access/mms/mmstu.c
# access/mtp.c
# access/nfs.c
# access/oss.c
# access/pulse.c
# access/rdp.c
# access/rist.c
# access/rtp/ac3.c
# access/rtp/datagram.c
# access/rtp/h264.c
# access/rtp/h265.c
# access/rtp/input.c
# access/rtp/mpeg12.c
# access/rtp/opus.c
# access/rtp/pcm.c
# access/rtp/raw.c
# access/rtp/rtp.c
# access/rtp/rtpfmt.c
# access/rtp/sdp.c
# access/rtp/session.c
# access/rtp/srtp.c
# access/rtp/test/rtpfmt.c
# access/rtp/test/sdp.c
# access/rtp/test/srtp-aes.c
# access/rtp/test/srtp-recv.c
# access/rtp/xiph.c
# access/samba.c
# access/satip.c
# access/screen/mac.c
# access/screen/screen.c
# access/screen/dxgi.cpp
# access/screen/wayland.c
# access/screen/win32.c
# access/screen/xcb.c
# access/sdi.c
# access/sdp.c
# access/sftp.c
# access/shm.c
# access/smb2.c
# access/srt.c
# access/srt_common.c
# access/tcp.c
# access/timecode.c
# access/udp.c
# access/unc.c
# access/v4l2/access.c
# access/v4l2/buffers.c
# access/v4l2/controls.c
# access/v4l2/demux.c
# access/v4l2/lib.c
# access/v4l2/radio.c
# access/v4l2/v4l2.c
# access/v4l2/vbi.c
# access/v4l2/video.c
# access/vcd/cdrom.c
# access/vcd/vcd.c
# access/vdr.c
# access/vnc.c
# access/wasapi.c
# access_output/dummy.c
# access_output/file.c
# access_output/http-put.c
# access_output/http.c
# access_output/livehttp.c
# access_output/rist.c
# access_output/shout.c
# access_output/srt.c

audio_filter/audiobargraph_a.c
audio_filter/center.c
audio_filter/channel_mixer/dolby.c
audio_filter/channel_mixer/headphone.c
audio_filter/channel_mixer/mono.c
audio_filter/channel_mixer/remap.c
audio_filter/channel_mixer/simple.c
# audio_filter/channel_mixer/spatialaudio.cpp
audio_filter/channel_mixer/trivial.c
audio_filter/chorus_flanger.c
audio_filter/compressor.c
audio_filter/converter/format.c
audio_filter/converter/tospdif.c
audio_filter/equalizer.c
audio_filter/gain.c
audio_filter/karaoke.c
# audio_filter/libebur128.c
audio_filter/normvol.c
audio_filter/param_eq.c
# audio_filter/resampler/soxr.c
# audio_filter/resampler/speex.c
# audio_filter/resampler/src.c
audio_filter/resampler/ugly.c
# audio_filter/rnnoise.c
audio_filter/scaletempo.c
audio_filter/spatializer/allpass.cpp
audio_filter/spatializer/comb.cpp
audio_filter/spatializer/denormals.c
audio_filter/spatializer/revmodel.cpp
audio_filter/spatializer/spatializer.cpp
audio_filter/stereo_pan.c
audio_filter/stereo_widen.c
audio_mixer/float.c
audio_mixer/integer.c
# audio_output/adummy.c
# audio_output/alsa.c
# audio_output/amem.c
# audio_output/android/aaudio.c
# audio_output/android/audioformat_jni.c
# audio_output/android/audiotrack.c
# audio_output/android/device.c
# audio_output/android/dynamicsprocessing_jni.c
# audio_output/android/opensles.c
# audio_output/apple/auhal.c
# audio_output/apple/channel_layout.c
# audio_output/apple/coreaudio_common.c
# audio_output/file.c
# audio_output/jack.c
# audio_output/kai.c
# audio_output/mmdevice.c
# audio_output/oss.c
# audio_output/pulse.c
# audio_output/sndio.c
# audio_output/vlcpulse.c
# audio_output/wasapi.c
# audio_output/waveout.c
# audio_output/winstore.c
# codec/a52.c
# codec/adpcm.c
# codec/aes3.c
# codec/alpha_d3d11.cpp
# codec/aom.c
# codec/araw.c
# codec/arib/aribsub.c
# codec/arib/libaribcaption.c
# codec/atsc_a65.c
# codec/audiotoolbox_midi.c
# codec/avcodec/audio.c
# codec/avcodec/avcodec.c
# codec/avcodec/chroma.c
# codec/avcodec/d3d11va.c
# codec/avcodec/directx_va.c
# codec/avcodec/dxva2.c
# codec/avcodec/dxva_blocklist.c
# codec/avcodec/encoder.c
# codec/avcodec/fourcc.c
# codec/avcodec/subtitle.c
# codec/avcodec/va.c
# codec/avcodec/vaapi.c
# codec/avcodec/va_surface.c
# codec/avcodec/video.c
# codec/bpg.c
# codec/cc.c
# codec/cdg.c
# codec/cea708.c
# codec/cvdsub.c
# codec/daala.c
# codec/dav1d.c
# codec/davs2.c
# codec/dca.c
# codec/ddummy.c
# codec/dmo/buffer.c
# codec/dmo/dmo.c
# codec/dvbsub.c
# codec/edummy.c
# codec/faad.c
# codec/fdkaac.c
# codec/flac.c
# codec/fluidsynth.c
# codec/g711.c
# codec/gstreamer/fourcc.c
# codec/gstreamer/gstcopypicture.c
# codec/gstreamer/gstdecode.c
# codec/gstreamer/gstvlcpictureplaneallocator.c
# codec/gstreamer/gstvlcvideopool.c
# codec/gstreamer/gstvlcvideosink.c
# codec/hxxx_helper.c
# codec/hxxx_helper_testdec.c
# codec/jpeg.c
# codec/kate.c
# codec/libass.c
# codec/libmpeg2.c
# codec/lpcm.c
# codec/mad.c
# codec/mft.cpp
# codec/mft_d3d.cpp
# codec/mft_d3d11.cpp
# codec/mpg123.c
# codec/oggspots.c
# codec/omxil/mediacodec.c
# codec/omxil/mediacodec_jni.c
# codec/omxil/mediacodec_ndk.c
# codec/omxil/omxil.c
# codec/omxil/omxil_core.c
# codec/omxil/qcom.c
# codec/omxil/utils.c
# codec/opus.c
# codec/opus_header.c
# codec/png.c
# codec/qsv.c
# codec/rav1e.c
# codec/rawvideo.c
# codec/rtp-rawvid.c
# codec/rtpvideo.c
# codec/schroedinger.c
# codec/scte18.c
# codec/scte27.c
# codec/shine.c
# codec/spdif.c
# codec/speex.c
codec/spudec/parse.c
codec/spudec/spudec.c
# codec/stl.c
# codec/subsdec.c
# codec/substx3g.c
# codec/subsusf.c
# codec/svcdsub.c
# codec/svg.c
# codec/synchro.c
# codec/t140.c
# codec/telx.c
# codec/textst.c
# codec/theora.c
# codec/ttml/encttml.c
# codec/ttml/genttml.c
# codec/ttml/substtml.c
# codec/ttml/ttml.c
# codec/twolame.c
# codec/uleaddvaudio.c
# codec/videotoolbox/decoder.c
# codec/videotoolbox/dpb.c
# codec/videotoolbox/dpb_test.c
# codec/videotoolbox/encoder.c
# codec/videotoolbox/pacer.c
# codec/vorbis.c
# codec/vpx.c
# codec/vpx_alpha.c
# codec/vt_utils.c
# codec/webvtt/css_parser.c
# codec/webvtt/css_style.c
# codec/webvtt/css_test.c
# codec/webvtt/encvtt.c
# codec/webvtt/subsvtt.c
# codec/webvtt/webvtt.c
# codec/x264.c
# codec/x265.c
# codec/xwd.c
# codec/zvbi.c
# control/cli/cli.c
# control/cli/player.c
# control/cli/playlist.c
# control/dbus/dbus.c
# control/dbus/dbus_player.c
# control/dbus/dbus_root.c
# control/dbus/dbus_tracklist.c
# control/dummy.c
# control/gestures.c
# control/globalhotkeys/win32.c
# control/globalhotkeys/xcb.c
# control/hotkeys.c
# control/lirc.c
# control/motionlib.c
# control/netsync.c
# control/ntservice.c
# control/win_msg.c
# demux/aiff.c
demux/adaptive/adaptive.cpp
demux/adaptive/encryption/CommonEncryption.cpp
demux/adaptive/encryption/Keyring.cpp
demux/adaptive/http/AuthStorage.cpp
demux/adaptive/http/BytesRange.cpp
demux/adaptive/http/Chunk.cpp
demux/adaptive/http/ConnectionParams.cpp
demux/adaptive/http/Downloader.cpp
demux/adaptive/http/HTTPConnection.cpp
demux/adaptive/http/HTTPConnectionManager.cpp
demux/adaptive/ID.cpp
demux/adaptive/logic/AbstractAdaptationLogic.cpp
demux/adaptive/logic/AlwaysBestAdaptationLogic.cpp
demux/adaptive/logic/AlwaysLowestAdaptationLogic.cpp
demux/adaptive/logic/BufferingLogic.cpp
demux/adaptive/logic/NearOptimalAdaptationLogic.cpp
demux/adaptive/logic/PredictiveAdaptationLogic.cpp
demux/adaptive/logic/RateBasedAdaptationLogic.cpp
demux/adaptive/logic/Representationselectors.cpp
demux/adaptive/logic/RoundRobinLogic.cpp
demux/adaptive/mp4/AtomsReader.cpp
demux/adaptive/playlist/BaseAdaptationSet.cpp
demux/adaptive/playlist/BasePeriod.cpp
demux/adaptive/playlist/BasePlaylist.cpp
demux/adaptive/playlist/BaseRepresentation.cpp
demux/adaptive/playlist/CodecDescription.cpp
demux/adaptive/playlist/CommonAttributesElements.cpp
demux/adaptive/playlist/Inheritables.cpp
demux/adaptive/playlist/Role.cpp
demux/adaptive/playlist/Segment.cpp
demux/adaptive/playlist/SegmentBase.cpp
demux/adaptive/playlist/SegmentBaseType.cpp
demux/adaptive/playlist/SegmentChunk.cpp
demux/adaptive/playlist/SegmentInformation.cpp
demux/adaptive/playlist/SegmentList.cpp
demux/adaptive/playlist/SegmentTemplate.cpp
demux/adaptive/playlist/SegmentTimeline.cpp
demux/adaptive/playlist/Url.cpp
demux/adaptive/PlaylistManager.cpp
demux/adaptive/plumbing/CommandsQueue.cpp
demux/adaptive/plumbing/Demuxer.cpp
demux/adaptive/plumbing/FakeESOut.cpp
demux/adaptive/plumbing/FakeESOutID.cpp
demux/adaptive/plumbing/SourceStream.cpp
demux/adaptive/SegmentTracker.cpp
demux/adaptive/SharedResources.cpp
demux/adaptive/StreamFormat.cpp
demux/adaptive/Streams.cpp
demux/adaptive/test/logic/BufferingLogic.cpp
demux/adaptive/test/playlist/Inheritables.cpp
demux/adaptive/test/playlist/M3U8.cpp
demux/adaptive/test/playlist/SegmentBase.cpp
demux/adaptive/test/playlist/SegmentList.cpp
demux/adaptive/test/playlist/SegmentTemplate.cpp
demux/adaptive/test/playlist/SegmentTimeline.cpp
demux/adaptive/test/playlist/TemplatedUri.cpp
demux/adaptive/test/plumbing/CommandsQueue.cpp
demux/adaptive/test/plumbing/FakeEsOut.cpp
demux/adaptive/test/SegmentTracker.cpp
demux/adaptive/test/test.cpp
demux/adaptive/test/tools/Conversions.cpp
demux/adaptive/tools/Conversions.cpp
demux/adaptive/tools/FormatNamespace.cpp
demux/adaptive/tools/Helper.cpp
demux/adaptive/tools/Retrieve.cpp
demux/adaptive/xml/DOMHelper.cpp
demux/adaptive/xml/DOMParser.cpp
demux/adaptive/xml/Namespaces.cpp
demux/adaptive/xml/Node.cpp
demux/dash/DASHManager.cpp
demux/dash/DASHStream.cpp
demux/dash/mp4/IndexReader.cpp
demux/dash/mpd/AdaptationSet.cpp
demux/dash/mpd/ContentDescription.cpp
demux/dash/mpd/DASHCommonAttributesElements.cpp
demux/dash/mpd/DASHSegment.cpp
demux/dash/mpd/IsoffMainParser.cpp
demux/dash/mpd/MPD.cpp
demux/dash/mpd/Profile.cpp
demux/dash/mpd/ProgramInformation.cpp
demux/dash/mpd/Representation.cpp
demux/dash/mpd/TemplatedUri.cpp
demux/hls/HLSManager.cpp
demux/hls/HLSStreams.cpp
demux/hls/playlist/HLSRepresentation.cpp
demux/hls/playlist/HLSSegment.cpp
demux/hls/playlist/M3U8.cpp
demux/hls/playlist/Parser.cpp
demux/hls/playlist/Tags.cpp
# demux/mkv/chapters.cpp
# demux/mkv/chapter_command.cpp
# demux/mkv/demux.cpp
# demux/mkv/Ebml_parser.cpp
# demux/mkv/events.cpp
# demux/mkv/matroska_segment.cpp
# demux/mkv/matroska_segment_parse.cpp
# demux/mkv/matroska_segment_seeker.cpp
# demux/mkv/mkv.cpp
# demux/mkv/stream_io_callback.cpp
# demux/mkv/util.cpp
# demux/mkv/virtual_segment.cpp
demux/asf/asf.c
demux/asf/asfpacket.c
demux/asf/libasf.c
# demux/au.c
# demux/avformat/avformat.c
# demux/avformat/demux.c
# demux/avformat/mux.c
demux/avi/avi.c
demux/avi/libavi.c
# demux/caf.c
# demux/cdg.c
# demux/demuxdump.c
# demux/directory.c
# demux/dmxmus.c
# demux/filter/noseek.c
# demux/flac.c
# demux/gme.c
# demux/hx.c
# demux/image.c
demux/json/json.c
# demux/mjpeg.c
# demux/mkv/vlc_colors.c
# demux/mock.c
# demux/mod.c
demux/mp4/attachments.c
demux/mp4/essetup.c
demux/mp4/fragments.c
demux/mp4/heif.c
demux/mp4/libmp4.c
demux/mp4/meta.c
demux/mp4/mp4.c
# demux/mpc.c
# demux/mpeg/es.c
# demux/mpeg/h26x.c
# demux/mpeg/mpeg4_iod.c
# demux/mpeg/mpgv.c
# demux/mpeg/ps.c
# demux/mpeg/sections.c
# demux/mpeg/ts.c
# demux/mpeg/ts_arib.c
# demux/mpeg/ts_decoders.c
# demux/mpeg/ts_hotfixes.c
# demux/mpeg/ts_metadata.c
# demux/mpeg/ts_pes.c
# demux/mpeg/ts_pid.c
# demux/mpeg/ts_psi.c
# demux/mpeg/ts_psip.c
# demux/mpeg/ts_psip_dvbpsi_fixes.c
# demux/mpeg/ts_scte.c
# demux/mpeg/ts_si.c
# demux/mpeg/ts_sl.c
# demux/mpeg/ts_streams.c
# demux/nsv.c
# demux/nuv.c
# demux/ogg.c
# demux/oggseek.c
# demux/ogg_granule.c
demux/playlist/asx.c
demux/playlist/b4s.c
demux/playlist/bdmv.c
demux/playlist/dvb.c
demux/playlist/ifo.c
demux/playlist/itml.c
demux/playlist/m3u.c
demux/playlist/playlist.c
demux/playlist/pls.c
demux/playlist/podcast.c
demux/playlist/qtl.c
demux/playlist/ram.c
demux/playlist/sgimb.c
demux/playlist/wms.c
demux/playlist/wpl.c
demux/playlist/xspf.c
# demux/pva.c
# demux/rawaud.c
# demux/rawdv.c
# demux/rawvid.c
# demux/sid.cpp
# demux/smf.c
demux/smooth/mp4/SmoothIndexReader.cpp
demux/smooth/playlist/CodecParameters.cpp
demux/smooth/playlist/ForgedInitSegment.cpp
demux/smooth/playlist/Manifest.cpp
demux/smooth/playlist/MemoryChunk.cpp
demux/smooth/playlist/QualityLevel.cpp
demux/smooth/playlist/SmoothParser.cpp
demux/smooth/playlist/SmoothSegment.cpp
demux/smooth/SmoothManager.cpp
demux/smooth/SmoothStream.cpp
# demux/stl.c
# demux/subtitle.c
# demux/tta.c
# demux/ttml.c
# demux/ty.c
# demux/vc1.c
# demux/vobsub.c
# demux/voc.c
# demux/wav.c
# demux/webvtt.c
# demux/xa.c
# demux/xiph_metadata.c
# demux/xiph_test.c
# gui/eject.c
# gui/minimal_macosx/macosx.c
# gui/ncurses.c
# gui/qt/maininterface/compositor_wayland_module.c
# gui/qt/dialogs/bookmarks/bookmarks.cpp
# gui/qt/dialogs/dialogs/dialogmodel.cpp
# gui/qt/dialogs/dialogs_provider.cpp
# gui/qt/dialogs/epg/epg.cpp
# gui/qt/dialogs/epg/EPGChannels.cpp
# gui/qt/dialogs/epg/EPGItem.cpp
# gui/qt/dialogs/epg/EPGProgram.cpp
# gui/qt/dialogs/epg/EPGRuler.cpp
# gui/qt/dialogs/epg/EPGView.cpp
# gui/qt/dialogs/epg/EPGWidget.cpp
# gui/qt/dialogs/errors/errors.cpp
# gui/qt/dialogs/extended/extended.cpp
# gui/qt/dialogs/extended/extended_panels.cpp
# gui/qt/dialogs/extensions/extensions.cpp
# gui/qt/dialogs/extensions/extensions_manager.cpp
# gui/qt/dialogs/fingerprint/chromaprint.cpp
# gui/qt/dialogs/fingerprint/fingerprintdialog.cpp
# gui/qt/dialogs/firstrun/firstrunwizard.cpp
# gui/qt/dialogs/gototime/gototime.cpp
# gui/qt/dialogs/help/aboutmodel.cpp
# gui/qt/dialogs/help/help.cpp
# gui/qt/dialogs/mediainfo/info_panels.cpp
# gui/qt/dialogs/mediainfo/info_widgets.cpp
# gui/qt/dialogs/mediainfo/mediainfo.cpp
# gui/qt/dialogs/messages/messages.cpp
# gui/qt/dialogs/open/open.cpp
# gui/qt/dialogs/open/openurl.cpp
# gui/qt/dialogs/open/open_panels.cpp
# gui/qt/dialogs/playlists/playlists.cpp
# gui/qt/dialogs/plugins/addons_manager.cpp
# gui/qt/dialogs/plugins/plugins.cpp
# gui/qt/dialogs/podcast/podcast_configuration.cpp
# gui/qt/dialogs/preferences/complete_preferences.cpp
# gui/qt/dialogs/preferences/expert_model.cpp
# gui/qt/dialogs/preferences/expert_view.cpp
# gui/qt/dialogs/preferences/preferences.cpp
# gui/qt/dialogs/preferences/preferences_widgets.cpp
# gui/qt/dialogs/preferences/simple_preferences.cpp
# gui/qt/dialogs/sout/convert.cpp
# gui/qt/dialogs/sout/profile_selector.cpp
# gui/qt/dialogs/sout/sout.cpp
# gui/qt/dialogs/sout/sout_widgets.cpp
# gui/qt/dialogs/toolbar/controlbar_profile.cpp
# gui/qt/dialogs/toolbar/controlbar_profile_model.cpp
# gui/qt/dialogs/vlm/vlm.cpp
# gui/qt/maininterface/compositor.cpp
# gui/qt/maininterface/compositor_accessibility.cpp
# gui/qt/maininterface/compositor_common.cpp
# gui/qt/maininterface/compositor_dcomp.cpp
# gui/qt/maininterface/compositor_dcomp_acrylicsurface.cpp
# gui/qt/maininterface/compositor_dummy.cpp
# gui/qt/maininterface/compositor_wayland.cpp
# gui/qt/maininterface/compositor_win7.cpp
# gui/qt/maininterface/compositor_x11.cpp
# gui/qt/maininterface/compositor_x11_renderclient.cpp
# gui/qt/maininterface/compositor_x11_renderwindow.cpp
# gui/qt/maininterface/compositor_x11_uisurface.cpp
# gui/qt/maininterface/compositor_x11_utils.cpp
# gui/qt/maininterface/interface_window_handler.cpp
# gui/qt/maininterface/kwindowsystem_module.cpp
# gui/qt/maininterface/mainctx.cpp
# gui/qt/maininterface/mainctx_win32.cpp
# gui/qt/maininterface/mainui.cpp
# gui/qt/maininterface/videosurface.cpp
# gui/qt/maininterface/video_window_handler.cpp
# gui/qt/maininterface/win32windoweffects_module.cpp
# gui/qt/medialibrary/medialib.cpp
# gui/qt/medialibrary/mlalbum.cpp
# gui/qt/medialibrary/mlalbummodel.cpp
# gui/qt/medialibrary/mlalbumtrack.cpp
# gui/qt/medialibrary/mlalbumtrackmodel.cpp
# gui/qt/medialibrary/mlartist.cpp
# gui/qt/medialibrary/mlartistmodel.cpp
# gui/qt/medialibrary/mlbasemodel.cpp
# gui/qt/medialibrary/mlbookmarkmodel.cpp
# gui/qt/medialibrary/mlcustomcover.cpp
# gui/qt/medialibrary/mlfolder.cpp
# gui/qt/medialibrary/mlfoldersmodel.cpp
# gui/qt/medialibrary/mlgenre.cpp
# gui/qt/medialibrary/mlgenremodel.cpp
# gui/qt/medialibrary/mlgroup.cpp
# gui/qt/medialibrary/mlhelper.cpp
# gui/qt/medialibrary/mlplaylist.cpp
# gui/qt/medialibrary/mlplaylistlistmodel.cpp
# gui/qt/medialibrary/mlplaylistmedia.cpp
# gui/qt/medialibrary/mlplaylistmodel.cpp
# gui/qt/medialibrary/mlqueryparams.cpp
# gui/qt/medialibrary/mlrecentsmodel.cpp
# gui/qt/medialibrary/mlrecentsvideomodel.cpp
# gui/qt/medialibrary/mlthreadpool.cpp
# gui/qt/medialibrary/mlurlmodel.cpp
# gui/qt/medialibrary/mlvideo.cpp
# gui/qt/medialibrary/mlvideofoldersmodel.cpp
# gui/qt/medialibrary/mlvideogroupsmodel.cpp
# gui/qt/medialibrary/mlvideomodel.cpp
# gui/qt/medialibrary/thumbnailcollector.cpp
# gui/qt/menus/custom_menus.cpp
# gui/qt/menus/menus.cpp
# gui/qt/menus/qml_menu_wrapper.cpp
# gui/qt/network/devicesourceprovider.cpp
# gui/qt/network/mediatreelistener.cpp
# gui/qt/network/networkdevicemodel.cpp
# gui/qt/network/networkmediamodel.cpp
# gui/qt/network/networksourcesmodel.cpp
# gui/qt/network/servicesdiscoverymodel.cpp
# gui/qt/network/standardpathmodel.cpp
# gui/qt/player/control_list_filter.cpp
# gui/qt/player/control_list_model.cpp
# gui/qt/player/delay_estimator.cpp
# gui/qt/player/input_models.cpp
# gui/qt/player/player_controlbar_model.cpp
# gui/qt/player/player_controller.cpp
# gui/qt/playlist/playlist_controller.cpp
# gui/qt/playlist/playlist_item.cpp
# gui/qt/playlist/playlist_model.cpp
# gui/qt/qt.cpp
# gui/qt/style/colorcontext.cpp
# gui/qt/style/gtkthemeprovider/gtkthemeprovider.cpp
# gui/qt/style/gtkthemeprovider/gtk_compat.cpp
# gui/qt/style/gtkthemeprovider/gtk_util.cpp
# gui/qt/style/gtkthemeprovider/nav_button_provider_gtk.cpp
# gui/qt/style/systempalette.cpp
# gui/qt/style/systempalettethemeprovider.cpp
# gui/qt/style/windowsthemeprovider.cpp
# gui/qt/tests/qml_test.cpp
# gui/qt/tests/test_base_model.cpp
# gui/qt/util/audio_device_model.cpp
# gui/qt/util/base_model.cpp
# gui/qt/util/color_scheme_model.cpp
# gui/qt/util/color_svg_image_provider.cpp
# gui/qt/util/covergenerator.cpp
# gui/qt/util/csdbuttonmodel.cpp
# gui/qt/util/dismiss_popup_event_filter.cpp
# gui/qt/util/effects_image_provider.cpp
# gui/qt/util/flickable_scroll_handler.cpp
# gui/qt/util/imagehelper.cpp
# gui/qt/util/imageluminanceextractor.cpp
# gui/qt/util/item_key_event_filter.cpp
# gui/qt/util/keyhelper.cpp
# gui/qt/util/list_selection_model.cpp
# gui/qt/util/navigation_history.cpp
# gui/qt/util/qsgroundedrectangularimagenode.cpp
# gui/qt/util/qt_dirs.cpp
# gui/qt/util/registry.cpp
# gui/qt/util/renderer_manager.cpp
# gui/qt/util/soutchain.cpp
# gui/qt/util/validators.cpp
# gui/qt/util/varchoicemodel.cpp
# gui/qt/util/variables.cpp
# gui/qt/util/vlcaccess_image_provider.cpp
# gui/qt/util/vlctick.cpp
# gui/qt/util/workerthreadset.cpp
# gui/qt/vlc-qt-check.cpp
# gui/qt/widgets/native/animators.cpp
# gui/qt/widgets/native/csdthemeimage.cpp
# gui/qt/widgets/native/customwidgets.cpp
# gui/qt/widgets/native/interface_widgets.cpp
# gui/qt/widgets/native/mlfolderseditor.cpp
# gui/qt/widgets/native/navigation_attached.cpp
# gui/qt/widgets/native/qvlcframe.cpp
# gui/qt/widgets/native/roundimage.cpp
# gui/qt/widgets/native/searchlineedit.cpp
# gui/qt/widgets/native/viewblockingrectangle.cpp
# gui/skins2/commands/async_queue.cpp
# gui/skins2/commands/cmd_add_item.cpp
# gui/skins2/commands/cmd_audio.cpp
# gui/skins2/commands/cmd_change_skin.cpp
# gui/skins2/commands/cmd_dvd.cpp
# gui/skins2/commands/cmd_fullscreen.cpp
# gui/skins2/commands/cmd_input.cpp
# gui/skins2/commands/cmd_layout.cpp
# gui/skins2/commands/cmd_minimize.cpp
# gui/skins2/commands/cmd_muxer.cpp
# gui/skins2/commands/cmd_on_top.cpp
# gui/skins2/commands/cmd_playlist.cpp
# gui/skins2/commands/cmd_playtree.cpp
# gui/skins2/commands/cmd_quit.cpp
# gui/skins2/commands/cmd_resize.cpp
# gui/skins2/commands/cmd_snapshot.cpp
# gui/skins2/commands/cmd_vars.cpp
# gui/skins2/controls/ctrl_button.cpp
# gui/skins2/controls/ctrl_checkbox.cpp
# gui/skins2/controls/ctrl_generic.cpp
# gui/skins2/controls/ctrl_image.cpp
# gui/skins2/controls/ctrl_list.cpp
# gui/skins2/controls/ctrl_move.cpp
# gui/skins2/controls/ctrl_radialslider.cpp
# gui/skins2/controls/ctrl_resize.cpp
# gui/skins2/controls/ctrl_slider.cpp
# gui/skins2/controls/ctrl_text.cpp
# gui/skins2/controls/ctrl_tree.cpp
# gui/skins2/controls/ctrl_video.cpp
# gui/skins2/events/evt_input.cpp
# gui/skins2/events/evt_key.cpp
# gui/skins2/events/evt_mouse.cpp
# gui/skins2/events/evt_scroll.cpp
# gui/skins2/events/evt_special.cpp
# gui/skins2/os2/os2_dragdrop.cpp
# gui/skins2/os2/os2_factory.cpp
# gui/skins2/os2/os2_graphics.cpp
# gui/skins2/os2/os2_loop.cpp
# gui/skins2/os2/os2_popup.cpp
# gui/skins2/os2/os2_timer.cpp
# gui/skins2/os2/os2_tooltip.cpp
# gui/skins2/os2/os2_window.cpp
# gui/skins2/parser/builder.cpp
# gui/skins2/parser/expr_evaluator.cpp
# gui/skins2/parser/interpreter.cpp
# gui/skins2/parser/skin_parser.cpp
# gui/skins2/parser/xmlparser.cpp
# gui/skins2/src/anchor.cpp
# gui/skins2/src/anim_bitmap.cpp
# gui/skins2/src/art_manager.cpp
# gui/skins2/src/bitmap_font.cpp
# gui/skins2/src/dialogs.cpp
# gui/skins2/src/file_bitmap.cpp
# gui/skins2/src/fsc_window.cpp
# gui/skins2/src/ft2_bitmap.cpp
# gui/skins2/src/ft2_font.cpp
# gui/skins2/src/generic_bitmap.cpp
# gui/skins2/src/generic_layout.cpp
# gui/skins2/src/generic_window.cpp
# gui/skins2/src/ini_file.cpp
# gui/skins2/src/logger.cpp
# gui/skins2/src/os_factory.cpp
# gui/skins2/src/popup.cpp
# gui/skins2/src/scaled_bitmap.cpp
# gui/skins2/src/skin_main.cpp
# gui/skins2/src/theme.cpp
# gui/skins2/src/theme_loader.cpp
# gui/skins2/src/theme_repository.cpp
# gui/skins2/src/tooltip.cpp
# gui/skins2/src/top_window.cpp
# gui/skins2/src/var_manager.cpp
# gui/skins2/src/vlcproc.cpp
# gui/skins2/src/vout_manager.cpp
# gui/skins2/src/vout_window.cpp
# gui/skins2/src/window_manager.cpp
# gui/skins2/utils/bezier.cpp
# gui/skins2/utils/fsm.cpp
# gui/skins2/utils/position.cpp
# gui/skins2/utils/ustring.cpp
# gui/skins2/utils/var_bool.cpp
# gui/skins2/utils/var_list.cpp
# gui/skins2/utils/var_percent.cpp
# gui/skins2/utils/var_string.cpp
# gui/skins2/utils/var_text.cpp
# gui/skins2/utils/var_tree.cpp
# gui/skins2/vars/equalizer.cpp
# gui/skins2/vars/playtree.cpp
# gui/skins2/vars/time.cpp
# gui/skins2/vars/volume.cpp
# gui/skins2/win32/win32_dragdrop.cpp
# gui/skins2/win32/win32_factory.cpp
# gui/skins2/win32/win32_graphics.cpp
# gui/skins2/win32/win32_loop.cpp
# gui/skins2/win32/win32_popup.cpp
# gui/skins2/win32/win32_timer.cpp
# gui/skins2/win32/win32_tooltip.cpp
# gui/skins2/win32/win32_window.cpp
# gui/skins2/x11/x11_display.cpp
# gui/skins2/x11/x11_dragdrop.cpp
# gui/skins2/x11/x11_factory.cpp
# gui/skins2/x11/x11_graphics.cpp
# gui/skins2/x11/x11_loop.cpp
# gui/skins2/x11/x11_popup.cpp
# gui/skins2/x11/x11_timer.cpp
# gui/skins2/x11/x11_tooltip.cpp
# gui/skins2/x11/x11_window.cpp
# gui/skins2/src/ft2_err.c
# hw/amf/amf_helper.c
# hw/d3d11/d3d11_deinterlace.c
# hw/d3d11/d3d11_device.c
# hw/d3d11/d3d11_decoder.cpp
# hw/d3d11/d3d11_filters.c
# hw/d3d11/d3d11_processor.c
# hw/d3d11/d3d11_surface.c
# hw/d3d9/d3d9_device.c
# hw/d3d9/d3d9_filters.c
# hw/d3d9/dxa9.c
# hw/d3d9/dxva2_deinterlace.c
# hw/mmal/codec.c
# hw/mmal/converter.c
# hw/mmal/decoder_device.c
# hw/mmal/deinterlace.c
# hw/mmal/mmal_cma.c
# hw/mmal/mmal_picture.c
# hw/mmal/subpic.c
# hw/mmal/vout.c
# hw/nvdec/chroma.c
# hw/nvdec/hw_pool.c
# hw/nvdec/nvdec.c
# hw/nvdec/nvdec_gl.c
# hw/vaapi/chroma.c
# hw/vaapi/decoder_device.c
# hw/vaapi/filters.c
# hw/vaapi/vlc_vaapi.c
# hw/vdpau/adjust.c
# hw/vdpau/avcodec.c
# hw/vdpau/chroma.c
# hw/vdpau/deinterlace.c
# hw/vdpau/device.c
# hw/vdpau/picture.c
# hw/vdpau/sharpen.c
# hw/vdpau/vlc_vdpau.c
# isa/aarch64/simd/deinterlace.c
# isa/aarch64/sve/deinterlace.c
# isa/arm/neon/chroma_yuv.c
# isa/arm/neon/deinterlace.c
# isa/arm/neon/volume.c
# isa/arm/neon/yuv_rgb.c
# isa/arm/simd/deinterlace.c
# isa/riscv/deinterlace.c
# isa/riscv/mixer.c
# isa/riscv/transform.c
# keystore/file.c
# keystore/file_crypt_android.c
# keystore/file_crypt_win32.c
# keystore/kwallet.c
# keystore/list_util.c
# keystore/memory.c
# keystore/secret.c
# logger/android.c
# logger/console.c
# logger/emscripten.c
# logger/file.c
# logger/journal.c
# logger/json.c
# logger/syslog.c
# lua/extension.c
# lua/extension_thread.c
# lua/intf.c
# lua/libs/configuration.c
# lua/libs/dialog.c
# lua/libs/equalizer.c
# lua/libs/errno.c
# lua/libs/gettext.c
# lua/libs/httpd.c
# lua/libs/input.c
# lua/libs/io.c
# lua/libs/medialibrary.c
# lua/libs/messages.c
# lua/libs/misc.c
# lua/libs/net.c
# lua/libs/objects.c
# lua/libs/osd.c
# lua/libs/playlist.c
# lua/libs/rand.c
# lua/libs/renderers.c
# lua/libs/sd.c
# lua/libs/stream.c
# lua/libs/strings.c
# lua/libs/variables.c
# lua/libs/video.c
# lua/libs/vlm.c
# lua/libs/volume.c
# lua/libs/win.c
# lua/libs/xml.c
# lua/meta.c
# lua/services_discovery.c
# lua/stream_filter.c
# lua/vlc.c
meta_engine/folder.c
# meta_engine/taglib.cpp
misc/addons/fsstorage.c
misc/addons/vorepository.c
# misc/audioscrobbler.c
# misc/fingerprinter.c
# misc/gnutls.c
# misc/inhibit/dbus.c
# misc/inhibit/iokit-inhibit.c
# misc/inhibit/wl-idle-inhibit.c
# misc/inhibit/xdg.c
# misc/medialibrary/entities.cpp
# misc/medialibrary/fs/device.cpp
# misc/medialibrary/fs/devicelister.cpp
# misc/medialibrary/fs/directory.cpp
# misc/medialibrary/fs/file.cpp
# misc/medialibrary/fs/fs.cpp
# misc/medialibrary/fs/util.cpp
# misc/medialibrary/medialibrary.cpp
# misc/medialibrary/MetadataExtractor.cpp
# misc/medialibrary/Thumbnailer.cpp
misc/playlist/export.c
misc/playlist/html.c
misc/playlist/m3u.c
misc/playlist/xspf.c
# misc/securetransport.c
# misc/stats.c
# misc/xml/libxml.c
mux/asf.c
mux/avi.c
mux/dummy.c
mux/extradata.c
mux/mp4/libmp4mux.c
mux/mp4/mp4.c
# mux/mpeg/csa.c
mux/mpeg/pes.c
mux/mpeg/ps.c
mux/mpeg/repack.c
# mux/mpeg/tables.c
# mux/mpeg/ts.c
# mux/mpeg/tsutil.c
mux/mpjpeg.c
# mux/ogg.c
mux/wav.c
mux/webvtt.c
# notify/notify.c
packetizer/a52.c
packetizer/av1.c
packetizer/av1_obu.c
# packetizer/avparser.c
packetizer/copy.c
packetizer/dts.c
packetizer/dts_header.c
packetizer/flac.c
packetizer/h264.c
packetizer/h264_nal.c
packetizer/h264_slice.c
packetizer/hevc.c
packetizer/hevc_nal.c
packetizer/hxxx_common.c
packetizer/hxxx_nal.c
packetizer/hxxx_sei.c
packetizer/mjpeg.c
packetizer/mlp.c
packetizer/mpeg4audio.c
packetizer/mpeg4video.c
packetizer/mpegaudio.c
packetizer/mpegvideo.c
packetizer/vc1.c
# services_discovery/avahi.c
# services_discovery/microdns.c
# services_discovery/mtp.c
# services_discovery/os2drive.c
services_discovery/podcast.c
# services_discovery/pulse.c
# services_discovery/sap.c
# services_discovery/udev.c
# services_discovery/udisks.c
# services_discovery/upnp-wrapper.cpp
# services_discovery/upnp.cpp
# services_discovery/windrive.c
# services_discovery/winvolumes.c
# services_discovery/xcb_apps.c
spu/audiobargraph_v.c
spu/dynamicoverlay/dynamicoverlay.c
spu/dynamicoverlay/dynamicoverlay_buffer.c
spu/dynamicoverlay/dynamicoverlay_commands.c
spu/dynamicoverlay/dynamicoverlay_queue.c
spu/logo.c
spu/marq.c
spu/mosaic.c
spu/rss.c
spu/subsdelay.c
# stream_extractor/archive.c
stream_filter/accesstweaks.c
stream_filter/adf.c
# stream_filter/aribcam.c
stream_filter/cache_read.c
# stream_filter/decomp.c
stream_filter/hds/hds.c
stream_filter/prefetch.c
stream_filter/record.c
stream_filter/skiptags.c
stream_out/autodel.c
stream_out/bridge.c
# stream_out/chromaprint.c
# stream_out/chromecast/cast.cpp
# stream_out/chromecast/chromecast_communication.cpp
# stream_out/chromecast/chromecast_ctrl.cpp
# stream_out/chromecast/chromecast_demux.cpp
stream_out/cycle.c
# stream_out/dlna/dlna.cpp
stream_out/delay.c
stream_out/display.c
stream_out/dummy.c
stream_out/duplicate.c
stream_out/es.c
stream_out/gather.c
stream_out/hls/codecs.c
stream_out/hls/hls.c
stream_out/hls/segments.c
stream_out/hls/storage.c
stream_out/hls/subtitles_segmenter.c
stream_out/hls/variant_maps.c
stream_out/mosaic_bridge.c
stream_out/record.c
stream_out/rtcp.c
stream_out/rtp.c
stream_out/rtpfmt.c
stream_out/rtsp.c
# stream_out/sdp_helper.c
# stream_out/setid.c
stream_out/smem.c
stream_out/standard.c
stream_out/stats.c
stream_out/trace.c
stream_out/renderer_common.cpp
# stream_out/sdi/AES3Audio.cpp
# stream_out/sdi/Ancillary.cpp
# stream_out/sdi/DBMHelper.cpp
# stream_out/sdi/DBMSDIOutput.cpp
# stream_out/sdi/SDIAudioMultiplex.cpp
# stream_out/sdi/SDIGenerator.cpp
# stream_out/sdi/sdiout.cpp
# stream_out/sdi/SDIOutput.cpp
# stream_out/sdi/SDIStream.cpp
# stream_out/sdi/V210.cpp
stream_out/transcode/audio.c
stream_out/transcode/encoder/audio.c
stream_out/transcode/encoder/encoder.c
stream_out/transcode/encoder/spu.c
stream_out/transcode/encoder/video.c
stream_out/transcode/pcr_helper.c
stream_out/transcode/pcr_sync.c
stream_out/transcode/spu.c
stream_out/transcode/transcode.c
stream_out/transcode/video.c
stream_out/udp.c
# text_renderer/freetype/fonts/android.c
# text_renderer/freetype/fonts/darwin.c
# text_renderer/freetype/fonts/dwrite.cpp
# text_renderer/freetype/fonts/fontconfig.c
# text_renderer/freetype/fonts/win32.c
# text_renderer/freetype/freetype.c
# text_renderer/freetype/ftcache.c
# text_renderer/freetype/lru.c
# text_renderer/freetype/platform_fonts.c
# text_renderer/freetype/text_layout.c
# text_renderer/sapi.cpp
# text_renderer/svg.c
text_renderer/tdummy.c
video_chroma/chain.c
video_chroma/copy.c
# video_chroma/cvpx.c
# video_chroma/d3d9_fmt.c
# video_chroma/dxgi_fmt.c
# video_chroma/grey_yuv.c
# video_chroma/gst_mem.c
# video_chroma/i420_nv12.c
# video_chroma/i420_rgb.c
# video_chroma/i420_rgb16.c
# video_chroma/i420_rgb16_x86.c
# video_chroma/i420_rgb8.c
# video_chroma/i420_yuy2.c
# video_chroma/i422_i420.c
# video_chroma/i422_yuy2.c
video_chroma/orient.c
# video_chroma/rv32.c
# video_chroma/swscale.c
# video_chroma/yuvp.c
# video_chroma/yuy2_i420.c
# video_chroma/yuy2_i422.c
video_filter/adjust.c
video_filter/adjust_sat_hue.c
video_filter/alphamask.c
# video_filter/amf_vqenhancer.c
video_filter/anaglyph.c
video_filter/antiflicker.c
video_filter/ball.c
video_filter/blendbench.c
video_filter/blend.cpp
video_filter/bluescreen.c
video_filter/canvas.c
video_filter/colorthres.c
video_filter/croppadd.c
video_filter/deinterlace/algo_basic.c
video_filter/deinterlace/algo_ivtc.c
video_filter/deinterlace/algo_phosphor.c
video_filter/deinterlace/algo_x.c
video_filter/deinterlace/algo_yadif.c
video_filter/deinterlace/common.c
video_filter/deinterlace/deinterlace.c
# video_filter/deinterlace/glblend.c
video_filter/deinterlace/helpers.c
video_filter/deinterlace/merge.c
video_filter/edgedetection.c
# video_filter/egl_pbuffer.c
# video_filter/egl_surfacetexture.c
video_filter/erase.c
video_filter/extract.c
video_filter/formatcrop.c
video_filter/fps.c
video_filter/freeze.c
video_filter/gaussianblur.c
video_filter/gradfun.c
video_filter/gradient.c
video_filter/grain.c
video_filter/hqdn3d.c
video_filter/invert.c
video_filter/magnify.c
video_filter/mirror.c
video_filter/motionblur.c
video_filter/motiondetect.c
video_filter/oldmovie.c
# video_filter/opencv_example.cpp
# video_filter/opencv_wrapper.c
# video_filter/opengl.c
video_filter/posterize.c
# video_filter/postproc.c
video_filter/psychedelic.c
video_filter/puzzle/puzzle.c
video_filter/puzzle/puzzle_bezier.c
video_filter/puzzle/puzzle_lib.c
video_filter/puzzle/puzzle_mgt.c
video_filter/puzzle/puzzle_pce.c
video_filter/ripple.c
video_filter/rotate.c
video_filter/scale.c
video_filter/scene.c
video_filter/sepia.c
video_filter/sharpen.c
video_filter/transform.c
video_filter/vhs.c
video_filter/wave.c
# video_output/android/display.c
# video_output/android/env.c
# video_output/android/utils.c
# video_output/android/window.c
# video_output/caca.c
# video_output/drawable_os2.c
# video_output/drm/buffers.c
# video_output/drm/display.c
# video_output/drm/fourcc.c
# video_output/drm/planes.c
# video_output/flaschen.c
# video_output/glx.c
# video_output/kms.c
# video_output/kva.c
# video_output/libplacebo/display.c
# video_output/libplacebo/instance.c
# video_output/libplacebo/instance_opengl.c
# video_output/libplacebo/instance_vulkan.c
# video_output/libplacebo/utils.c
# video_output/opengl/display.c
# video_output/opengl/egl.c
# video_output/opengl/egl_display.c
# video_output/opengl/egl_display_gbm.c
# video_output/opengl/egl_display_generic.c
# video_output/opengl/egl_gbm.c
# video_output/opengl/filter.c
# video_output/opengl/filters.c
# video_output/opengl/filter_draw.c
# video_output/opengl/filter_mock.c
# video_output/opengl/gl_api.c
# video_output/opengl/gl_util.c
# video_output/opengl/importer.c
# video_output/opengl/interop.c
# video_output/opengl/interop_android.c
# video_output/opengl/interop_dxva2.c
# video_output/opengl/interop_gst_mem.c
# video_output/opengl/interop_sw.c
# video_output/opengl/interop_vaapi.c
# video_output/opengl/interop_vdpau.c
# video_output/opengl/picture.c
# video_output/opengl/pl_scale.c
# video_output/opengl/renderer.c
# video_output/opengl/sampler.c
# video_output/opengl/sub_renderer.c
# video_output/opengl/vout_helper.c
video_output/splitter.c
video_output/vdummy.c
# video_output/vgl.c
video_output/vmem.c
# video_output/vulkan/platform.c
# video_output/vulkan/platform_android.c
# video_output/vulkan/platform_win32.c
# video_output/vulkan/platform_xcb.c
# video_output/wayland/input.c
# video_output/wayland/output.c
# video_output/wayland/registry.c
# video_output/wayland/shm.c
# video_output/wayland/vulkan.c
# video_output/wayland/xdg-shell.c
video_output/wdummy.c
video_output/wextern.c
# video_output/decklink.cpp
# video_output/win32/d3d11_quad.cpp
# video_output/win32/d3d11_scaler.cpp
# video_output/win32/d3d11_shaders.cpp
# video_output/win32/d3d11_swapchain.cpp
# video_output/win32/d3d11_tonemap.cpp
# video_output/win32/direct3d11.cpp
# video_output/win32/dxgi_swapchain.cpp
# video_output/win32/sensors.cpp
# video_output/win32/common.c
# video_output/win32/d3d_dynamic_shader.c
# video_output/win32/d3d_shaders.c
# video_output/win32/direct3d9.c
# video_output/win32/drawable.c
# video_output/win32/events.c
# video_output/win32/glwin32.c
# video_output/win32/inhibit.c
# video_output/win32/wgl.c
# video_output/win32/win32touch.c
# video_output/win32/window.c
# video_output/win32/wingdi.c
# video_output/window_os2.c
# video_output/xcb/events.c
# video_output/xcb/keysym.c
# video_output/xcb/pictures.c
# video_output/xcb/render.c
# video_output/xcb/window.c
# video_output/xcb/x11.c
# video_output/xcb/xkb.c
video_output/yuv.c
video_splitter/clone.c
video_splitter/panoramix.c
video_splitter/wall.c
# visualization/glspectrum.c
# visualization/goom.c
# visualization/projectm.cpp
# visualization/vsxu.cpp
# visualization/visual/effects.c
# visualization/visual/fft.c
# visualization/visual/visual.c
# visualization/visual/window.c
)

find_package(ZLIB)
find_package(LibXml2)
if(LIBXML2_FOUND)
    list(APPEND vlcmodules_SOURCES misc/xml/libxml.c)
endif()
find_package(Curses)

find_package(Matroska)
if(MATROSKA_FOUND)
list(APPEND vlcmodules_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/demux/mkv/chapter_command.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/demux/mkv/Ebml_parser.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/demux/mkv/matroska_segment_parse.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/demux/mkv/stream_io_callback.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/demux/mkv/chapters.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/demux/mkv/events.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/demux/mkv/matroska_segment_seeker.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/demux/mkv/util.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/demux/mkv/demux.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/demux/mkv/matroska_segment.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/demux/mkv/mkv.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/demux/mkv/virtual_segment.cpp
)
endif()

if(BISON_FOUND AND FLEX_FOUND)
list(APPEND vlcmodules_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/demux/ttml.c
    ${CMAKE_CURRENT_SOURCE_DIR}/codec/ttml/encttml.c
    ${CMAKE_CURRENT_SOURCE_DIR}/codec/ttml/genttml.c
    ${CMAKE_CURRENT_SOURCE_DIR}/codec/ttml/substtml.c
    ${CMAKE_CURRENT_SOURCE_DIR}/codec/ttml/ttml.c
    ${CMAKE_CURRENT_SOURCE_DIR}/codec/webvtt/css_parser.c
    ${CMAKE_CURRENT_SOURCE_DIR}/codec/webvtt/css_style.c
    ${CMAKE_CURRENT_SOURCE_DIR}/codec/webvtt/encvtt.c
    ${CMAKE_CURRENT_SOURCE_DIR}/codec/webvtt/subsvtt.c
    ${CMAKE_CURRENT_SOURCE_DIR}/codec/webvtt/webvtt.c
    ${CMAKE_CURRENT_SOURCE_DIR}/demux/webvtt.c

    ${CMAKE_CURRENT_SOURCE_DIR}/misc/webservices/acoustid.c
    ${CMAKE_CURRENT_SOURCE_DIR}/misc/webservices/json.c
    ${CMAKE_CURRENT_SOURCE_DIR}/misc/webservices/musicbrainz.c
    ${CMAKE_CURRENT_SOURCE_DIR}/misc/fingerprinter.c
)
endif()

list(APPEND vlcmodules_SOURCES
access/amt.c
access/cache.c
access/concat.c
access/data.c
access/directory.c
access/dtv/access.c
access/file.c
access/fs.c
access/ftp.c
access/gopher.c
access/http.c
access/http/access.c
access/http/chunked.c
access/http/connmgr.c
access/http/file.c
access/http/h1conn.c
access/http/h2conn.c
access/http/h2frame.c
access/http/h2output.c
access/http/hpack.c
access/http/hpackenc.c
access/http/live.c
access/http/message.c
access/http/outfile.c
access/http/ports.c
access/http/resource.c
access/http/tunnel.c
access/idummy.c
access/imem-access.c
access/imem.c
access/mms/asf.c
access/mms/buffer.c
access/mms/mms.c
access/mms/mmsh.c
access/mms/mmstu.c
access/rtp/ac3.c
access/rtp/datagram.c
access/rtp/h264.c
access/rtp/input.c
access/rtp/mpeg12.c
access/rtp/opus.c
access/rtp/pcm.c
access/rtp/raw.c
access/rtp/rtp.c
access/rtp/rtpfmt.c
access/rtp/sdp.c
access/rtp/session.c
access/rtp/xiph.c
access/satip.c
access/sdp.c
access/shm.c
access/tcp.c
access/timecode.c
access/udp.c
access/vdr.c
access_output/dummy.c
access_output/file.c
access_output/http-put.c
access_output/http.c
audio_filter/audiobargraph_a.c
audio_filter/center.c
audio_filter/channel_mixer/dolby.c
audio_filter/channel_mixer/headphone.c
audio_filter/channel_mixer/mono.c
audio_filter/channel_mixer/remap.c
audio_filter/channel_mixer/simple.c
audio_filter/channel_mixer/trivial.c
audio_filter/chorus_flanger.c
audio_filter/compressor.c
audio_filter/equalizer.c
audio_filter/gain.c
audio_filter/karaoke.c
audio_filter/normvol.c
audio_filter/param_eq.c
audio_filter/resampler/ugly.c
audio_filter/scaletempo.c
audio_filter/stereo_pan.c
audio_filter/stereo_widen.c
audio_mixer/float.c
audio_mixer/integer.c
audio_output/adummy.c
audio_output/amem.c
audio_output/file.c
codec/adpcm.c
codec/aes3.c
codec/araw.c
codec/atsc_a65.c
codec/cc.c
codec/cdg.c
codec/cea708.c
codec/cvdsub.c
codec/ddummy.c
codec/dvbsub.c
codec/edummy.c
codec/g711.c
codec/hxxx_helper.c
codec/hxxx_helper_testdec.c
codec/lpcm.c
codec/rawvideo.c
codec/rtp-rawvid.c
codec/rtpvideo.c
codec/scte18.c
codec/scte27.c
codec/spdif.c
codec/stl.c
codec/subsdec.c
codec/substx3g.c
codec/subsusf.c
codec/svcdsub.c
codec/t140.c
codec/telx.c
codec/textst.c
codec/uleaddvaudio.c
control/dummy.c
control/gestures.c
control/hotkeys.c
control/motionlib.c
demux/aiff.c
demux/au.c
demux/caf.c
demux/cdg.c
demux/demuxdump.c
demux/directory.c
demux/dmxmus.c
demux/filter/noseek.c
demux/flac.c
demux/hx.c
demux/image.c
demux/mjpeg.c
demux/mock.c
demux/mpeg/es.c
demux/mpeg/h26x.c
demux/mpeg/mpgv.c
demux/mpeg/ps.c
demux/nsv.c
demux/nuv.c
demux/pva.c
demux/rawaud.c
demux/rawdv.c
demux/rawvid.c
demux/smf.c
demux/stl.c
demux/subtitle.c
demux/tta.c
demux/ty.c
demux/vc1.c
demux/vobsub.c
demux/voc.c
demux/wav.c
demux/xa.c
demux/xiph_metadata.c
keystore/file.c
keystore/list_util.c
keystore/memory.c
logger/console.c
logger/file.c
logger/json.c
meta_engine/folder.c
misc/audioscrobbler.c
misc/stats.c
packetizer/a52.c
packetizer/av1.c
packetizer/av1_obu.c
packetizer/copy.c
packetizer/dts.c
packetizer/dts_header.c
packetizer/flac.c
packetizer/h264.c
packetizer/h264_nal.c
packetizer/h264_slice.c
packetizer/hevc.c
packetizer/hevc_nal.c
packetizer/hxxx_common.c
packetizer/hxxx_nal.c
packetizer/hxxx_sei.c
packetizer/mjpeg.c
packetizer/mlp.c
packetizer/mpeg4audio.c
packetizer/mpeg4video.c
packetizer/mpegaudio.c
packetizer/mpegvideo.c
packetizer/vc1.c
stream_filter/adf.c
stream_filter/cache_read.c
stream_filter/hds/hds.c
stream_filter/prefetch.c
stream_filter/record.c
stream_filter/skiptags.c
stream_out/autodel.c
stream_out/bridge.c
stream_out/cycle.c
stream_out/delay.c
stream_out/display.c
stream_out/dummy.c
stream_out/duplicate.c
stream_out/es.c
stream_out/gather.c
stream_out/mosaic_bridge.c
stream_out/record.c
stream_out/rtcp.c
stream_out/rtp.c
stream_out/rtpfmt.c
stream_out/rtsp.c
stream_out/sdp_helper.c
stream_out/setid.c
stream_out/smem.c
stream_out/standard.c
stream_out/stats.c
stream_out/udp.c
text_renderer/tdummy.c
video_chroma/chain.c
video_chroma/copy.c
video_chroma/grey_yuv.c
video_chroma/i420_nv12.c
video_chroma/i420_rgb.c
video_chroma/i420_rgb16.c
video_chroma/i420_rgb8.c
# video_chroma/i420_yuy2.c
video_chroma/i422_i420.c
# video_chroma/i422_yuy2.c
video_chroma/orient.c
video_chroma/rv32.c
video_chroma/yuvp.c
video_chroma/yuy2_i420.c
video_chroma/yuy2_i422.c
video_filter/adjust.c
video_filter/adjust_sat_hue.c
video_filter/alphamask.c
video_filter/anaglyph.c
video_filter/antiflicker.c
video_filter/ball.c
video_filter/blend.cpp
video_filter/blendbench.c
video_filter/bluescreen.c
video_filter/canvas.c
video_filter/colorthres.c
video_filter/croppadd.c
video_filter/deinterlace/algo_basic.c
video_filter/deinterlace/algo_ivtc.c
video_filter/deinterlace/algo_phosphor.c
video_filter/deinterlace/algo_x.c
video_filter/deinterlace/algo_yadif.c
video_filter/deinterlace/common.c
video_filter/deinterlace/deinterlace.c
video_filter/deinterlace/helpers.c
video_filter/deinterlace/merge.c
video_filter/edgedetection.c
video_filter/erase.c
video_filter/extract.c
video_filter/formatcrop.c
video_filter/fps.c
video_filter/freeze.c
video_filter/gaussianblur.c
video_filter/gradfun.c
video_filter/gradient.c
video_filter/grain.c
video_filter/hqdn3d.c
video_filter/invert.c
video_filter/magnify.c
video_filter/mirror.c
video_filter/motionblur.c
video_filter/motiondetect.c
video_filter/oldmovie.c
video_filter/posterize.c
video_filter/psychedelic.c
video_filter/puzzle/puzzle.c
video_filter/puzzle/puzzle_bezier.c
video_filter/puzzle/puzzle_lib.c
video_filter/puzzle/puzzle_mgt.c
video_filter/puzzle/puzzle_pce.c
video_filter/ripple.c
video_filter/rotate.c
video_filter/scale.c
video_filter/scene.c
video_filter/sepia.c
video_filter/sharpen.c
video_filter/transform.c
video_filter/vhs.c
video_filter/wave.c
video_output/flaschen.c
video_output/splitter.c
video_output/vdummy.c
video_output/vgl.c
video_output/vmem.c
video_output/wdummy.c
video_output/wextern.c
video_output/yuv.c
video_splitter/clone.c
video_splitter/wall.c
)

if(HAVE_GL)
list(APPEND vlcmodules_SOURCES
    video_output/opengl/display.c
    video_output/opengl/filter.c
    video_output/opengl/filter_draw.c
    video_output/opengl/filter_mock.c
    video_output/opengl/filters.c
    video_output/opengl/gl_api.c
    video_output/opengl/gl_util.c
    video_output/opengl/importer.c
    video_output/opengl/interop.c
    video_output/opengl/interop_sw.c
    video_output/opengl/picture.c
    video_output/opengl/renderer.c
    video_output/opengl/sampler.c
    video_output/opengl/sub_renderer.c
    video_output/opengl/vout_helper.c
    video_filter/opengl.c
    video_filter/deinterlace/glblend.c
)
endif()

if (HAVE_ZLIB)
list(APPEND vlcmodules_SOURCES
     stream_filter/inflate.c
)
endif()

if (HAVE_SYSLOG)
list(APPEND vlcmodules_SOURCES
     logger/syslog.c
)
endif()

if (NOT WIN32 AND NOT ANDROID AND NOT EMSCRIPTEN)
list(APPEND vlcmodules_SOURCES
     demux/ytdl.c
)
endif()

if (NOT WIN32 AND NOT CMAKE_SYSTEM_NAME MATCHES "tvOS")
list(APPEND vlcmodules_SOURCES
    stream_filter/decomp.c
)
endif()

if (LINUX AND NOT ANDROID)
list(APPEND vlcmodules_SOURCES
    access/dtv/en50221.c
    access/dtv/linux.c
)
endif()

if (APPLE)
list(APPEND vlcmodules_SOURCES
    misc/securetransport.c
)
endif()

# TODO: compile plugin with -DPLUGIN_SSE2
# set(vlcmodules_X86_SOURCES
# #video_filter/deinterlace/yadif_x86.asm
# video_chroma/i420_rgb16_x86.c
# )

set(vlcmodules_ARM64_SOURCES
isa/aarch64/simd/deinterlace.c
isa/aarch64/simd/merge.S
)

set(vlcmodules_ARM64_SVE_SOURCES
isa/aarch64/sve/deinterlace.c
isa/aarch64/sve/merge.S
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
access/avcapture.m
audio_output/coreaudio_common.c
codec/audiotoolbox_midi.c
codec/videotoolbox/dpb.c
codec/videotoolbox/pacer.c
codec/videotoolbox/decoder.c
codec/videotoolbox/encoder.c
codec/vt_utils.c
keystore/keychain.m
services_discovery/bonjour.m
video_chroma/cvpx.c
video_filter/ci_filters.m
video_output/apple/VLCCVOpenGLProvider.m
video_output/opengl/interop_cvpx.m
)

## MACOS Cocoa
set(vlcmodules_APPLE_MACOS_SOURCES
access/avaudiocapture.m
access/cdda.c
access/screen/mac.c
access/screen/screen.c
access/vcd/cdrom.c  ## Needs IOKit
access/vcd/vcd.c
audio_output/auhal.c
control/cli/cli.c
control/cli/player.c
control/cli/playlist.c
gui/ncurses.c
misc/inhibit/iokit-inhibit.c  ## Needs IOKit
notify/osx_notifications.m  ## Needs Cocoa.h
text_renderer/nsspeechsynthesizer.m  ## Needs Cocoa.h
video_output/caopengllayer.m  ## Needs Cocoa.h
video_output/macosx.m  ## Needs Cocoa.h
video_output/window_macosx.m  ## Needs Cocoa.h
)
## UIKit
set(vlcmodules_APPLE_IOS_SOURCES
audio_output/audiounit_ios.m  ## CoreAudio + AVFoundation
misc/inhibit/uikit-inhibit.m  ## Needs UIKit.h
video_output/apple/VLCOpenGLES2VideoView.m  ## Needs UIKit.h
video_output/apple/VLCVideoUIView.m  ## Needs UIKit.h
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
        keystore/file_crypt_win32.c
        access/dtv/bdagraph.cpp
    )
    list(APPEND vlcmodules_PUBLIC_LIBRARIES strmiids crypt32)
elseif(ANDROID)
    list(APPEND vlcmodules_SOURCES keystore/file_crypt_android.c)
endif()


# list(APPEND vlcmodules_SOURCES
# codec/png.c
# codec/jpeg.c
# )

# Do not move the source_group line
source_group(TREE ${CMAKE_CURRENT_SOURCE_DIR} FILES
    ${vlcmodules_PRIVATE_HEADERS}
    ${vlcmodules_SOURCES})

if(NOT BUILD_SHARED_LIBS)
    list(APPEND vlcmodules_SOURCES static-module-list.c)
endif()

add_library(vlcmodules
    ${vlcmodules_PRIVATE_HEADERS} ${vlcmodules_SOURCES}
    ${BISON_CSSGrammar_OUTPUTS}   ${FLEX_CSSLexer_OUTPUTS}
    ${BISON_JSONGrammar_OUTPUTS}  ${FLEX_JSONLexer_OUTPUTS}
)

target_include_directories(vlcmodules PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

foreach(x IN LISTS vlcmodules_SOURCES)
    get_filename_component(FILENAME "${x}" NAME_WLE)
    string(REGEX MATCH "([^.]+)\." MODULE_NAME ${x})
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
    video_chroma/i420_rgb8.c
    video_chroma/i420_rgb16.c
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
        audio_output/audiounit_ios.m
        text_renderer/nsspeechsynthesizer.m
        video_filter/ci_filters.m
        video_output/macosx.m
        video_output/caopengllayer.m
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
