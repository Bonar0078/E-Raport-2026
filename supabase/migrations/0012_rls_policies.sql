-- 0012_rls_policies.sql
-- Tujuan: mengaktifkan RLS dan kebijakan akses dasar per peran.
-- Bergantung pada: 0011_functions_and_triggers.sql (helper akses)
-- Prinsip:
-- - RLS aktif pada semua tabel publik.
-- - Tidak ada policy permisif untuk publik.
-- - Super admin diberi akses administratif penuh.
-- - Guru dibatasi ke penugasan/kelas terkait.
-- - Wali kelas dibatasi ke kelas binaannya.
-- - Kepala sekolah dapat baca data sekolah dan menjalankan persetujuan via RPC.
-- - Audit log: insert via fungsi tepercaya; select terbatas; tanpa update/delete oleh user biasa.

begin;

-- Aktifkan RLS
alter table public.profiles enable row level security;
alter table public.roles enable row level security;
alter table public.permissions enable row level security;
alter table public.user_roles enable row level security;
alter table public.role_permissions enable row level security;
alter table public.school_settings enable row level security;
alter table public.academic_years enable row level security;
alter table public.semesters enable row level security;
alter table public.curricula enable row level security;
alter table public.education_levels enable row level security;
alter table public.study_programs enable row level security;
alter table public.classes enable row level security;
alter table public.students enable row level security;
alter table public.teachers enable row level security;
alter table public.teacher_profiles enable row level security;
alter table public.guardians enable row level security;
alter table public.student_guardians enable row level security;
alter table public.class_memberships enable row level security;
alter table public.subjects enable row level security;
alter table public.teacher_assignments enable row level security;
alter table public.learning_objectives enable row level security;
alter table public.assessment_schemes enable row level security;
alter table public.assessment_components enable row level security;
alter table public.student_assessments enable row level security;
alter table public.grade_submissions enable row level security;
alter table public.grade_histories enable row level security;
alter table public.attendance_records enable row level security;
alter table public.extracurricular_activities enable row level security;
alter table public.extracurricular_memberships enable row level security;
alter table public.graduate_dimensions enable row level security;
alter table public.graduate_dimension_indicators enable row level security;
alter table public.co_curricular_activities enable row level security;
alter table public.co_curricular_participants enable row level security;
alter table public.co_curricular_results enable row level security;
alter table public.industry_partners enable row level security;
alter table public.internship_placements enable row level security;
alter table public.internship_journals enable row level security;
alter table public.internship_assessments enable row level security;
alter table public.vocational_competencies enable row level security;
alter table public.competency_elements enable row level security;
alter table public.competency_criteria enable row level security;
alter table public.competency_assessments enable row level security;
alter table public.report_cards enable row level security;
alter table public.homeroom_notes enable row level security;
alter table public.report_approvals enable row level security;
alter table public.report_snapshots enable row level security;
alter table public.certificate_templates enable row level security;
alter table public.certificates enable row level security;
alter table public.report_receipts enable row level security;
alter table public.promotion_decisions enable row level security;
alter table public.graduation_decisions enable row level security;
alter table public.audit_logs enable row level security;
alter table public.document_metadata enable row level security;
alter table public.backup_logs enable row level security;

-- Helper macro pattern: super admin full access
-- PROFILES
create policy profiles_select_self_or_admin on public.profiles
for select to authenticated
using (id = auth.uid() or public.is_super_admin() or public.is_principal());

create policy profiles_update_self on public.profiles
for update to authenticated
using (id = auth.uid() or public.is_super_admin())
with check (id = auth.uid() or public.is_super_admin());

create policy profiles_insert_super_admin on public.profiles
for insert to authenticated
with check (public.is_super_admin() or id = auth.uid());

-- ROLES / PERMISSIONS / MAPPINGS (read untuk authenticated aktif; tulis hanya super admin)
create policy roles_select_authenticated on public.roles
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.has_role('teacher') or public.has_role('homeroom_teacher'));

create policy roles_manage_super_admin on public.roles
for all to authenticated
using (public.is_super_admin())
with check (public.is_super_admin());

create policy permissions_select_authenticated on public.permissions
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.has_role('teacher') or public.has_role('homeroom_teacher'));

