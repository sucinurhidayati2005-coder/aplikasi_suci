import 'package:flutter/material.dart';
import '../models/campus_info.dart';
import '../services/campus_api_service.dart';
import '../services/campus_local_service.dart';
import '../services/campus_parser.dart';
import '../theme.dart';
import '../widgets/info_card.dart';
import '../widgets/page_header.dart';

/// Sumber data yang dapat dipilih pengguna.
enum InfoSource { api, local }

/// Mode uji untuk demo/bukti error dan empty state (tanpa perlu mematikan internet).
enum DemoMode { normal, error, empty }

typedef InfoLoader = Future<List<CampusInfo>> Function();

/// BAB 8 - menampilkan data dari REST API atau local JSON
/// dengan loading, error, empty, dan data state.
class CampusInfoScreen extends StatefulWidget {
  /// Loader opsional agar mudah diuji (default: service asli).
  final InfoLoader? apiLoader;
  final InfoLoader? localLoader;

  const CampusInfoScreen({super.key, this.apiLoader, this.localLoader});

  @override
  State<CampusInfoScreen> createState() => _CampusInfoScreenState();
}

class _CampusInfoScreenState extends State<CampusInfoScreen> {
  late final InfoLoader _apiLoader;
  late final InfoLoader _localLoader;
  late Future<List<CampusInfo>> _future;

  InfoSource _source = InfoSource.api;
  DemoMode _demo = DemoMode.normal;

  @override
  void initState() {
    super.initState();
    _apiLoader = widget.apiLoader ?? CampusApiService().fetchInfos;
    _localLoader = widget.localLoader ?? const CampusLocalService().loadInfos;
    _future = _start();
  }

  /// Memulai proses load. `ignore()` mencegah error "unhandled" jika Future
  /// gagal sebelum FutureBuilder sempat terpasang; FutureBuilder tetap menerima error-nya.
  Future<List<CampusInfo>> _start() {
    final future = _load();
    future.ignore();
    return future;
  }

  Future<List<CampusInfo>> _load() async {
    if (_demo != DemoMode.normal) {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (_demo == DemoMode.error) {
        throw const DataLoadException(
            'Simulasi error: data sengaja dibuat gagal dimuat.');
      }
      return const <CampusInfo>[];
    }
    return _source == InfoSource.api ? _apiLoader() : _localLoader();
  }

  void _reload() => setState(() => _future = _start());

  void _changeSource(InfoSource source) {
    _source = source;
    _reload();
  }

  void _changeDemo(DemoMode mode) {
    _demo = mode;
    _reload();
  }

  String get _sourceLabel => _source == InfoSource.api
      ? 'REST API (GET) - ${CampusApiService.defaultUrl}'
      : 'Local JSON - ${CampusLocalService.assetPath}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          PageHeader(
            title: 'Info Kampus',
            subtitle: 'Pengumuman dan panduan dari REST API atau local JSON.',
            bottomPadding: 24,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded),
                color: Colors.white,
                tooltip: 'Muat ulang',
                onPressed: _reload,
              ),
              PopupMenuButton<DemoMode>(
                icon: const Icon(Icons.science_outlined, color: Colors.white),
                tooltip: 'Mode uji state',
                onSelected: _changeDemo,
                itemBuilder: (_) => const [
                  PopupMenuItem(
                      value: DemoMode.normal, child: Text('Normal')),
                  PopupMenuItem(
                      value: DemoMode.error, child: Text('Simulasi error')),
                  PopupMenuItem(
                      value: DemoMode.empty,
                      child: Text('Simulasi data kosong')),
                ],
              ),
            ],
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<InfoSource>(
                        segments: const [
                          ButtonSegment(
                            value: InfoSource.api,
                            icon: Icon(Icons.cloud_outlined),
                            label: Text('REST API'),
                          ),
                          ButtonSegment(
                            value: InfoSource.local,
                            icon: Icon(Icons.folder_open_rounded),
                            label: Text('Local JSON'),
                          ),
                        ],
                        selected: {_source},
                        onSelectionChanged: (s) => _changeSource(s.first),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Sumber: $_sourceLabel',
                        style: const TextStyle(
                            fontSize: 12.5, color: AppColors.muted)),
                    if (_demo != DemoMode.normal)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          _demo == DemoMode.error
                              ? 'Mode uji aktif: simulasi error'
                              : 'Mode uji aktif: simulasi data kosong',
                          style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.lost),
                        ),
                      ),
                    const SizedBox(height: 16),
                    FutureBuilder<List<CampusInfo>>(
                      future: _future,
                      builder: _buildState,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildState(
      BuildContext context, AsyncSnapshot<List<CampusInfo>> snapshot) {
    // 1. Loading state
    if (snapshot.connectionState != ConnectionState.done) {
      return const _StateBox(
        loading: true,
        title: 'Memuat data...',
        message: 'Mohon tunggu sebentar.',
      );
    }

    // 2. Error state
    if (snapshot.hasError) {
      final error = snapshot.error;
      return _StateBox(
        icon: Icons.cloud_off_rounded,
        iconColor: AppColors.lost,
        title: 'Data gagal dimuat',
        message: error is DataLoadException
            ? error.message
            : 'Terjadi kesalahan yang tidak terduga.',
        onRetry: _reload,
      );
    }

    // 3. Empty state
    final infos = snapshot.data ?? const <CampusInfo>[];
    if (infos.isEmpty) {
      return _StateBox(
        icon: Icons.inbox_outlined,
        title: 'Belum ada data tersedia.',
        message: 'Data berhasil dimuat, tetapi isinya kosong.',
        onRetry: _reload,
      );
    }

    // 4. Data state
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${infos.length} informasi',
            style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: AppColors.ink)),
        const SizedBox(height: 10),
        for (final info in infos) InfoCard(info: info),
      ],
    );
  }
}

/// Kotak untuk state loading / error / empty.
class _StateBox extends StatelessWidget {
  final bool loading;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final VoidCallback? onRetry;

  const _StateBox({
    this.loading = false,
    this.icon = Icons.info_outline,
    this.iconColor = AppColors.muted,
    required this.title,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: softShadow,
      ),
      child: Column(
        children: [
          if (loading)
            const CircularProgressIndicator()
          else
            Icon(icon, size: 52, color: iconColor),
          const SizedBox(height: 14),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppColors.ink)),
          const SizedBox(height: 4),
          Text(message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, height: 1.35)),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ],
      ),
    );
  }
}
