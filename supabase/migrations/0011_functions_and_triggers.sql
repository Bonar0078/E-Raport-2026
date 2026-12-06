-- 0011_functions_and_triggers.sql
-- Tujuan: trigger umum, sinkronisasi profil, helper akses RLS, dan fungsi workflow dasar.
-- Bergantung pada: 0001-0010
-- Catatan keamanan:
-- - SECURITY DEFINER hanya untuk helper/fungsi yang memang perlu melewati RLS secara terkendali.
-- - Semua SECURITY DEFINER menetapkan search_path secara eksplisit.
-- - Fungsi workflow memverifikasi auth.uid() dan kewenangan; tidak mempercayai role/user_id dari browser.

begin;

-- 1) Trigger updated_at untuk tabel operasional
do $$
declare
  t text;
  tables text[] := array[
    'profiles','school_settings','academic_years','semesters','curricula','education_levels','study_programs','classes',
    'students','teachers','guardians','class_memberships','subjects','teacher_assignments','learning_objectives',
    'assessment_schemes','assessment_components','student_assessments','grade_submissions',
    'attendance_records','extracurricular_activities','extracurricular_memberships','graduate_dimensions','graduate_dimension_indicators',
    'co_curricular_activities','co_curricular_results','industry_partners','internship_placements','internship_journals','internship_assessments',
    'vocational_competencies','competency_elements','competency_criteria','competency_assessments',
    'report_cards','homeroom_notes','certificate_templates','certificates','report_receipts'
  ];
begin
  foreach t in array tables loop
    execute format('drop trigger if exists set_updated_at on public.%I', t);
    execute format('create trigger set_updated_at before update on public.%I for each row execute function public.set_updated_at()', t);
  end loop;
end $$;

-- 2) Sinkronisasi profil dari auth.users (default aman, terbatas)
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
begin
  insert into public.profiles (id, full_name, email, is_active)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', new.email, 'Pengguna Baru'),
    new.email,
    true
  )
  on conflict (id) do update
    set email = excluded.email,
        updated_at = now();
  return new;
end;
$$;

comment on function public.handle_new_user() is
  'SECURITY DEFINER terbatas: membuat/memperbarui baris profiles saat user auth dibuat.';

revoke all on function public.handle_new_user() from public;
revoke all on function public.handle_new_user() from anon;
revoke all on function public.handle_new_user() from authenticated;
grant execute on function public.handle_new_user() to supabase_auth_admin;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- 3) Helper akses (untuk RLS/policy)
create or replace function public.get_my_role_codes()
returns setof text
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  select r.code
  from public.user_roles ur
  join public.roles r on r.id = ur.role_id
  join public.profiles p on p.id = ur.user_id
  where ur.user_id = auth.uid()
    and p.is_active = true;
$$;

comment on function public.get_my_role_codes() is 'Mengembalikan kode role user aktif saat ini.';

create or replace function public.has_role(role_code text)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  select exists (select 1 from public.get_my_role_codes() rc where rc = role_code);
$$;

create or replace function public.is_super_admin()
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  select public.has_role('super_admin');
$$;

create or replace function public.is_principal()
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  select public.has_role('principal');
$$;

create or replace function public.current_teacher_id()
returns uuid
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  select tp.teacher_id
  from public.teacher_profiles tp
  join public.profiles p on p.id = tp.user_id
  where tp.user_id = auth.uid()
    and tp.is_primary = true
    and p.is_active = true
  limit 1;
$$;

comment on function public.current_teacher_id() is 'ID guru utama untuk akun saat ini (jika ada).';

create or replace function public.is_teacher_for_assignment(p_assignment_id uuid)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  select exists (
    select 1
    from public.teacher_assignments ta
    where ta.id = p_assignment_id
      and ta.teacher_id = public.current_teacher_id()
  );
$$;

create or replace function public.is_homeroom_teacher_for_class(p_class_id uuid)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  select exists (
    select 1
    from public.classes c
    where c.id = p_class_id
      and c.homeroom_teacher_id = public.current_teacher_id()
  );
$$;

