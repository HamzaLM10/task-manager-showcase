import 'package:flutter/material.dart';

import '../viewable_file.dart';
import 'file_loader.dart';

/// عارض صور بملء الشاشة: تمرير بين الصور، وتكبير بإصبعين أو بالنقر المزدوج.
class ImageViewerPage extends StatefulWidget {
  const ImageViewerPage({
    super.key,
    required this.images,
    required this.initialIndex,
  });

  final List<ViewableFile> images;
  final int initialIndex;

  @override
  State<ImageViewerPage> createState() => _ImageViewerPageState();
}

class _ImageViewerPageState extends State<ImageViewerPage> {
  late final PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          images[_index].name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 15),
        ),
        actions: [
          if (images.length > 1)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 16),
              child: Center(
                child: Text(
                  '${_index + 1} / ${images.length}',
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            ),
        ],
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: images.length,
        onPageChanged: (value) => setState(() => _index = value),
        itemBuilder: (context, index) {
          return FileLoader(
            file: images[index],
            builder: (context, file) {
              return _ZoomableImage(
                image: Image.file(
                  file,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(
                        Icons.broken_image_rounded,
                        color: Colors.white54,
                        size: 48,
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// تكبير بإصبعين، وبالنقر المزدوج يتبدّل بين الحجم العادي وتكبير 2.5 مرة.
class _ZoomableImage extends StatefulWidget {
  const _ZoomableImage({required this.image});

  final Widget image;

  @override
  State<_ZoomableImage> createState() => _ZoomableImageState();
}

class _ZoomableImageState extends State<_ZoomableImage> {
  final TransformationController _controller = TransformationController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleZoom() {
    final isZoomed = _controller.value.getMaxScaleOnAxis() > 1.01;
    _controller.value =
        isZoomed ? Matrix4.identity() : Matrix4.diagonal3Values(2.5, 2.5, 1);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: _toggleZoom,
      child: InteractiveViewer(
        transformationController: _controller,
        minScale: 1,
        maxScale: 5,
        child: Center(child: widget.image),
      ),
    );
  }
}
