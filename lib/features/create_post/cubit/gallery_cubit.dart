import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:photo_manager/photo_manager.dart';

import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/features/create_post/models/gallery_attachment.dart';
import 'package:hywork/features/create_post/services/device_camera.dart';
import 'package:hywork/features/create_post/services/gallery_media_preparer.dart';

enum GalleryTab { photo, video, file }

enum GalleryStatus { initial, loading, ready, denied, failure }

/// An album of the phone and how many items it holds.
typedef GalleryAlbum = ({AssetPathEntity path, int count});

class GalleryState {
  const GalleryState({
    this.tab = GalleryTab.photo,
    this.status = GalleryStatus.initial,
    this.assets = const [],
    this.captured = const [],
    this.selected = const [],
    this.current,
    this.multiSelect = true,
    this.album,
    this.loadingMore = false,
    this.hasMore = false,
    this.isPickingFiles = false,
    this.isPreparing = false,
    this.errorMessage,
    this.permission,
    this.loadMoreFailed = false,
  });

  final GalleryTab tab;
  final GalleryStatus status;
  final List<AssetEntity> assets;

  /// Photos and videos taken from this screen, newest first.
  final List<GalleryAttachment> captured;
  final List<GalleryAttachment> selected;

  /// The item in the large preview.
  final GalleryAttachment? current;

  /// Whether a tap adds to the selection instead of replacing it.
  final bool multiSelect;

  /// The album shown; null until the gallery is read.
  final AssetPathEntity? album;
  final bool loadingMore;
  final bool hasMore;
  final bool isPickingFiles;
  final bool isPreparing;
  final String? errorMessage;
  final PermissionState? permission;
  final bool loadMoreFailed;
  bool get limitedAccess =>
      tab != GalleryTab.file && permission == PermissionState.limited;

  /// What was taken with the camera for the open tab.
  List<GalleryAttachment> get tabCaptured => [
    for (final item in captured)
      if (item.isVideo == (tab == GalleryTab.video)) item,
  ];

  /// The place of an item in the selection, counted from 1; 0 when it is not
  /// selected.
  int numberOf(String id) => selected.indexWhere((item) => item.id == id) + 1;

  GalleryState copyWith({
    GalleryTab? tab,
    GalleryStatus? status,
    List<AssetEntity>? assets,
    List<GalleryAttachment>? captured,
    List<GalleryAttachment>? selected,
    GalleryAttachment? Function()? current,
    bool? multiSelect,
    AssetPathEntity? album,
    bool? loadingMore,
    bool? hasMore,
    bool? isPickingFiles,
    bool? isPreparing,
    String? errorMessage,
    PermissionState? permission,
    bool? loadMoreFailed,
  }) {
    return GalleryState(
      tab: tab ?? this.tab,
      status: status ?? this.status,
      assets: assets ?? this.assets,
      captured: captured ?? this.captured,
      selected: selected ?? this.selected,
      current: current == null ? this.current : current(),
      multiSelect: multiSelect ?? this.multiSelect,
      album: album ?? this.album,
      loadingMore: loadingMore ?? this.loadingMore,
      hasMore: hasMore ?? this.hasMore,
      isPickingFiles: isPickingFiles ?? this.isPickingFiles,
      isPreparing: isPreparing ?? this.isPreparing,
      errorMessage: errorMessage,
      permission: permission ?? this.permission,
      loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
    );
  }
}

class GalleryCubit extends Cubit<GalleryState> {
  GalleryCubit({
    GalleryMediaPreparer? mediaPreparer,
    Future<List<PlatformFile>> Function()? filePicker,
    Future<void> Function(RequestType)? limitedPicker,
    this._camera = const DeviceCamera(),
    bool multiSelect = true,
    this.selectNewest = false,
    this.maxItems,
  }) : _mediaPreparer = mediaPreparer ?? GalleryMediaPreparer(),
       _filePicker = filePicker ?? _pickDeviceFiles,
       _limitedPicker = limitedPicker ?? _presentLimited,
       super(GalleryState(multiSelect: multiSelect));

  final Future<List<PlatformFile>> Function() _filePicker;
  final GalleryMediaPreparer _mediaPreparer;
  final Future<void> Function(RequestType) _limitedPicker;
  final DeviceCamera _camera;

  /// Opens with the newest photo already chosen, as Instagram does.
  final bool selectNewest;

  /// How many items can be chosen together; null for no limit.
  final int? maxItems;

