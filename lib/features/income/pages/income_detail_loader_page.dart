import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../shared/widgets/app_error_state.dart';
import '../../../shared/widgets/app_loading.dart';

import '../models/income_model.dart';
import '../providers/income_provider.dart';

import 'income_form_page.dart';

/// Memuat detail transaksi sebelum membuka form.
class IncomeDetailLoaderPage extends StatefulWidget {
  final IncomeProvider provider;
  final IncomeModel? income;

  const IncomeDetailLoaderPage({
    super.key,
    required this.provider,
    this.income,
  });

  @override
  State<IncomeDetailLoaderPage> createState() => _IncomeDetailLoaderPageState();
}

class _IncomeDetailLoaderPageState extends State<IncomeDetailLoaderPage> {
  CancelToken? _cancelToken;

  Future<IncomeModel>? _detailFuture;

  @override
  void initState() {
    super.initState();

    // Memuat detail hanya pada mode edit.
    if (widget.income != null) {
      _detailFuture = _fetchDetail();
    }
  }

  // Mengambil detail terbaru dari backend.
  Future<IncomeModel> _fetchDetail() async {
    _cancelToken?.cancel();

    final cancelToken = CancelToken();

    _cancelToken = cancelToken;

    return widget.provider.repository.getById(
      widget.income!.id,
      cancelToken: cancelToken,
    );
  }

  // Mengulangi pemuatan detail transaksi.
  void _retry() {
    if (!mounted || widget.income == null) {
      return;
    }

    setState(() {
      _detailFuture = _fetchDetail();
    });
  }

  // Menentukan pesan error yang aman.
  String _errorMessage(Object? error) {
    if (error is ApiException) {
      if (error.isNotFound) {
        return 'Transaksi tidak ditemukan. '
            'Kemungkinan transaksi sudah dihapus.';
      }

      return error.message;
    }

    return 'Gagal memuat detail pendapatan. '
        'Silakan coba lagi.';
  }

  @override
  void dispose() {
    // Membatalkan request ketika halaman ditutup.
    _cancelToken?.cancel();

    _cancelToken = null;

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Mode tambah tidak membutuhkan detail transaksi.
    if (widget.income == null) {
      return IncomeFormPage(provider: widget.provider);
    }

    return FutureBuilder<IncomeModel>(
      future: _detailFuture,
      builder: (context, snapshot) {
        // Membuka form setelah detail tersedia.
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.hasData) {
          return IncomeFormPage(
            provider: widget.provider,
            income: snapshot.data!,
          );
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Edit Pendapatan')),
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: snapshot.hasError
                      ? AppErrorState(
                          title: 'Gagal memuat transaksi',
                          description: _errorMessage(snapshot.error),
                          onRetry: _retry,
                        )
                      : const AppLoading(
                          message: 'Memuat detail pendapatan...',
                          subtitle: 'Mohon tunggu sebentar',
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
