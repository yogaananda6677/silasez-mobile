import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:silasez_mobile/features/admin/domain/entities/admin_overview_entity.dart';
import 'package:silasez_mobile/features/admin/presentation/widgets/admin_farm_card.dart';
import 'package:silasez_mobile/features/dashboard/presentation/widgets/admin_stat_card.dart';

void main() {
  testWidgets('widget admin tidak overflow pada layar sempit', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const farm = AdminFarmEntity(
      id: 'farm-1',
      name: 'Peternakan dengan nama yang sangat panjang',
      address: 'Alamat peternakan yang sangat panjang untuk menguji wrapping',
      livestockType: 'Sapi perah',
      livestockCount: 100,
      feedType: 'Silase jagung',
      ownerName: 'Nama pemilik yang sangat panjang',
      ownerEmail: 'pemilik.dengan.email.panjang@example.com',
      silos: [
        AdminSiloEntity(
          id: 'silo-1',
          name: 'Silo Fermentasi Utama dengan Nama Panjang',
          capacity: 10000,
          status: 'active',
          sensorCount: 12,
          activeCycleCount: 1,
        ),
      ],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.all(8),
            child: Column(
              children: [
                SizedBox(
                  width: 145,
                  child: AdminStatCard(
                    icon: Icons.agriculture_outlined,
                    iconColor: Colors.green,
                    value: '100000',
                    label: 'Total Peternakan Terdaftar',
                  ),
                ),
                AdminFarmCard(farm: farm),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Peternakan dengan nama yang sangat panjang'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
