part of 'main.dart';

const _locationChannel = MethodChannel('id.rekat/permissions');

/// Requests permission without reading or uploading coordinates.
class _LocationGate extends StatefulWidget {
  const _LocationGate({required this.onContinue});
  final VoidCallback onContinue;
  @override
  State<_LocationGate> createState() => _LocationGateState();
}

class _LocationGateState extends State<_LocationGate>
    with WidgetsBindingObserver {
  String status = 'checking';
  bool busy = false;
  bool get granted => ['precise', 'approximate'].contains(status);
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !busy) check();
  }

  Future<void> check() async {
    try {
      final result = await _locationChannel.invokeMethod<String>('status');
      if (mounted) setState(() => status = result ?? 'denied');
    } on PlatformException {
      if (mounted) setState(() => status = 'unavailable');
    } on MissingPluginException {
      if (mounted) setState(() => status = 'unavailable');
    }
  }

  Future<void> request() async {
    setState(() => busy = true);
    try {
      if (status == 'blocked') {
        await _locationChannel.invokeMethod<void>('settings');
      } else {
        final result = await _locationChannel.invokeMethod<String>('request');
        if (mounted) setState(() => status = result ?? 'denied');
      }
    } on PlatformException {
      if (mounted) setState(() => status = 'unavailable');
    } on MissingPluginException {
      if (mounted) setState(() => status = 'unavailable');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: math.max(0, constraints.maxHeight - 46),
        ),
        child: IntrinsicHeight(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [logo(28), const SizedBox(width: 8), wordmark(18)]),
              const Spacer(),
              const SizedBox(height: 20),
              Center(
                child: SizedBox(
                  width: 214,
                  height: 214,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 194,
                        height: 194,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: skyGradient,
                        ),
                      ),
                      Positioned(
                        left: 14,
                        top: 8,
                        child: Icon(
                          Icons.auto_awesome,
                          color: coral.withValues(alpha: .8),
                          size: 30,
                        ),
                      ),
                      Image.asset(
                        'assets/reka-menyemangati.png',
                        height: 190,
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                      ),
                      Positioned(
                        right: 1,
                        bottom: 12,
                        child: panel(
                          const Icon(
                            Icons.location_on_rounded,
                            color: teal,
                            size: 34,
                          ),
                          color: white,
                          pad: 12,
                          radius: 22,
                          shadow: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Boleh Reka tahu lokasimu?',
                textAlign: TextAlign.center,
                style: type(26, 700, navy),
              ),
              const SizedBox(height: 10),
              Text(
                'Lokasi bisa membantu menjelaskan posisi perangkat saat kamu membutuhkan bantuan.',
                textAlign: TextAlign.center,
                style: type(15, 400, muted),
              ),
              const SizedBox(height: 20),
              notice(
                'Kamu yang memegang kendali. Izin ini tidak mengaktifkan pelacakan di latar belakang. Kamu dapat mengubahnya melalui Pengaturan Android.',
                icon: Icons.shield_outlined,
                color: mist,
              ).explain(
                'Kamu mengendalikan lokasi',
                'Izin lokasi digunakan saat kamu memilih membagikan posisi perangkat. Kamu dapat melanjutkan tanpa memberikannya.',
              ),
              const SizedBox(height: 12),
              if (status != 'checking')
                Semantics(
                  liveRegion: true,
                  child: Text(
                    switch (status) {
                      'precise' => 'Izin lokasi presisi sudah diberikan.',
                      'approximate' => 'Izin lokasi perkiraan sudah diberikan.',
                      'blocked' =>
                        'Izin belum aktif. Kamu bisa mengubahnya melalui Pengaturan Android.',
                      'unavailable' =>
                        'Izin lokasi belum dapat diperiksa. Kamu tetap bisa melanjutkan.',
                      _ =>
                        'Lokasi bersifat opsional. Kamu tetap bisa memakai REKAT tanpa izin ini.',
                    },
                    textAlign: TextAlign.center,
                    style: type(13, 500, granted ? teal : muted),
                  ),
                ),
              const SizedBox(height: 20),
              const Spacer(),
              if (busy)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (granted)
                action(
                  'Lanjut',
                  widget.onContinue,
                  color: blue,
                  radius: 28,
                  arrow: true,
                )
              else ...[
                action(
                  status == 'blocked' ? 'Buka Pengaturan' : 'Izinkan lokasi',
                  request,
                  color: blue,
                  radius: 28,
                  icon: Icons.my_location,
                ).explain(
                  'Izin lokasi',
                  'Ketuk untuk membuka permintaan izin Android. Pilih lokasi perkiraan atau presisi sesuai kenyamananmu.',
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: widget.onContinue,
                  child: const Text('Nanti saja'),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