create policy permissions_manage_super_admin on public.permissions
for all to authenticated
using (public.is_super_admin())
with check (public.is_super_admin());

create policy user_roles_select_own_or_admin on public.user_roles
for select to authenticated
using (user_id = auth.uid() or public.is_super_admin() or public.is_principal());

create policy user_roles_manage_super_admin on public.user_roles
for insert to authenticated
with check (public.is_super_admin());

create policy user_roles_update_super_admin on public.user_roles
for update to authenticated
using (public.is_super_admin())
with check (public.is_super_admin());

create policy user_roles_delete_super_admin on public.user_roles
for delete to authenticated
using (public.is_super_admin());

create policy role_permissions_select_authenticated on public.role_permissions
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.has_role('teacher') or public.has_role('homeroom_teacher'));

create policy role_permissions_manage_super_admin on public.role_permissions
for all to authenticated
using (public.is_super_admin())
with check (public.is_super_admin());

-- SCHOOL SETTINGS / ACADEMIC MASTER (baca semua role internal; tulis super admin)
create policy school_settings_select_internal on public.school_settings
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.has_role('teacher') or public.has_role('homeroom_teacher'));

create policy school_settings_manage_super_admin on public.school_settings
for all to authenticated
using (public.is_super_admin())
with check (public.is_super_admin());

create policy academic_years_select_internal on public.academic_years
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.has_role('teacher') or public.has_role('homeroom_teacher'));
create policy academic_years_manage_super_admin on public.academic_years
for all to authenticated
using (public.is_super_admin())
with check (public.is_super_admin());

create policy semesters_select_internal on public.semesters
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.has_role('teacher') or public.has_role('homeroom_teacher'));
create policy semesters_manage_super_admin on public.semesters
for all to authenticated
using (public.is_super_admin())
with check (public.is_super_admin());

create policy curricula_select_internal on public.curricula
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.has_role('teacher') or public.has_role('homeroom_teacher'));
create policy curricula_manage_super_admin on public.curricula
for all to authenticated
using (public.is_super_admin())
with check (public.is_super_admin());



-- MASTER DATA LANJUTAN / PEOPLE / MEMBERSHIP
create policy education_levels_select_internal on public.education_levels
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.has_role('teacher') or public.has_role('homeroom_teacher'));
create policy education_levels_manage_super_admin on public.education_levels
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy study_programs_select_internal on public.study_programs
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.has_role('teacher') or public.has_role('homeroom_teacher'));
create policy study_programs_manage_super_admin on public.study_programs
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy classes_select_scoped on public.classes
for select to authenticated
using (
  public.is_super_admin() or public.is_principal()
  or public.is_homeroom_teacher_for_class(id)
  or exists (
    select 1 from public.teacher_assignments ta
    where ta.class_id = classes.id and ta.teacher_id = public.current_teacher_id()
  )
);
create policy classes_manage_super_admin on public.classes
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy students_select_scoped on public.students
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.can_access_student(id));
create policy students_manage_super_admin on public.students
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy teachers_select_internal on public.teachers
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.has_role('teacher') or public.has_role('homeroom_teacher'));
create policy teachers_manage_super_admin on public.teachers
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy teacher_profiles_select_scoped on public.teacher_profiles
for select to authenticated
using (user_id = auth.uid() or public.is_super_admin() or public.is_principal());
create policy teacher_profiles_manage_super_admin on public.teacher_profiles
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy guardians_select_scoped on public.guardians
for select to authenticated
using (
  public.is_super_admin() or public.is_principal()
  or exists (
    select 1 from public.student_guardians sg
    where sg.guardian_id = guardians.id and public.can_access_student(sg.student_id)
  )
);
create policy guardians_manage_super_admin on public.guardians
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy student_guardians_select_scoped on public.student_guardians
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.can_access_student(student_id));
create policy student_guardians_manage_super_admin on public.student_guardians
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy class_memberships_select_scoped on public.class_memberships
for select to authenticated
using (
  public.is_super_admin() or public.is_principal()
  or public.is_homeroom_teacher_for_class(class_id)
  or public.can_access_student(student_id)
);
create policy class_memberships_manage_super_admin on public.class_memberships
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

