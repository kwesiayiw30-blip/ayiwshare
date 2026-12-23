create extension if not exists pgcrypto;
create table if not exists public.share_folders (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid references auth.users(id) on delete cascade,
 token text not null unique check (token ~ '^[a-f0-9]{48}$'),
 name text not null check (char_length(name) between 1 and 64),
 created_at timestamptz not null default now(),
 expires_at timestamptz not null
);
create index if not exists share_folders_owner_created_idx on public.share_folders(owner_id,created_at desc);
create table if not exists public.folder_items (
 id uuid primary key default gen_random_uuid(),
 folder_id uuid not null references public.share_folders(id) on delete cascade,
 kind text not null check(kind in ('text','link','file')),
 text_content text,
 file_path text,
 file_name text,
 mime_type text,
 size bigint,
 created_at timestamptz not null default now(),
 constraint folder_item_payload check (
   (kind in ('text','link') and text_content is not null and file_path is null and size is null) or
   (kind='file' and text_content is null and file_path is not null and file_name is not null and size between 1 and 52428800)
 )
);
create index if not exists folder_items_folder_idx on public.folder_items(folder_id,created_at);
create table if not exists public.pending_share_folders (
 token text primary key check(token ~ '^[a-f0-9]{48}$'),
 owner_id uuid references auth.users(id) on delete cascade,
 name text not null check(char_length(name) between 1 and 64),
 expires_at timestamptz not null,
 created_at timestamptz not null default now()
);
create table if not exists public.pending_share_uploads (
 id uuid primary key default gen_random_uuid(),
 folder_token text not null references public.pending_share_folders(token) on delete cascade,
 file_path text not null unique,
 file_name text not null,
 mime_type text not null,
 size bigint not null check(size between 1 and 52428800),
 created_at timestamptz not null default now()
);
alter table public.share_folders enable row level security;
alter table public.folder_items enable row level security;
alter table public.pending_share_folders enable row level security;
alter table public.pending_share_uploads enable row level security;
create policy "owners read their folders" on public.share_folders for select to authenticated using(owner_id=auth.uid());
create policy "owners delete their folders" on public.share_folders for delete to authenticated using(owner_id=auth.uid());
create policy "owners read their folder items" on public.folder_items for select to authenticated using(exists(select 1 from public.share_folders f where f.id=folder_id and f.owner_id=auth.uid()));
create policy "owners delete their folder items" on public.folder_items for delete to authenticated using(exists(select 1 from public.share_folders f where f.id=folder_id and f.owner_id=auth.uid()));
grant select, insert, delete on table public.share_folders,public.folder_items,public.pending_share_folders,public.pending_share_uploads to service_role;
insert into storage.buckets(id,name,public,file_size_limit) values('shares','shares',false,52428800) on conflict(id) do update set public=false,file_size_limit=52428800;
create policy "owners read their private share files" on storage.objects for select to authenticated using(bucket_id='shares' and (storage.foldername(name))[1]=auth.uid()::text);
create policy "owners upload their private share files" on storage.objects for insert to authenticated with check(bucket_id='shares' and (storage.foldername(name))[1]=auth.uid()::text);
create policy "owners delete their private share files" on storage.objects for delete to authenticated using(bucket_id='shares' and (storage.foldername(name))[1]=auth.uid()::text);
