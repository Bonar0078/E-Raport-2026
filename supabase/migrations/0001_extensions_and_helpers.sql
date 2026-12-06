-- 0001_extensions_and_helpers.sql
-- Tujuan: menyiapkan extension dan fungsi helper umum untuk migration berikutnya.
-- Catatan: jalankan pada database Supabase/PostgreSQL.

begin;

create extension if not exists pgcrypto;

-- Fungsi umum pembaruan updated_at.
-- Dipakai oleh trigger pada tabel operasional.
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

comment on function public.set_updated_at() is
  'Trigger function: mengisi updated_at dengan timestamp saat ini sebelum UPDATE.';

commit;
