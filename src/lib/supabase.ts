import { createClient } from '@supabase/supabase-js';
const url=import.meta.env.VITE_SUPABASE_URL as string|undefined; const key=import.meta.env.VITE_SUPABASE_ANON_KEY as string|undefined;
export const supabase=url&&key?createClient(url,key):null;
export type Share={id:string;token:string;kind:'text'|'file';text_content:string|null;file_path:string|null;file_name:string|null;mime_type:string|null;size:number|null;created_at:string;expires_at:string};
export function requireSupabase(){if(!supabase)throw new Error('Supabase is not configured. Add the project URL and anon key to .env.local.');return supabase;}