-- SUBJECTS / ASSIGNMENTS / LEARNING OBJECTIVES
create policy subjects_select_internal on public.subjects
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.has_role('teacher') or public.has_role('homeroom_teacher'));
create policy subjects_manage_super_admin on public.subjects
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy teacher_assignments_select_scoped on public.teacher_assignments
for select to authenticated
using (public.is_super_admin() or public.is_principal() or teacher_id = public.current_teacher_id() or public.is_homeroom_teacher_for_class(class_id));
create policy teacher_assignments_manage_super_admin on public.teacher_assignments
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy learning_objectives_select_scoped on public.learning_objectives
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.has_role('homeroom_teacher')
  or exists (select 1 from public.teacher_assignments ta where ta.subject_id = learning_objectives.subject_id and ta.teacher_id = public.current_teacher_id()));
create policy learning_objectives_manage_teacher_own on public.learning_objectives
for all to authenticated
using (public.is_super_admin() or exists (select 1 from public.teacher_assignments ta where ta.subject_id = learning_objectives.subject_id and ta.teacher_id = public.current_teacher_id()))
with check (public.is_super_admin() or exists (select 1 from public.teacher_assignments ta where ta.subject_id = learning_objectives.subject_id and ta.teacher_id = public.current_teacher_id()));

-- ASSESSMENT
create policy assessment_schemes_select_scoped on public.assessment_schemes
for select to authenticated
using (public.is_super_admin() or public.is_principal() or exists (select 1 from public.teacher_assignments ta where ta.id = assessment_schemes.teacher_assignment_id and (ta.teacher_id = public.current_teacher_id() or public.is_homeroom_teacher_for_class(ta.class_id))));
create policy assessment_schemes_manage_own_teacher on public.assessment_schemes
for all to authenticated
using (public.is_super_admin() or public.is_teacher_for_assignment(teacher_assignment_id))
with check (public.is_super_admin() or public.is_teacher_for_assignment(teacher_assignment_id));

create policy assessment_components_select_scoped on public.assessment_components
for select to authenticated
using (public.is_super_admin() or public.is_principal() or exists (
  select 1 from public.assessment_schemes s join public.teacher_assignments ta on ta.id = s.teacher_assignment_id
  where s.id = assessment_components.assessment_scheme_id and (ta.teacher_id = public.current_teacher_id() or public.is_homeroom_teacher_for_class(ta.class_id))));
create policy assessment_components_manage_own_teacher on public.assessment_components
for all to authenticated
using (public.is_super_admin() or exists (select 1 from public.assessment_schemes s where s.id = assessment_components.assessment_scheme_id and public.is_teacher_for_assignment(s.teacher_assignment_id)))
with check (public.is_super_admin() or exists (select 1 from public.assessment_schemes s where s.id = assessment_components.assessment_scheme_id and public.is_teacher_for_assignment(s.teacher_assignment_id)));

create policy student_assessments_select_scoped on public.student_assessments
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.can_access_student(student_id));
create policy student_assessments_insert_own_teacher on public.student_assessments
for insert to authenticated
with check (public.is_super_admin() or exists (
  select 1 from public.assessment_components ac
  join public.assessment_schemes s on s.id = ac.assessment_scheme_id
  join public.teacher_assignments ta on ta.id = s.teacher_assignment_id
  join public.class_memberships cm on cm.student_id = student_assessments.student_id and cm.class_id = ta.class_id and cm.academic_year_id = ta.academic_year_id
  where ac.id = student_assessments.assessment_component_id and ta.teacher_id = public.current_teacher_id()));
create policy student_assessments_update_own_teacher on public.student_assessments
for update to authenticated
using (public.is_super_admin() or exists (select 1 from public.assessment_components ac join public.assessment_schemes s on s.id = ac.assessment_scheme_id where ac.id = student_assessments.assessment_component_id and public.is_teacher_for_assignment(s.teacher_assignment_id)))
with check (public.is_super_admin() or exists (select 1 from public.assessment_components ac join public.assessment_schemes s on s.id = ac.assessment_scheme_id where ac.id = student_assessments.assessment_component_id and public.is_teacher_for_assignment(s.teacher_assignment_id)));
create policy student_assessments_delete_super_admin on public.student_assessments
for delete to authenticated using (public.is_super_admin());

