/// Satu silo fermentasi milik sebuah Peternakan. Peternak sekarang bisa
/// punya lebih dari 1 silo sekaligus (lihat `app/models/silo.py` &
/// `SiloService` di backend), masing-masing dengan siklus fermentasinya
/// sendiri-sendiri.
class SiloEntity {
  final String id;
  final String peternakanId;
  final String nama;
  final int kapasitas;

  /// `active` | `maintenance` | `offline` (lihat `SiloStatus` di backend).
  final String status;

  const SiloEntity({
    required this.id,
    required this.peternakanId,
    required this.nama,
    required this.kapasitas,
    required this.status,
  });
}
