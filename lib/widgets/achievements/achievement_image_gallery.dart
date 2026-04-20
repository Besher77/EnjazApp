import 'package:enjaz_app/modules/achievements/model/achievement_attachment.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Fullscreen pager with pinch-zoom per image. Opens from thumbnails.
void showAchievementImageGallery(
  BuildContext context, {
  required List<AchievementAttachment> attachments,
  int initialIndex = 0,
}) {
  if (attachments.isEmpty) return;
  final safeIndex = initialIndex.clamp(0, attachments.length - 1);
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => _AchievementImageGalleryPage(
        attachments: attachments,
        initialIndex: safeIndex,
      ),
    ),
  );
}

class _AchievementImageGalleryPage extends StatefulWidget {
  const _AchievementImageGalleryPage({
    required this.attachments,
    required this.initialIndex,
  });

  final List<AchievementAttachment> attachments;
  final int initialIndex;

  @override
  State<_AchievementImageGalleryPage> createState() =>
      _AchievementImageGalleryPageState();
}

class _AchievementImageGalleryPageState
    extends State<_AchievementImageGalleryPage> {
  late final PageController _pageController;
  late int _currentPage;
  final Map<int, TransformationController> _transforms = {};

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    for (final c in _transforms.values) {
      c.dispose();
    }
    super.dispose();
  }

  TransformationController _controllerFor(int index) {
    return _transforms.putIfAbsent(index, () {
      final c = TransformationController();
      c.addListener(_onTransformUpdate);
      return c;
    });
  }

  void _onTransformUpdate() {
    if (!mounted) return;
    setState(() {});
  }

  bool _transformAtRest(TransformationController? c) {
    if (c == null) return true;
    final m = c.value;
    final s = m.getMaxScaleOnAxis();
    final scaleOk = (s - 1.0).abs() < 0.02;
    final t = m.getTranslation();
    final panOk = t.x.abs() < 2 && t.y.abs() < 2 && t.z.abs() < 2;
    return scaleOk && panOk;
  }

  bool get _pageSwipeEnabled {
    final c = _transforms[_currentPage];
    return _transformAtRest(c);
  }

  void _onPageChanged(int index) {
    final prev = _currentPage;
    if (prev != index) {
      _transforms[prev]?.value = Matrix4.identity();
    }
    setState(() => _currentPage = index);
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.attachments.length;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: 0.94),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: total > 1
            ? Text(
                'achievement_image_viewer_title'.trParams({
                  'current': '${_currentPage + 1}',
                  'total': '$total',
                }),
                style: const TextStyle(fontWeight: FontWeight.w600),
              )
            : Text(
                'achievement_image_viewer_single'.tr,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
      ),
      extendBodyBehindAppBar: false,
      body: PageView.builder(
        controller: _pageController,
        physics: _pageSwipeEnabled
            ? const PageScrollPhysics()
            : const NeverScrollableScrollPhysics(),
        onPageChanged: _onPageChanged,
        itemCount: total,
        itemBuilder: (context, index) {
          return _GalleryZoomPage(
            attachment: widget.attachments[index],
            transformationController: _controllerFor(index),
            scheme: scheme,
          );
        },
      ),
    );
  }
}

class _GalleryZoomPage extends StatelessWidget {
  const _GalleryZoomPage({
    required this.attachment,
    required this.transformationController,
    required this.scheme,
  });

  final AchievementAttachment attachment;
  final TransformationController transformationController;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return InteractiveViewer(
          transformationController: transformationController,
          minScale: 0.85,
          maxScale: 4,
          clipBehavior: Clip.none,
          boundaryMargin: const EdgeInsets.all(160),
          child: Center(
            child: _GalleryImage(
              attachment: attachment,
              maxWidth: constraints.maxWidth,
              maxHeight: constraints.maxHeight,
              scheme: scheme,
            ),
          ),
        );
      },
    );
  }
}

class _GalleryImage extends StatelessWidget {
  const _GalleryImage({
    required this.attachment,
    required this.maxWidth,
    required this.maxHeight,
    required this.scheme,
  });

  final AchievementAttachment attachment;
  final double maxWidth;
  final double maxHeight;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final url = attachment.downloadUrl;
    if (url != null && url.isNotEmpty) {
      return Image.network(
        url,
        fit: BoxFit.contain,
        width: maxWidth,
        height: maxHeight,
        alignment: Alignment.center,
        loadingBuilder: (context, child, event) {
          if (event == null) return child;
          return SizedBox(
            width: maxWidth * 0.5,
            height: maxHeight * 0.35,
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: scheme.primary,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) =>
            _broken(context, maxWidth * 0.5),
      );
    }
    if (attachment.localPreviewBytes != null) {
      return Image.memory(
        attachment.localPreviewBytes!,
        fit: BoxFit.contain,
        width: maxWidth,
        height: maxHeight,
        errorBuilder: (context, error, stackTrace) =>
            _broken(context, maxWidth * 0.5),
      );
    }
    return _broken(context, maxWidth * 0.5);
  }

  Widget _broken(BuildContext context, double size) {
    return SizedBox(
      width: size,
      height: size,
      child: Icon(
        Icons.broken_image_outlined,
        size: 56,
        color: Colors.white.withValues(alpha: 0.55),
      ),
    );
  }
}
