# ADR-001: Local-first Flutter architecture

## Status

Accepted — 9 November 2026

## Context

Siklus menyimpan data kesehatan yang sensitif. MVP harus berjalan offline, tidak memakai akun/server/analytics, mendukung Android dan iOS, serta tetap dapat melakukan migration dan backup manual.

## Decision

Gunakan Flutter + Dart dengan feature-first structure, Riverpod untuk state, GoRouter untuk navigation, Drift/SQLite dengan SQLCipher-compatible encryption, secure storage untuk database key, dan local notifications.

## Alternatives Considered

### Native Android/iOS terpisah

Ditolak karena memperbesar biaya sinkronisasi UI, domain logic, dan test untuk MVP dua platform.

### Cloud database dengan authentication

Ditolak karena bertentangan dengan local-only privacy promise dan menambah attack surface.

### Plain SQLite

Ditolak karena database file tidak boleh mudah dibaca jika perangkat atau backup storage diakses pihak lain.

## Consequences

- Domain logic dapat dipakai lintas platform dan diuji sebagai pure Dart.
- Key lifecycle, SQLCipher compatibility, dan migration menjadi release gate.
- Tidak ada server-side recovery; encrypted export manual menjadi penting.
- Dependency allowlist dan network verification wajib dijaga.
