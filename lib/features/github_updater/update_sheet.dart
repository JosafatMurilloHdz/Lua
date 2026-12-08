import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'github_updater_service.dart';

/// Hoja amigable para anunciar, descargar (con progreso y verificación) e instalar actualizaciones.
class UpdateSheet extends StatefulWidget {
  const UpdateSheet({
    super.key,
    required this.release,
    required this.updaterService,
  });

  final ReleaseUpdateInfo release;
  final GithubUpdaterService updaterService;

  @override
  State<UpdateSheet> createState() => _UpdateSheetState();
}

class _UpdateSheetState extends State<UpdateSheet> {
  bool _downloading = false;
  double _progress = 0.0;
  String? _statusMessage;
  String? _error;
  CancelToken? _cancelToken;

  Future<void> _startUpdate() async {
    setState(() {
      _downloading = true;
      _error = null;
      _progress = 0.0;
      _statusMessage = 'Verificando permiso de instalación...';
    });

    try {
      final canInstall = await widget.updaterService.canRequestPackageInstalls();
      if (!mounted) return;
      if (!canInstall) {
        setState(() {
          _downloading = false;
          _statusMessage =
              'Para instalar la actualización, activa "Permitir desde esta fuente" para Lúa en los ajustes de Android y vuelve a pulsar Actualizar.';
        });
        await widget.updaterService.openUnknownSourcesSettings();
        return;
      }

      _cancelToken = CancelToken();
      setState(() => _statusMessage = 'Descargando versión ${widget.release.version}...');

      final apkFile = await widget.updaterService.downloadAndVerifyApk(
        release: widget.release,
        cancelToken: _cancelToken,
        onProgress: (p) {
          if (mounted) {
            setState(() => _progress = p);
          }
        },
      );

      if (!mounted) return;
      setState(() => _statusMessage = 'Descarga verificada. Abriendo el instalador…');
      await widget.updaterService.launchNativeInstaller(apkFile);
      if (mounted) Navigator.of(context).pop();
    } on OtaSecurityException catch (e) {
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _statusMessage = null;
        _error = e.message;
      });
    } on UpdateException catch (e) {
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _statusMessage = null;
        _error = e.message;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      if (e.type == DioExceptionType.cancel) {
        setState(() {
          _downloading = false;
          _statusMessage = null;
        });
        return;
      }
      setState(() {
        _downloading = false;
        _statusMessage = null;
        _error = UpdateException.from(e, downloading: true).message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _statusMessage = null;
        _error = 'No se pudo completar la actualización. Inténtalo de nuevo más tarde.';
      });
    }
  }

  @override
  void dispose() {
    _cancelToken?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.system_update_alt_rounded, color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '¡Hay una mejora lista para Lúa! (v${widget.release.version})',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 200),
                child: SingleChildScrollView(
                  child: Text(
                    widget.release.changelog,
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.release.sizeMb > 0
                    ? 'Tamaño aproximado: ${widget.release.sizeMb.toStringAsFixed(1)} MB · Conserva todos tus datos.'
                    : 'Conserva todos tus datos.',
                style: theme.textTheme.bodyMedium,
              ),
              if (_statusMessage != null) ...[
                const SizedBox(height: 16),
                Text(_statusMessage!, style: theme.textTheme.labelLarge),
              ],
              if (_downloading) ...[
                const SizedBox(height: 10),
                LinearProgressIndicator(value: _progress > 0 ? _progress : null),
                if (_progress > 0) ...[
                  const SizedBox(height: 6),
                  Text('${(_progress * 100).round()} %', style: theme.textTheme.bodyMedium),
                ],
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _downloading
                          ? () {
                              _cancelToken?.cancel();
                              Navigator.of(context).pop();
                            }
                          : () => Navigator.of(context).pop(),
                      child: Text(_downloading ? 'Cancelar' : 'Más tarde'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _downloading ? null : _startUpdate,
                      child: const Text('Actualizar ahora'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
