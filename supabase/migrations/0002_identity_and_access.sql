-- 0002_identity_and_access.sql
-- Tujuan: tabel identitas aplikasi, role, permission, dan relasi user-role.
-- Bergantung pada: 0001_extensions_and_helpers.sql

begin;

-- Profil aplikasi (1:1 dengan auth.users). Tidak menyimpan password.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email text,
  phone text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint profiles_email_format_chk check (email is null or position('@' in email) > 1)
);

comment on table public.profiles is 'Profil aplikasi terhubung ke auth.users; password dikelola Supabase Auth.';
comment on column public.profiles.id is 'Sama dengan auth.users.id.';

create table if not exists public.roles (
  id uuid primary key default gen_random_uuid(),
  code text not null,
  name text not null,
  description text,
  is_system boolean not null default true,
  created_at timestamptz not null default now(),
  constraint roles_code_uniq unique (code),
  constraint roles_code_chk check (code in ('super_admin', 'teacher', 'homeroom_teacher', 'principal'))
);

comment on table public.roles is 'Master role sistem. Role default mengikuti PRD: super_admin, teacher, homeroom_teacher, principal.';

create table if not exists public.permissions (
  id uuid primary key default gen_random_uuid(),
  code text not null,
  module text not null,
  action text not null,
  description text,
  created_at timestamptz not null default now(),
  constraint permissions_code_uniq unique (code),
  constraint permissions_code_format_chk check (code = module || '.' || action)
);

comment on table public.permissions is 'Master permission per modul/aksi.';

create table if not exists public.user_roles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  role_id uuid not null references public.roles(id) on delete restrict,
  assigned_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  constraint user_roles_user_role_uniq unique (user_id, role_id)
);

comment on table public.user_roles is 'Relasi many-to-many user dan role.';

create table if not exists public.role_permissions (
  id uuid primary key default gen_random_uuid(),
  role_id uuid not null references public.roles(id) on delete cascade,
  permission_id uuid not null references public.permissions(id) on delete cascade,
  created_at timestamptz not null default now(),
  constraint role_permissions_role_permission_uniq unique (role_id, permission_id)
);

comment on table public.role_permissions is 'Relasi many-to-many role dan permission.';

create index if not exists profiles_email_idx on public.profiles (lower(email));
create index if not exists user_roles_user_id_idx on public.user_roles (user_id);
create index if not exists user_roles_role_id_idx on public.user_roles (role_id);
create index if not exists role_permissions_role_id_idx on public.role_permissions (role_id);
create index if not exists role_permissions_permission_id_idx on public.role_permissions (permission_id);

commit;
