import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:mapman/utils/constants/color_constants.dart';
import 'package:mapman/views/widgets/action_bar.dart';
import 'package:mapman/views/widgets/custom_safearea.dart';
import 'package:mapman/views/widgets/custom_snackbar.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:syncfusion_flutter_core/theme.dart';

class InvoicePdf extends StatefulWidget {
  const InvoicePdf({super.key, required this.pdfUrl});

  final String pdfUrl;

  @override
  State<InvoicePdf> createState() => _InvoicePdfState();
}

class _InvoicePdfState extends State<InvoicePdf> {
  final ValueNotifier<bool> loadingNotifier = ValueNotifier(false);


  Future<void> downloadPdf() async {
    try {
      loadingNotifier.value = true;

      final response = await Dio().get<List<int>>(
        widget.pdfUrl,
        options: Options(
          responseType: ResponseType.bytes,
          followRedirects: true,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.data == null || response.data!.isEmpty) {
        throw Exception('PDF file is empty');
      }

      final Uint8List bytes = Uint8List.fromList(response.data!);

      final savedPath = await FileSaver.instance.saveAs(
        name: 'MapmanBannerInvoice_${DateTime.now().millisecondsSinceEpoch}',
        bytes: bytes,
        fileExtension: 'pdf',
        mimeType: MimeType.pdf,
      );

      if (!mounted) return;

      if (savedPath == null || savedPath.isEmpty) {
        CustomToast.show(
          context,
          title: 'PDF download cancelled',
          isError: true,
        );
        return;
      }

      debugPrint('Saved file: $savedPath');

      CustomToast.show(
        context,
        title: 'Invoice downloaded successfully',
      );
    } catch (e) {
      if (!mounted) return;

      CustomToast.show(
        context,
        title: 'Download failed: $e',
        isError: true,
      );

      debugPrint('PDF Download Error: $e');
    } finally {
      loadingNotifier.value = false;
    }
  }


  @override
  void dispose() {
    // TODO: implement dispose
    loadingNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackgroundDark,
        appBar: ActionBar(
          title: 'Invoice PDF',
          action: ValueListenableBuilder(
            valueListenable: loadingNotifier,
            builder: (context, value, _) {
              if (value) {
                return Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 4,
                      color: AppColors.primary,
                    ),
                  ),
                );
              } else {
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: IconButton(
                    icon: const Icon(Icons.download, size: 20),
                    tooltip: 'Download Invoice',
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.whiteText,
                      disabledBackgroundColor: Colors.grey.shade400,
                      disabledForegroundColor: AppColors.whiteText,
                      padding: const EdgeInsets.all(8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: downloadPdf,
                  ),
                );
              }
            },
          ),
        ),
        body: SfPdfViewerTheme(
          data: SfPdfViewerThemeData(
            backgroundColor: AppColors.white
          ),
          child: Container(
            margin: EdgeInsets.all(10),
            child: SfPdfViewer.network(
              widget.pdfUrl,
              pageLayoutMode: PdfPageLayoutMode.continuous,
              onDocumentLoadFailed: (PdfDocumentLoadFailedDetails details) {
                debugPrint('Error loading PDF: ${details.error}');
              },
            ),
          ),
        )
      ),
    );
  }
}
