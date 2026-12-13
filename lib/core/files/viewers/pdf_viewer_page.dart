import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';

import '../viewable_file.dart';
import 'file_loader.dart';

/// عارض PDF: تمرير عمودي وتكبير بإصبعين، مع رقم الصفحة الحالية.
class PdfViewerPage extends StatelessWidget {
  const PdfViewerPage({super.key, required this.pdf});

  final ViewableFile pdf;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          pdf.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 15),
        ),
      ),
      body: FileLoader(
        file: pdf,
        builder: (context, file) => _PdfBody(file: file),
      ),
    );
  }
}

class _PdfBody extends StatefulWidget {
  const _PdfBody({required this.file});

  final File file;

  @override
  State<_PdfBody> createState() => _PdfBodyState();
}

class _PdfBodyState extends State<_PdfBody> {
  late final PdfControllerPinch _controller;

  @override
  void initState() {
    super.initState();
    _controller = PdfControllerPinch(
      document: PdfDocument.openFile(widget.file.path),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PdfViewPinch(controller: _controller),
        Positioned(
          left: 0,
          right: 0,
          bottom: 16,
          child: SafeArea(
            top: false,
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: PdfPageNumber(
                  controller: _controller,
                  builder: (context, loadingState, page, pagesCount) {
                    return Text(
                      '$page / ${pagesCount ?? 0}',
                      style: const TextStyle(color: Colors.white),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
