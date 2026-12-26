import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Menerjemahkan error teknis (Supabase Auth, Postgres, Jaringan)
/// menjadi pesan Bahasa Indonesia yang jelas dan mudah dipahami pengguna.
class AppErrorFormatter {
  static String translate(Object error) {
    if (error is SocketException) {
      return 'Tidak ada koneksi internet. Periksa Wi-Fi atau data seluler Anda, lalu coba lagi.';
    }

    if (error is AuthException) {
      return _translateAuthMessage(error.message);
    }

    if (error is PostgrestException) {
      return _translatePostgrestMessage(error.message, error.code);
    }

    final raw = error.toString();
    final lower = raw.toLowerCase();

    if (lower.contains('socketexception') ||
        lower.contains('failed host lookup') ||
        lower.contains('clientexception') ||
        lower.contains('connection refused') ||
        lower.contains('timed out') ||
        lower.contains('network')) {
      return 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda lalu coba lagi.';
    }

    if (lower.contains('invalid login credentials') ||
        lower.contains('invalid_credentials')) {
      return 'Email atau kata sandi salah. Jika belum punya akun, silakan pilih tab Daftar terlebih dahulu.';
    }

    return 'Terjadi kendala saat memproses permintaan. Silakan coba beberapa saat lagi.';
  }

  static String _translateAuthMessage(String message) {
    final lower = message.toLowerCase();

    if (lower.contains('invalid login credentials') ||
        lower.contains('invalid_credentials')) {
      return 'Email atau kata sandi salah. Jika belum punya akun, silakan pilih tab Daftar terlebih dahulu.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Email Anda belum dikonfirmasi. Silakan cek kotak masuk atau folder spam email Anda.';
    }
    if (lower.contains('already registered') ||
        lower.contains('already been registered') ||
        lower.contains('user_already_exists')) {
      return 'Email ini sudah terdaftar. Silakan masuk melalui tab Masuk.';
    }
    if (lower.contains('password should be at least') ||
        lower.contains('weak_password')) {
      return 'Kata sandi terlalu pendek atau lemah. Gunakan minimal 6 karakter kombinasi huruf dan angka.';
    }
    if (lower.contains('unable to validate email') ||
        lower.contains('invalid format') ||
        lower.contains('invalid email')) {
      return 'Format email tidak valid. Contoh yang benar: nama@email.com';
    }
    if (lower.contains('rate limit') ||
        lower.contains('too many requests') ||
        lower.contains('429')) {
      return 'Terlalu banyak percobaan dalam waktu singkat. Silakan tunggu beberapa menit lalu coba lagi.';
    }
    if (lower.contains('signup is disabled')) {
      return 'Pendaftaran akun baru sedang dinonaktifkan sementara.';
    }
    if (lower.contains('jwt') ||
        lower.contains('session') ||
        lower.contains('refresh_token')) {
      return 'Sesi login Anda telah berakhir. Silakan masuk kembali.';
    }
    if (lower.contains('network') ||
        lower.contains('socket') ||
        lower.contains('failed host')) {
      return 'Koneksi internet bermasalah. Periksa jaringan Anda lalu coba lagi.';
    }

    return 'Gagal masuk atau mendaftar. Periksa kembali email, kata sandi, dan koneksi internet Anda.';
  }

  static String _translatePostgrestMessage(String message, String? code) {
    final lower = message.toLowerCase();
    if (code == '42501' ||
        lower.contains('row-level security') ||
        lower.contains('permission denied')) {
      return 'Anda tidak memiliki izin untuk mengakses data ini. Silakan keluar lalu masuk kembali.';
    }
    if (code == '23505' || lower.contains('duplicate key')) {
      return 'Data yang sama sudah tercatat sebelumnya.';
    }
    if (code == '23503' || lower.contains('foreign key')) {
      return 'Data terkait tidak ditemukan. Muat ulang halaman lalu coba lagi.';
    }
    return 'Gagal menyimpan atau memuat data dari server. Periksa koneksi internet Anda lalu coba lagi.';
  }
}