create or replace function public.is_homeroom_teacher_for_student(p_student_id uuid, p_academic_year_id uuid default null)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  select exists (
    select 1
    from public.class_memberships cm
    join public.classes c on c.id = cm.class_id
    where cm.student_id = p_student_id
      and c.homeroom_teacher_id = public.current_teacher_id()
      and (p_academic_year_id is null or cm.academic_year_id = p_academic_year_id)
  );
$$;

create or replace function public.can_access_student(p_student_id uuid)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  select
    public.is_super_admin()
    or public.is_principal()
    or public.is_homeroom_teacher_for_student(p_student_id)
    or exists (
      select 1
      from public.teacher_assignments ta
      join public.class_memberships cm
        on cm.class_id = ta.class_id
       and cm.academic_year_id = ta.academic_year_id
      where ta.teacher_id = public.current_teacher_id()
        and cm.student_id = p_student_id
    );
$$;

-- Batasi eksekusi helper.
revoke all on function public.get_my_role_codes() from public, anon;
revoke all on function public.has_role(text) from public, anon;
revoke all on function public.is_super_admin() from public, anon;
revoke all on function public.is_principal() from public, anon;
revoke all on function public.current_teacher_id() from public, anon;
revoke all on function public.is_teacher_for_assignment(uuid) from public, anon;
revoke all on function public.is_homeroom_teacher_for_class(uuid) from public, anon;
revoke all on function public.is_homeroom_teacher_for_student(uuid, uuid) from public, anon;
revoke all on function public.can_access_student(uuid) from public, anon;

grant execute on function public.get_my_role_codes() to authenticated;
grant execute on function public.has_role(text) to authenticated;
grant execute on function public.is_super_admin() to authenticated;
grant execute on function public.is_principal() to authenticated;
grant execute on function public.current_teacher_id() to authenticated;
grant execute on function public.is_teacher_for_assignment(uuid) to authenticated;
grant execute on function public.is_homeroom_teacher_for_class(uuid) to authenticated;
grant execute on function public.is_homeroom_teacher_for_student(uuid, uuid) to authenticated;
grant execute on function public.can_access_student(uuid) to authenticated;

-- 4) Validasi integritas bisnis dasar (trigger)
create or replace function public.validate_teacher_assignment_period()
returns trigger
language plpgsql
set search_path = pg_catalog, public
as $$
declare
  v_semester_year uuid;
  v_class_year uuid;
begin
  select s.academic_year_id into v_semester_year from public.semesters s where s.id = new.semester_id;
  select c.academic_year_id into v_class_year from public.classes c where c.id = new.class_id;

  if v_semester_year is null then raise exception 'Semester tidak ditemukan'; end if;
  if v_class_year is null then raise exception 'Kelas tidak ditemukan'; end if;
  if new.academic_year_id <> v_semester_year then raise exception 'Semester tidak termasuk tahun pelajaran yang dipilih'; end if;
  if new.academic_year_id <> v_class_year then raise exception 'Kelas tidak termasuk tahun pelajaran yang dipilih'; end if;
  return new;
end;
$$;

drop trigger if exists validate_teacher_assignment_period on public.teacher_assignments;
create trigger validate_teacher_assignment_period
  before insert or update on public.teacher_assignments
  for each row execute function public.validate_teacher_assignment_period();

create or replace function public.validate_student_assessment_score()
returns trigger
language plpgsql
set search_path = pg_catalog, public
as $$
declare
  v_max numeric(6,2);
begin
  select ac.maximum_score into v_max from public.assessment_components ac where ac.id = new.assessment_component_id;
  if v_max is null then raise exception 'Komponen penilaian tidak ditemukan'; end if;
  if new.score is not null and new.score > v_max then raise exception 'Nilai melebihi maksimum komponen (%)', v_max; end if;
  if new.score is not null and new.assessment_status = 'not_assessed' then new.assessment_status := 'assessed'; end if;
  return new;
end;
$$;

drop trigger if exists validate_student_assessment_score on public.student_assessments;
create trigger validate_student_assessment_score
  before insert or update on public.student_assessments
  for each row execute function public.validate_student_assessment_score();

-- Histori nilai otomatis saat update nilai/status.
create or replace function public.log_grade_history()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
begin
  if (old.score is distinct from new.score) or (old.assessment_status is distinct from new.assessment_status) then
    insert into public.grade_histories (
      student_assessment_id, old_score, new_score, old_status, new_status, changed_by, reason
    ) values (
      old.id, old.score, new.score, old.assessment_status, new.assessment_status, auth.uid(), null
    );
  end if;
  return new;
