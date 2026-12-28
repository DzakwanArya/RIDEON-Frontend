import 'dart:async';

import 'package:flutter/material.dart';

import '../../../shared/widgets/app_loading.dart';

/// Halaman khusus simulasi full screen loading.
class FullScreenLoadingPreviewPage extends StatefulWidget {
  final Duration duration;

  const FullScreenLoadingPreviewPage({
    super.key,
    this.duration = const Duration(seconds: 3),
  });

  @override
  State<FullScreenLoadingPreviewPage> createState() =>
      _FullScreenLoadingPreviewPageState();
}

class _FullScreenLoadingPreviewPageState
    extends State<FullScreenLoadingPreviewPage> {
  // Timer untuk mengatur durasi simulasi
  Timer? _loadingTimer;

  @override
  void initState() {
    super.initState();

    _startLoading();
  }

  // Menjalankan simulasi loading
  void _startLoading() {
    _loadingTimer = Timer(widget.duration, () {
      // Memastikan halaman masih aktif
      if (!mounted) return;

      // Memastikan route loading berada di posisi teratas
      if (ModalRoute.of(context)?.isCurrent != true) {
        return;
      }

      // Kembali dengan hasil simulasi berhasil
      Navigator.of(context).pop(true);
    });
  }

  // Menghentikan timer ketika halaman ditutup
  @override
  void dispose() {
    _loadingTimer?.cancel();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Menggunakan reusable full screen loading
    return const AppFullScreenLoading(
      message: 'Memuat data RIDEON...',
      subtitle: 'Mohon tunggu sebentar',
      showBrand: true,
    );
  }
}
