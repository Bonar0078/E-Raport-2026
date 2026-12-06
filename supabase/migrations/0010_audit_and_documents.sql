-- 0010_audit_and_documents.sql
-- Tujuan: audit log, metadata dokumen, dan metadata backup.
-- Bergantung pada: 0002

begin;

create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_user_id uuid references public.profiles(id) on delete set null,
  action text not null,
  entity_table text not null,
  entity_id uuid,
  old_data jsonb,
  new_data jsonb,
  reason text,
  ip_address text,
  user_agent text,
  created_at timestamptz not null default now()
);

create index if not exists audit_logs_actor_user_id_idx on public.audit_logs (actor_user_id);
create index if not exists audit_logs_entity_idx on public.audit_logs (entity_table, entity_id);
create index if not exists audit_logs_created_at_idx on public.audit_logs (created_at desc);
comment on table public.audit_logs is 'Audit log append-only. Jangan simpan password/token/secret.';

create table if not exists public.document_metadata (
  id uuid primary key default gen_random_uuid(),
  owner_table text not null,
  owner_id uuid not null,
  bucket_id text not null,
  object_path text not null,
  file_name text not null,
  mime_type text,
  file_size bigint,
  uploaded_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  constraint document_metadata_file_size_chk check (file_size is null or file_size >= 0),
  constraint document_metadata_bucket_path_uniq unique (bucket_id, object_path)
);

create index if not exists document_metadata_owner_idx on public.document_metadata (owner_table, owner_id);
create index if not exists document_metadata_uploaded_by_idx on public.document_metadata (uploaded_by);

create table if not exists public.backup_logs (
  id uuid primary key default gen_random_uuid(),
  backup_type text not null,
  storage_location text,
  status text not null default 'pending',
  started_at timestamptz not null default now(),
  completed_at timestamptz,
  created_by uuid references public.profiles(id) on delete set null,
  notes text,
  constraint backup_logs_status_chk check (status in ('pending', 'running', 'success', 'failed'))
);

create index if not exists backup_logs_status_idx on public.backup_logs (status);
create index if not exists backup_logs_started_at_idx on public.backup_logs (started_at desc);

commit;