end;
$$;

revoke all on function public.log_grade_history() from public, anon, authenticated;

drop trigger if exists log_grade_history on public.student_assessments;
create trigger log_grade_history
  after update on public.student_assessments
  for each row execute function public.log_grade_history();

-- 5) Audit event helper
create or replace function public.record_audit_event(
  p_action text,
  p_entity_table text,
  p_entity_id uuid default null,
  p_old_data jsonb default null,
  p_new_data jsonb default null,
  p_reason text default null
)
returns uuid
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_id uuid;
begin
  if auth.uid() is null then raise exception 'Tidak terautentikasi'; end if;
  insert into public.audit_logs (actor_user_id, action, entity_table, entity_id, old_data, new_data, reason)
  values (auth.uid(), p_action, p_entity_table, p_entity_id, p_old_data, p_new_data, p_reason)
  returning id into v_id;
  return v_id;
end;
$$;

revoke all on function public.record_audit_event(text, text, uuid, jsonb, jsonb, text) from public, anon;
grant execute on function public.record_audit_event(text, text, uuid, jsonb, jsonb, text) to authenticated;

-- 6) Workflow rapor dasar (atomic). NEEDS_CONFIRMATION: aturan kelengkapan final & formula nilai.
create or replace function public.review_report(
  p_report_id uuid,
  p_action text,
  p_comment text default null
)
returns public.report_cards
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_report public.report_cards%rowtype;
  v_old_status text;
  v_new_status text;
  v_stage text;
  v_actor uuid := auth.uid();
  v_is_homeroom boolean;
begin
  if v_actor is null then raise exception 'Tidak terautentikasi'; end if;

  select * into v_report from public.report_cards where id = p_report_id for update;
  if not found then raise exception 'Rapor tidak ditemukan'; end if;

  v_old_status := v_report.status;
  v_is_homeroom := public.is_homeroom_teacher_for_class(v_report.class_id);

  if p_action = 'submitted' and v_old_status in ('draft', 'returned_to_teacher', 'reopened') then
    if not (public.is_super_admin() or v_is_homeroom) then raise exception 'Tidak berwenang mengajukan rapor'; end if;
    v_new_status := 'submitted'; v_stage := 'teacher';
  elsif p_action = 'homeroom_review' and v_old_status in ('submitted', 'returned_to_homeroom') then
    if not (public.is_super_admin() or v_is_homeroom) then raise exception 'Tidak berwenang review wali kelas'; end if;
    v_new_status := 'homeroom_review'; v_stage := 'homeroom_teacher';
  elsif p_action = 'submitted_to_principal' and v_old_status = 'homeroom_review' then
    if not (public.is_super_admin() or v_is_homeroom) then raise exception 'Tidak berwenang meneruskan ke kepala sekolah'; end if;
    v_new_status := 'submitted_to_principal'; v_stage := 'homeroom_teacher';
  elsif p_action = 'approved' and v_old_status = 'submitted_to_principal' then
    if not (public.is_super_admin() or public.is_principal()) then raise exception 'Tidak berwenang menyetujui rapor'; end if;
    v_new_status := 'approved'; v_stage := 'principal';
  elsif p_action = 'returned' and v_old_status in ('submitted', 'homeroom_review') then
    if not (public.is_super_admin() or v_is_homeroom) then raise exception 'Tidak berwenang mengembalikan rapor'; end if;
    v_new_status := 'returned_to_teacher'; v_stage := 'homeroom_teacher';
  elsif p_action = 'returned_to_homeroom' and v_old_status in ('submitted_to_principal', 'approved') then
    if not (public.is_super_admin() or public.is_principal()) then raise exception 'Tidak berwenang mengembalikan rapor'; end if;
    v_new_status := 'returned_to_homeroom'; v_stage := 'principal';
  else
    raise exception 'Transisi rapor tidak valid: status=%, action=%', v_old_status, p_action;
  end if;

  update public.report_cards
    set status = v_new_status, updated_at = now()
    where id = p_report_id
    returning * into v_report;

  insert into public.report_approvals (report_card_id, stage, action, comment, acted_by, acted_at, from_status, to_status)
  values (p_report_id, v_stage, p_action, p_comment, v_actor, now(), v_old_status, v_new_status);

  return v_report;