create policy grade_submissions_select_scoped on public.grade_submissions
for select to authenticated
using (public.is_super_admin() or public.is_principal() or exists (select 1 from public.teacher_assignments ta where ta.id = grade_submissions.teacher_assignment_id and (ta.teacher_id = public.current_teacher_id() or public.is_homeroom_teacher_for_class(ta.class_id))));
create policy grade_submissions_manage_own_teacher on public.grade_submissions
for all to authenticated
using (public.is_super_admin() or public.is_teacher_for_assignment(teacher_assignment_id))
with check (public.is_super_admin() or public.is_teacher_for_assignment(teacher_assignment_id));

create policy grade_histories_select_scoped on public.grade_histories
for select to authenticated
using (public.is_super_admin() or public.is_principal() or exists (
  select 1 from public.student_assessments sa
  join public.assessment_components ac on ac.id = sa.assessment_component_id
  join public.assessment_schemes s on s.id = ac.assessment_scheme_id
  join public.teacher_assignments ta on ta.id = s.teacher_assignment_id
  where sa.id = grade_histories.student_assessment_id and (ta.teacher_id = public.current_teacher_id() or public.is_homeroom_teacher_for_class(ta.class_id))));
-- no insert/update/delete policy for grade_histories: append-only via trigger

-- ATTENDANCE / ACTIVITIES
create policy attendance_select_scoped on public.attendance_records
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.is_homeroom_teacher_for_class(class_id) or public.can_access_student(student_id));
create policy attendance_manage_scoped on public.attendance_records
for all to authenticated
using (public.is_super_admin() or public.is_homeroom_teacher_for_class(class_id))
with check (public.is_super_admin() or public.is_homeroom_teacher_for_class(class_id));

create policy extracurricular_activities_select_internal on public.extracurricular_activities
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.has_role('teacher') or public.has_role('homeroom_teacher'));
create policy extracurricular_activities_manage_super_admin on public.extracurricular_activities
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy extracurricular_memberships_select_scoped on public.extracurricular_memberships
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.can_access_student(student_id));
create policy extracurricular_memberships_manage_super_admin on public.extracurricular_memberships
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy graduate_dimensions_select_internal on public.graduate_dimensions
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.has_role('teacher') or public.has_role('homeroom_teacher'));
create policy graduate_dimensions_manage_super_admin on public.graduate_dimensions
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy graduate_dimension_indicators_select_internal on public.graduate_dimension_indicators
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.has_role('teacher') or public.has_role('homeroom_teacher'));
create policy graduate_dimension_indicators_manage_super_admin on public.graduate_dimension_indicators
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy co_curricular_activities_select_internal on public.co_curricular_activities
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.has_role('teacher') or public.has_role('homeroom_teacher'));
create policy co_curricular_activities_manage_super_admin on public.co_curricular_activities
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy co_curricular_participants_select_scoped on public.co_curricular_participants
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.can_access_student(student_id));
create policy co_curricular_participants_manage_super_admin on public.co_curricular_participants
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy co_curricular_results_select_scoped on public.co_curricular_results
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.can_access_student(student_id));
create policy co_curricular_results_manage_super_admin on public.co_curricular_results
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

-- INTERNSHIP / COMPETENCIES
create policy industry_partners_select_internal on public.industry_partners
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.has_role('teacher') or public.has_role('homeroom_teacher'));
create policy industry_partners_manage_super_admin on public.industry_partners
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy internship_placements_select_scoped on public.internship_placements
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.can_access_student(student_id) or school_supervisor_id = public.current_teacher_id());
create policy internship_placements_manage_super_admin on public.internship_placements
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy internship_journals_select_scoped on public.internship_journals
for select to authenticated
using (public.is_super_admin() or public.is_principal() or exists (select 1 from public.internship_placements p where p.id = internship_journals.placement_id and (p.school_supervisor_id = public.current_teacher_id() or public.can_access_student(p.student_id))));
create policy internship_journals_manage_scoped on public.internship_journals
for all to authenticated
using (public.is_super_admin() or exists (select 1 from public.internship_placements p where p.id = internship_journals.placement_id and p.school_supervisor_id = public.current_teacher_id()))
with check (public.is_super_admin() or exists (select 1 from public.internship_placements p where p.id = internship_journals.placement_id and p.school_supervisor_id = public.current_teacher_id()));

