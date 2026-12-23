-- The get-share Edge Function uses the server-only service_role key.
-- RLS remains enabled; only service_role receives these table privileges.
grant select, insert, delete on table
  public.share_folders,
  public.folder_items,
  public.pending_share_folders,
  public.pending_share_uploads
to service_role;
