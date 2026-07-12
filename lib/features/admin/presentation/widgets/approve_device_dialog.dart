import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/admin_overview_entity.dart';
import '../providers/admin_notifier.dart';

Future<bool?> showApproveDeviceDialog({
  required BuildContext context,
  required PendingDeviceEntity device,
  required List<AdminFarmEntity> farms,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _ApproveDeviceDialog(device: device, farms: farms),
  );
}

class _ApproveDeviceDialog extends ConsumerStatefulWidget {
  final PendingDeviceEntity device;
  final List<AdminFarmEntity> farms;

  const _ApproveDeviceDialog({required this.device, required this.farms});

  @override
  ConsumerState<_ApproveDeviceDialog> createState() =>
      _ApproveDeviceDialogState();
}

class _ApproveDeviceDialogState extends ConsumerState<_ApproveDeviceDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _type;
  String? _siloId;
  bool _loading = false;
  String? _error;

  ({AdminFarmEntity farm, AdminSiloEntity silo})? get _selectedSilo {
    for (final farm in widget.farms) {
      for (final silo in farm.silos) {
        if (silo.id == _siloId) return (farm: farm, silo: silo);
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.device.name);
    _type = TextEditingController(text: widget.device.type);
  }

  @override
  void dispose() {
    _name.dispose();
    _type.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final error = await ref
        .read(adminNotifierProvider.notifier)
        .approveDevice(
          deviceId: widget.device.id,
          siloId: _siloId!,
          name: _name.text.trim(),
          type: _type.text.trim(),
        );
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _loading = false;
        _error = error;
      });
    }
  }

  Future<void> _pickSilo() async {
    FocusScope.of(context).unfocus();
    final selected = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) =>
          _SiloPickerSheet(farms: widget.farms, selectedSiloId: _siloId),
    );
    if (selected != null && mounted) {
      setState(() => _siloId = selected);
      _formKey.currentState?.validate();
    }
  }

  @override
  Widget build(BuildContext context) {
    final siloOptions = [
      for (final farm in widget.farms)
        for (final silo in farm.silos) (farm: farm, silo: silo),
    ];
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      actionsOverflowButtonSpacing: 8,
      actionsOverflowDirection: VerticalDirection.up,
      title: const Text('Hubungkan Sensor ke Silo'),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 420,
          maxHeight: MediaQuery.sizeOf(context).height * .62,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Device: ${widget.device.deviceId}',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                FormField<String>(
                  initialValue: _siloId,
                  validator: (_) =>
                      _siloId == null ? 'Pilih silo tujuan' : null,
                  builder: (field) {
                    final selected = _selectedSilo;
                    return InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: siloOptions.isEmpty ? null : _pickSilo,
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Peternakan / Silo',
                          errorText: field.errorText,
                          suffixIcon: const Icon(Icons.expand_more_rounded),
                        ),
                        isEmpty: selected == null,
                        child: selected == null
                            ? Text(
                                siloOptions.isEmpty
                                    ? 'Belum ada silo tersedia'
                                    : 'Ketuk untuk memilih silo',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${selected.farm.name} / ${selected.silo.name}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 3),
                                  _DeviceConnectionLabel(
                                    count: selected.silo.sensorCount,
                                  ),
                                ],
                              ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Nama sensor'),
                  validator: (value) => (value?.trim().length ?? 0) >= 3
                      ? null
                      : 'Minimal 3 karakter',
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _type,
                  decoration: const InputDecoration(
                    labelText: 'Tipe perangkat',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Wajib diisi'
                      : null,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(_error!, style: const TextStyle(color: AppColors.error)),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _loading || siloOptions.isEmpty ? null : _submit,
          child: _loading
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Approve'),
        ),
      ],
    );
  }
}

class _SiloPickerSheet extends StatelessWidget {
  final List<AdminFarmEntity> farms;
  final String? selectedSiloId;

  const _SiloPickerSheet({required this.farms, required this.selectedSiloId});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .75,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pilih Peternakan dan Silo',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Silo yang sudah terhubung tetap dapat menerima sensor tambahan.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
                children: [
                  for (final farm in farms) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
                      child: Text(
                        farm.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (farm.silos.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          'Belum memiliki silo',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    else
                      for (final silo in farm.silos)
                        Card(
                          color: silo.id == selectedSiloId
                              ? AppColors.primary.withValues(alpha: .10)
                              : null,
                          child: ListTile(
                            leading: Icon(
                              Icons.propane_tank_outlined,
                              color: silo.sensorCount > 0
                                  ? AppColors.warning
                                  : AppColors.primary,
                            ),
                            title: Text(
                              silo.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: _DeviceConnectionLabel(
                                count: silo.sensorCount,
                              ),
                            ),
                            trailing: silo.id == selectedSiloId
                                ? const Icon(
                                    Icons.check_circle,
                                    color: AppColors.primary,
                                  )
                                : const Icon(Icons.chevron_right),
                            onTap: () => Navigator.pop(context, silo.id),
                          ),
                        ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeviceConnectionLabel extends StatelessWidget {
  final int count;

  const _DeviceConnectionLabel({required this.count});

  @override
  Widget build(BuildContext context) {
    final connected = count > 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          connected ? Icons.link_rounded : Icons.link_off_rounded,
          size: 15,
          color: connected ? AppColors.warning : AppColors.textSecondary,
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            connected
                ? 'Sudah terhubung $count perangkat'
                : 'Belum ada perangkat terhubung',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: connected ? AppColors.warning : AppColors.textSecondary,
              fontWeight: connected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }
}