create policy internship_assessments_select_scoped on public.internship_assessments
for select to authenticated
using (public.is_super_admin() or public.is_principal() or exists (select 1 from public.internship_placements p where p.id = internship_assessments.placement_id and (p.school_supervisor_id = public.current_teacher_id() or public.can_access_student(p.student_id))));
create policy internship_assessments_manage_scoped on public.internship_assessments
for all to authenticated
using (public.is_super_admin() or exists (select 1 from public.internship_placements p where p.id = internship_assessments.placement_id and p.school_supervisor_id = public.current_teacher_id()))
with check (public.is_super_admin() or exists (select 1 from public.internship_placements p where p.id = internship_assessments.placement_id and p.school_supervisor_id = public.current_teacher_id()));

create policy vocational_competencies_select_internal on public.vocational_competencies
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.has_role('teacher') or public.has_role('homeroom_teacher'));
create policy vocational_competencies_manage_super_admin on public.vocational_competencies
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy competency_elements_select_internal on public.competency_elements
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.has_role('teacher') or public.has_role('homeroom_teacher'));
create policy competency_elements_manage_super_admin on public.competency_elements
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy competency_criteria_select_internal on public.competency_criteria
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.has_role('teacher') or public.has_role('homeroom_teacher'));
create policy competency_criteria_manage_super_admin on public.competency_criteria
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy competency_assessments_select_scoped on public.competency_assessments
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.can_access_student(student_id));
create policy competency_assessments_manage_scoped on public.competency_assessments
for all to authenticated
using (public.is_super_admin() or public.is_homeroom_teacher_for_class(class_id) or exists (select 1 from public.teacher_assignments ta where ta.class_id = competency_assessments.class_id and ta.teacher_id = public.current_teacher_id()))
with check (public.is_super_admin() or public.is_homeroom_teacher_for_class(class_id) or exists (select 1 from public.teacher_assignments ta where ta.class_id = competency_assessments.class_id and ta.teacher_id = public.current_teacher_id()));

-- REPORTS
create policy report_cards_select_scoped on public.report_cards
for select to authenticated
using (
  public.is_super_admin() or public.is_principal()
  or public.is_homeroom_teacher_for_class(class_id)
  or public.can_access_student(student_id)
);
create policy report_cards_insert_scoped on public.report_cards
for insert to authenticated
with check (public.is_super_admin() or public.is_homeroom_teacher_for_class(class_id));
create policy report_cards_update_scoped on public.report_cards
for update to authenticated
using (public.is_super_admin() or public.is_homeroom_teacher_for_class(class_id) or public.is_principal())
with check (public.is_super_admin() or public.is_homeroom_teacher_for_class(class_id) or public.is_principal());
create policy report_cards_delete_super_admin on public.report_cards
for delete to authenticated using (public.is_super_admin());

create policy homeroom_notes_select_scoped on public.homeroom_notes
for select to authenticated
using (
  public.is_super_admin() or public.is_principal()
  or exists (select 1 from public.report_cards rc where rc.id = homeroom_notes.report_card_id and public.is_homeroom_teacher_for_class(rc.class_id))
);
create policy homeroom_notes_manage_homeroom on public.homeroom_notes
for all to authenticated
using (public.is_super_admin() or exists (select 1 from public.report_cards rc where rc.id = homeroom_notes.report_card_id and public.is_homeroom_teacher_for_class(rc.class_id)))
with check (public.is_super_admin() or exists (select 1 from public.report_cards rc where rc.id = homeroom_notes.report_card_id and public.is_homeroom_teacher_for_class(rc.class_id)));

create policy report_approvals_select_scoped on public.report_approvals
for select to authenticated
using (
  public.is_super_admin() or public.is_principal()
  or exists (select 1 from public.report_cards rc where rc.id = report_approvals.report_card_id and (public.is_homeroom_teacher_for_class(rc.class_id) or public.can_access_student(rc.student_id)))
);
create policy report_approvals_insert_scoped on public.report_approvals
for insert to authenticated
with check (
  public.is_super_admin() or public.is_principal()
  or exists (select 1 from public.report_cards rc where rc.id = report_approvals.report_card_id and public.is_homeroom_teacher_for_class(rc.class_id))
);
-- no update/delete: append-only

