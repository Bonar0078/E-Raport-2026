-- 0013_storage_policies.sql
-- Tujuan: menyiapkan bucket privat dan policy storage.objects.
-- Catatan:
-- - Menjalankan SQL ke schema storage biasanya membutuhkan hak owner/admin di proyek Supabase.
-- - Jika environment membatasi, jalankan bagian ini via Supabase Dashboard/CLI oleh admin proyek.
-- - Dokumen sensitif siswa/rapor disimpan private.

begin;

-- Buckets (private)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('school-assets', 'school-assets', false, 5242880, array['image/png','image/jpeg','image/webp']),
  ('student-documents', 'student-documents', false, 10485760, array['application/pdf','image/png','image/jpeg']),
  ('internship-documents', 'internship-documents', false, 10485760, array['application/pdf','image/png','image/jpeg']),
  ('report-exports', 'report-exports', false, 10485760, array['application/pdf']),
  ('certificate-files', 'certificate-files', false, 10485760, array['application/pdf']),
  ('import-staging', 'import-staging', false, 10485760, array['text/csv','application/vnd.ms-excel','application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'])
on conflict (id) do nothing;

-- RLS pada storage.objects biasanya sudah aktif di Supabase; policy ditambahkan di bawah.
-- Policy minimal: authenticated user internal boleh baca object di bucket privat yang diizinkan;
-- tulis dibatasi super_admin (dan bisa diperketat per bucket nanti).

drop policy if exists storage_objects_select_internal on storage.objects;
create policy storage_objects_select_internal on storage.objects
for select to authenticated
using (
  bucket_id in ('school-assets','student-documents','internship-documents','report-exports','certificate-files','import-staging')
  and (public.is_super_admin() or public.is_principal() or public.has_role('teacher') or public.has_role('homeroom_teacher'))
);

drop policy if exists storage_objects_insert_admin on storage.objects;
create policy storage_objects_insert_admin on storage.objects
for insert to authenticated
with check (
  bucket_id in ('school-assets','student-documents','internship-documents','report-exports','certificate-files','import-staging')
  and public.is_super_admin()
);

drop policy if exists storage_objects_update_admin on storage.objects;
create policy storage_objects_update_admin on storage.objects
for update to authenticated
using (
  bucket_id in ('school-assets','student-documents','internship-documents','report-exports','certificate-files','import-staging')
  and public.is_super_admin()
)
with check (
  bucket_id in ('school-assets','student-documents','internship-documents','report-exports','certificate-files','import-staging')
  and public.is_super_admin()
);

drop policy if exists storage_objects_delete_admin on storage.objects;
create policy storage_objects_delete_admin on storage.objects
for delete to authenticated
using (
  bucket_id in ('school-assets','student-documents','internship-documents','report-exports','certificate-files','import-staging')
  and public.is_super_admin()
);

commit;
