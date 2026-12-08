/// Galat REST API dengan pesan yang siap ditampilkan ke pengguna.
class ApiException implements Exception {
  const ApiException(this.pesan);

  final String pesan;

  @override
  String toString() => pesan;
}