create policy report_snapshots_select_scoped on public.report_snapshots
for select to authenticated
using (
  public.is_super_admin() or public.is_principal()
  or exists (select 1 from public.report_cards rc where rc.id = report_snapshots.report_card_id and (public.is_homeroom_teacher_for_class(rc.class_id) or public.can_access_student(rc.student_id)))
);
create policy report_snapshots_insert_admin_principal on public.report_snapshots
for insert to authenticated
with check (public.is_super_admin() or public.is_principal());
-- no update/delete: immutable by policy

-- CERTIFICATES / RECEIPTS / PROMOTION / GRADUATION
create policy certificate_templates_select_internal on public.certificate_templates
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.has_role('teacher') or public.has_role('homeroom_teacher'));
create policy certificate_templates_manage_super_admin on public.certificate_templates
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy certificates_select_scoped on public.certificates
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.can_access_student(student_id));
create policy certificates_manage_super_admin on public.certificates
for all to authenticated using (public.is_super_admin()) with check (public.is_super_admin());

create policy report_receipts_select_scoped on public.report_receipts
for select to authenticated
using (public.is_super_admin() or public.is_principal() or exists (select 1 from public.report_cards rc where rc.id = report_receipts.report_card_id and public.is_homeroom_teacher_for_class(rc.class_id)));
create policy report_receipts_manage_scoped on public.report_receipts
for all to authenticated
using (public.is_super_admin() or exists (select 1 from public.report_cards rc where rc.id = report_receipts.report_card_id and public.is_homeroom_teacher_for_class(rc.class_id)))
with check (public.is_super_admin() or exists (select 1 from public.report_cards rc where rc.id = report_receipts.report_card_id and public.is_homeroom_teacher_for_class(rc.class_id)));

create policy promotion_decisions_select_scoped on public.promotion_decisions
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.is_homeroom_teacher_for_class(from_class_id));
create policy promotion_decisions_manage_scoped on public.promotion_decisions
for all to authenticated
using (public.is_super_admin() or public.is_homeroom_teacher_for_class(from_class_id) or public.is_principal())
with check (public.is_super_admin() or public.is_homeroom_teacher_for_class(from_class_id) or public.is_principal());

create policy graduation_decisions_select_scoped on public.graduation_decisions
for select to authenticated
using (public.is_super_admin() or public.is_principal() or public.can_access_student(student_id));
create policy graduation_decisions_manage_admin_principal on public.graduation_decisions
for all to authenticated
using (public.is_super_admin() or public.is_principal())
with check (public.is_super_admin() or public.is_principal());

-- AUDIT / DOCUMENTS / BACKUP
create policy audit_logs_select_admin_principal on public.audit_logs
for select to authenticated
using (public.is_super_admin() or public.is_principal());
create policy audit_logs_insert_authenticated on public.audit_logs
for insert to authenticated
with check (actor_user_id = auth.uid() or public.is_super_admin());
-- no update/delete policies: append-only

create policy document_metadata_select_scoped on public.document_metadata
for select to authenticated
using (
  public.is_super_admin() or public.is_principal()
  or uploaded_by = auth.uid()
  or (owner_table = 'students' and public.can_access_student(owner_id))
  or (owner_table = 'report_cards' and exists (select 1 from public.report_cards rc where rc.id = document_metadata.owner_id and (public.is_homeroom_teacher_for_class(rc.class_id) or public.can_access_student(rc.student_id))))
);
create policy document_metadata_insert_scoped on public.document_metadata
for insert to authenticated
with check (uploaded_by = auth.uid() or public.is_super_admin());
create policy document_metadata_update_owner_or_admin on public.document_metadata
for update to authenticated
using (uploaded_by = auth.uid() or public.is_super_admin())
with check (uploaded_by = auth.uid() or public.is_super_admin());
create policy document_metadata_delete_admin on public.document_metadata
for delete to authenticated using (public.is_super_admin());

create policy backup_logs_select_admin_principal on public.backup_logs
for select to authenticated
using (public.is_super_admin() or public.is_principal());
create policy backup_logs_manage_super_admin on public.backup_logs
for all to authenticated
using (public.is_super_admin())
with check (public.is_super_admin());

commit;