  Future<List<GalleryAttachment>?> prepareSelection({
    bool forPost = false,
  }) async {
    if (state.isPreparing || state.isPickingFiles || state.selected.isEmpty) {
      return null;
    }
    emit(state.copyWith(isPreparing: true));
    try {
      final prepared = await _mediaPreparer.prepare(
        state.selected,
        forPost: forPost,
      );
      if (isClosed) return null;
      emit(state.copyWith(selected: prepared, isPreparing: false));
      return prepared;
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isPreparing: false,
            errorMessage: AppStrings.mediaUnavailable,
          ),
        );
      }
      return null;
    }
  }

  static Future<void> _presentLimited(RequestType type) =>
      PhotoManager.presentLimited(type: type);
  static Future<List<PlatformFile>> _pickDeviceFiles() =>
      FilePicker.pickFiles(type: FileType.any);

  static const int _pageSize = 60;

  AssetPathEntity? _album;
  int _nextPage = 0;
  int _totalAssets = 0;
  int _loadVersion = 0;
  bool _loading = false, _refreshPending = false;
  bool _managingAccess = false, _capturing = false;

  /// The single choice made in each tab, to find it again on coming back.
  final _choiceOfTab = <GalleryTab, GalleryAttachment>{};

  RequestType _type(GalleryTab tab) =>
      tab == GalleryTab.video ? RequestType.video : RequestType.image;
  PermissionRequestOption _permissionOption(GalleryTab tab) =>
      PermissionRequestOption(
        androidPermission: AndroidPermission(
          type: _type(tab),
          mediaLocation: false,
        ),
      );

  /// Reads the open album again without clearing what is on screen.
  Future<void> refresh() async {
    if (isClosed ||
        state.tab == GalleryTab.file ||
        state.status == GalleryStatus.initial ||
        state.isPickingFiles) {
      return;
    }
    if (_managingAccess || _loading) {
      _refreshPending = true;
      return;
    }
    await _load(requestPermission: false, keep: true);
  }

  Future<void> manageAccess() async {
    if (isClosed || _managingAccess || !state.limitedAccess || _loading) {
      return;
    }
    final tab = state.tab, version = _loadVersion;
    _managingAccess = true;
    try {
      await _limitedPicker(_type(tab));
    } catch (_) {
      if (!isClosed && version == _loadVersion) {
        emit(state.copyWith(errorMessage: AppStrings.galleryLoadFailed));
      }
    } finally {
      _managingAccess = false;
    }
    if (!isClosed && version == _loadVersion) await refresh();
  }

  Future<void> load() => changeTab(GalleryTab.photo);

  Future<void> changeTab(
    GalleryTab tab, {
    bool requestPermission = true,
  }) async {
    if (tab != state.tab && !state.multiSelect) {
      // One item at a time: what is chosen belongs to the open tab.
      final choice = state.selected.firstOrNull;
      if (choice == null) {
        _choiceOfTab.remove(state.tab);
      } else {
        _choiceOfTab[state.tab] = choice;
      }
      final known = _choiceOfTab[tab];
      emit(
        state.copyWith(
          tab: tab,
          selected: [?known],
          current: () => known,
          assets: const [],
        ),
      );
    }
    _album = null;

    if (tab == GalleryTab.file) {
      _loadVersion++;
      _loading = _refreshPending = false;
      emit(
        state.copyWith(
          tab: tab,
          status: GalleryStatus.ready,
          assets: const [],
          hasMore: false,
          loadingMore: false,
          loadMoreFailed: false,
        ),
      );

      if (!state.selected.any((item) => item.isFile)) await pickFiles();
      return;
    }

    emit(state.copyWith(tab: tab));
    await _load(requestPermission: requestPermission);
  }

  /// The albums that hold something for the open tab, the whole gallery first.
  Future<List<GalleryAlbum>> albums() async {
    final paths = await PhotoManager.getAssetPathList(type: _type(state.tab));
    final counts = await Future.wait([
      for (final path in paths) path.assetCountAsync,
    ]);
    return [
      for (final (index, path) in paths.indexed)
        if (counts[index] > 0) (path: path, count: counts[index]),
    ];
  }

  Future<void> openAlbum(AssetPathEntity album) async {
    if (state.tab == GalleryTab.file || album.id == state.album?.id) return;
    _album = album.isAll ? null : album;
    await _load(requestPermission: false);
  }

  Future<void> _load({
    required bool requestPermission,
    bool keep = false,
  }) async {
    final version = ++_loadVersion;
    final tab = state.tab;
    _loading = true;
    _refreshPending = false;
    keep = keep && state.status == GalleryStatus.ready;
    // A refresh reads as many pages again as are on screen.
    final pages = keep && _nextPage > 1 ? _nextPage : 1;

    if (!keep) {
      emit(
        state.copyWith(
          status: GalleryStatus.loading,
          assets: const [],
          hasMore: false,
          loadingMore: false,
          loadMoreFailed: false,
        ),
      );
    }

    try {
      final option = _permissionOption(tab);
      final permission = requestPermission
          ? await PhotoManager.requestPermissionExtend(requestOption: option)
          : await PhotoManager.getPermissionState(requestOption: option);

      if (isClosed || version != _loadVersion) return;

      emit(state.copyWith(permission: permission));

      if (!permission.hasAccess) {
        emit(
          state.copyWith(
            status: GalleryStatus.denied,
            assets: const [],
            hasMore: false,
            loadingMore: false,
          ),
        );
        return;
      }

      final album =
          _album ??
          (await PhotoManager.getAssetPathList(
            type: _type(tab),
            onlyAll: true,
          )).firstOrNull;

      if (isClosed || version != _loadVersion) return;

      var items = const <AssetEntity>[];
      var total = 0;
      if (album != null) {
        total = await album.assetCountAsync;
        if (isClosed || version != _loadVersion) return;
        items = await album.getAssetListPaged(page: 0, size: pages * _pageSize);
        if (isClosed || version != _loadVersion) return;
      }

      _album = album;
      _nextPage = pages;
      _totalAssets = total;

      final newest =
          selectNewest &&
              !state.multiSelect &&
              state.selected.isEmpty &&
              items.isNotEmpty
          ? GalleryAttachment.fromAsset(items.first)
          : null;
      emit(
        state.copyWith(
          status: GalleryStatus.ready,
          assets: items,
          album: album,
          hasMore: _nextPage * _pageSize < _totalAssets,
          loadingMore: false,
          loadMoreFailed: false,
          selected: newest == null ? null : [newest],
          current: newest == null ? null : () => newest,
        ),
      );
    } catch (_) {
      if (isClosed || version != _loadVersion) return;

      // A refresh that fails leaves the photos that are already shown.
      if (keep) return;
      emit(
        state.copyWith(
          status: GalleryStatus.failure,
          errorMessage: AppStrings.yourGalleryLoadFailed,
          hasMore: false,
        ),
      );
    } finally {
      if (version == _loadVersion) {
        _loading = false;
        if (!isClosed && _refreshPending) {
          _refreshPending = false;
          await refresh();
        }
      }
    }
  }

  Future<void> loadMore({bool retry = false}) async {
    if (state.status != GalleryStatus.ready ||
        state.loadingMore ||
        !state.hasMore ||
        (state.loadMoreFailed && !retry) ||
        _loading ||
        _album == null) {
      return;
    }

    final version = _loadVersion;
    final album = _album!;

    emit(state.copyWith(loadingMore: true, loadMoreFailed: false));

    try {
      final items = await album.getAssetListPaged(
        page: _nextPage,
        size: _pageSize,
      );

      if (isClosed || version != _loadVersion) return;

      _nextPage++;

      emit(
        state.copyWith(
          assets: [...state.assets, ...items],
          hasMore: _nextPage * _pageSize < _totalAssets,
          loadingMore: false,
        ),
      );
    } catch (_) {
      if (isClosed || version != _loadVersion) return;

      emit(state.copyWith(loadingMore: false, loadMoreFailed: true));
    }
  }

  void _report(String message) {
    // Cleared first, so the same message can be shown twice in a row.
    emit(state.copyWith());
    emit(state.copyWith(errorMessage: message));
  }

  bool _full(int count) {
    final limit = maxItems;
    if (limit == null || count < limit) return false;
    _report(CreatePostStrings.maxItems(limit));
    return true;
  }

  /// Chooses [item] as Instagram does: a tap shows it in the preview, and with
  /// several allowed also adds it. Tapping the one in the preview takes it out.
  void choose(GalleryAttachment item) {
    if (state.isPreparing) return;
    final index = state.numberOf(item.id) - 1;
    if (!state.multiSelect) {
      final chosen = index < 0 ? item : state.selected[index];
      emit(state.copyWith(selected: [chosen], current: () => chosen));
    } else if (index < 0) {
      if (_full(state.selected.length)) return;
      emit(
        state.copyWith(
          selected: [...state.selected, item],
          current: () => item,
        ),
      );
    } else if (state.current?.id == item.id) {
      removeAttachment(item);
    } else {
      show(item);
    }
  }

  /// Puts a selected item in the preview.
  void show(GalleryAttachment item) {
    final index = state.numberOf(item.id) - 1;
    if (index < 0 || state.current?.id == item.id) return;
    emit(state.copyWith(current: () => state.selected[index]));
  }

  void setMultiSelect(bool value) {
    if (state.isPreparing || value == state.multiSelect) return;
    if (value) {
      emit(state.copyWith(multiSelect: true));
      return;
    }
    final current = state.current;
    final index = current == null ? -1 : state.numberOf(current.id) - 1;
    final kept = index < 0 ? state.selected.lastOrNull : state.selected[index];
    emit(
      state.copyWith(
        multiSelect: false,
        selected: [?kept],
        current: () => kept,
      ),
    );
  }

  /// Turns on selecting several, starting with [item].
  void startMultiSelect(GalleryAttachment item) {
    if (state.isPreparing) return;
    if (!state.multiSelect) {
      emit(state.copyWith(multiSelect: true));
    }
    if (state.numberOf(item.id) == 0) {
      choose(item);
    } else {
      show(item);
    }
  }

  void toggleSelection(AssetEntity asset) {
    if (state.isPreparing) return;
    final attachment = GalleryAttachment.fromAsset(asset);

    final updated = List<GalleryAttachment>.of(state.selected);

    final index = updated.indexWhere((item) => item.id == attachment.id);

    if (index >= 0) {
      updated.removeAt(index);
    } else {
      if (_full(updated.length)) return;
      updated.add(attachment);
    }

    emit(state.copyWith(selected: updated));
  }

  void removeAttachment(GalleryAttachment attachment) {
    if (state.isPreparing) return;
    final index = state.numberOf(attachment.id) - 1;
    if (index < 0) return;
    final updated = List<GalleryAttachment>.of(state.selected)..removeAt(index);

    emit(
      state.copyWith(
        selected: updated,
        // The preview moves on to the item that took its place.
        current: state.current?.id != attachment.id
            ? null
            : () => updated.isEmpty
                  ? null
                  : updated[index.clamp(0, updated.length - 1)],
      ),
    );
  }

  /// Puts the edited version of an item in the place of the item itself.
  void replaceAttachment(GalleryAttachment attachment) {
    if (state.isPreparing) return;
    List<GalleryAttachment> replaced(List<GalleryAttachment> items) => [
      for (final item in items) item.id == attachment.id ? attachment : item,
    ];
    emit(
      state.copyWith(
        selected: replaced(state.selected),
        captured: replaced(state.captured),
        current: state.current?.id == attachment.id ? () => attachment : null,
      ),
    );
  }

  /// Opens the camera and chooses what was taken with it.
  Future<void> capture() async {
    if (_capturing || state.isPreparing || state.isPickingFiles) return;
    if (state.multiSelect && _full(state.selected.length)) return;
    _capturing = true;
    try {
      final taken = state.tab == GalleryTab.video
          ? await _camera.recordVideo()
          : await _camera.takePhoto();
      if (isClosed || taken == null) return;
      emit(state.copyWith(captured: [taken, ...state.captured]));
      choose(taken);
    } on PlatformException catch (error) {
      if (isClosed) return;
      _report(
        error.code.toLowerCase().contains('access')
            ? AppStrings.cameraAccessDenied
            : AppStrings.cameraCaptureFailed,
      );
    } catch (_) {
      if (!isClosed) _report(AppStrings.cameraCaptureFailed);
    } finally {
      _capturing = false;
    }
  }

  Future<void> pickFiles() async {
    if (state.isPickingFiles || state.isPreparing) return;

    emit(state.copyWith(isPickingFiles: true));

    try {
      final files = await _filePicker();

      if (isClosed) return;

      final updated = [
        for (final item in state.selected)
          if (state.multiSelect || item.isFile) item,
      ];
      final before = updated.length;
      var tooMany = false;

      for (final file in files) {
        final attachment = GalleryAttachment.fromFile(file);

        if (updated.any((item) => item.id == attachment.id)) continue;
        if (maxItems != null && updated.length >= maxItems!) {
          tooMany = true;
          break;
        }
        updated.add(attachment);
      }

      emit(
        state.copyWith(
          selected: updated,
          current: updated.length > before ? () => updated.last : null,
          multiSelect: state.multiSelect || updated.length > 1,
          isPickingFiles: false,
          errorMessage: tooMany ? CreatePostStrings.maxItems(maxItems!) : null,
        ),
      );
    } catch (_) {
      if (isClosed) return;

      emit(
        state.copyWith(
          isPickingFiles: false,
          errorMessage: AppStrings.filesSelectionFailed,
        ),
      );
    }
  }
}
