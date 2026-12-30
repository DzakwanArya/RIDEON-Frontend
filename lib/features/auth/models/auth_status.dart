enum AuthStatus {
  // Sesi belum diperiksa
  initial,

  // Pemeriksaan sesi berlangsung
  checking,

  // Pengguna sudah terautentikasi
  authenticated,

  // Pengguna belum terautentikasi
  unauthenticated,

  // Pemeriksaan sesi gagal
  failure,
}