end;
$$;

revoke all on function public.review_report(uuid, text, text) from public, anon;
grant execute on function public.review_report(uuid, text, text) to authenticated;

create or replace function public.finalize_report(p_report_id uuid, p_reason text default null)
returns public.report_cards
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_report public.report_cards%rowtype;
  v_old_status text;
  v_actor uuid := auth.uid();
  v_version integer;
  v_snapshot jsonb;
begin
  if v_actor is null then raise exception 'Tidak terautentikasi'; end if;
  if not (public.is_super_admin() or public.is_principal()) then raise exception 'Tidak berwenang finalisasi rapor'; end if;

  select * into v_report from public.report_cards where id = p_report_id for update;
  if not found then raise exception 'Rapor tidak ditemukan'; end if;
  if v_report.status <> 'approved' then raise exception 'Rapor harus berstatus approved sebelum finalisasi'; end if;

  v_old_status := v_report.status;
  v_version := coalesce(v_report.current_version, 0) + 1;

  -- Snapshot minimal. NEEDS_CONFIRMATION: format/isi snapshot rapor resmi lengkap.
  v_snapshot := jsonb_build_object(
    'report_card_id', v_report.id,
    'student_id', v_report.student_id,
    'class_id', v_report.class_id,
    'academic_year_id', v_report.academic_year_id,
    'semester_id', v_report.semester_id,
    'status_before_finalize', v_old_status,
    'finalized_at', now(),
    'finalized_by', v_actor,
    'note', 'Snapshot minimal; perlu diperluas sesuai format rapor resmi.'
  );

  insert into public.report_snapshots (report_card_id, version, snapshot_data, created_by, is_final)
  values (p_report_id, v_version, v_snapshot, v_actor, true);

  update public.report_cards
    set status = 'finalized', current_version = v_version, updated_at = now()
    where id = p_report_id
    returning * into v_report;

  insert into public.report_approvals (report_card_id, stage, action, comment, acted_by, acted_at, from_status, to_status)
  values (p_report_id, 'principal', 'finalized', p_reason, v_actor, now(), v_old_status, 'finalized');

  perform public.record_audit_event('report.finalized', 'report_cards', p_report_id,
    jsonb_build_object('status', v_old_status),
    jsonb_build_object('status', 'finalized', 'version', v_version),
    p_reason);

  return v_report;
end;
$$;

revoke all on function public.finalize_report(uuid, text) from public, anon;
grant execute on function public.finalize_report(uuid, text) to authenticated;

create or replace function public.reopen_report(p_report_id uuid, p_reason text)
returns public.report_cards
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_report public.report_cards%rowtype;
  v_old_status text;
  v_actor uuid := auth.uid();
begin
  if v_actor is null then raise exception 'Tidak terautentikasi'; end if;
  if p_reason is null or btrim(p_reason) = '' then raise exception 'Alasan pembukaan ulang wajib diisi'; end if;
  if not (public.is_super_admin() or public.is_principal()) then raise exception 'Tidak berwenang membuka ulang rapor'; end if;

  select * into v_report from public.report_cards where id = p_report_id for update;
  if not found then raise exception 'Rapor tidak ditemukan'; end if;
  if v_report.status <> 'finalized' then raise exception 'Hanya rapor final yang dapat dibuka ulang'; end if;

  v_old_status := v_report.status;

  update public.report_cards
    set status = 'reopened', updated_at = now()
    where id = p_report_id
    returning * into v_report;

  insert into public.report_approvals (report_card_id, stage, action, comment, acted_by, acted_at, from_status, to_status)
  values (p_report_id, 'principal', 'reopened', p_reason, v_actor, now(), v_old_status, 'reopened');

  perform public.record_audit_event('report.reopened', 'report_cards', p_report_id,
    jsonb_build_object('status', v_old_status),
    jsonb_build_object('status', 'reopened'),
    p_reason);

  return v_report;
end;
$$;

revoke all on function public.reopen_report(uuid, text) from public, anon;
grant execute on function public.reopen_report(uuid, text) to authenticated;

commit;
