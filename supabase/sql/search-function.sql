create or replace function match_chunks(
  query_embedding vector(768),
  match_threshold float default 0.6,  -- tune for your data; every embedding model scores differently
  match_count int default 5
)
returns table (id bigint, document_id bigint, title text, content text, similarity float)
language sql stable
as $$
  select c.id, c.document_id, d.title, c.content,
         1 - (c.embedding <=> query_embedding) as similarity
  from document_chunks c
  join documents d on d.id = c.document_id
  where 1 - (c.embedding <=> query_embedding) > match_threshold
  order by c.embedding <=> query_embedding   -- order by the raw operator so an index can be used
  limit match_count;
$$;
 
grant execute on function match_chunks to anon;  -- same rule as tables: say who may call it