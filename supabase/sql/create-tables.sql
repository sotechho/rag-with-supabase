create table if not exists documents (
  id bigserial primary key,
  title text not null,
  created_at timestamptz default now()
);
 
create table if not exists document_chunks (
  id bigserial primary key,
  document_id bigint not null references documents on delete cascade,
  chunk_index int not null,
  content text not null,
  embedding vector(768)   -- must match the embedding model's output size
);

-- TODO: For a real app, you probably want to restrict this to authenticated users only, or even just the service role. But for this demo, we allow anyone to insert documents and chunks.
grant select, insert on documents, document_chunks to anon; 
grant usage on sequence documents_id_seq, document_chunks_id_seq to anon;
-- NOTE: If grant doesn't work, you may turn off row level security or grant using supabase dashboard. 