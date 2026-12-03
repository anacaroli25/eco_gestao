-- ==============================================================================
-- EcoGestão - Complemento SQL (Trigger de Profiles, RLS e Storage)
-- ==============================================================================
-- Script idempotente para execução direta no SQL Editor do Supabase.
-- Seguro para rodar em projetos que já executaram o supabase_schema.sql.
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- 1. Função auxiliar e Trigger automática de profiles
-- ------------------------------------------------------------------------------

-- Função auxiliar para checar se o usuário logado é consultor ou admin (evita recursão de RLS)
create or replace function public.is_consultor_ou_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles
    where id = auth.uid()
      and role in ('consultor', 'admin')
  );
$$;

-- Trigger para criar o perfil automaticamente ao cadastrar usuário no Supabase Auth
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, nome_completo, role)
  values (
    new.id,
    coalesce(
      nullif(trim(new.raw_user_meta_data->>'nome_completo'), ''),
      split_part(new.email, '@', 1),
      'Cliente EcoGestão'
    ),
    'cliente'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- Garante que usuários já cadastrados antes também tenham linha em public.profiles
insert into public.profiles (id, nome_completo, role)
select
  u.id,
  coalesce(
    nullif(trim(u.raw_user_meta_data->>'nome_completo'), ''),
    split_part(u.email, '@', 1),
    'Cliente EcoGestão'
  ),
  'cliente'
from auth.users u
on conflict (id) do nothing;

-- ------------------------------------------------------------------------------
-- 2. Políticas de Row Level Security (RLS) das 7 tabelas em public
-- ------------------------------------------------------------------------------

alter table public.profiles enable row level security;
alter table public.orgaos_ambientais enable row level security;
alter table public.processos enable row level security;
alter table public.documentos enable row level security;
alter table public.pendencias enable row level security;
alter table public.historico_movimentacoes enable row level security;
alter table public.notificacoes enable row level security;

-- 2.1 PROFILES
drop policy if exists "Clientes leem e atualizam seu proprio perfil" on public.profiles;
create policy "Clientes leem e atualizam seu proprio perfil"
on public.profiles for all
to authenticated
using (auth.uid() = id or public.is_consultor_ou_admin())
with check (auth.uid() = id or public.is_consultor_ou_admin());

-- 2.2 ORGAOS_AMBIENTAIS (leitura liberada para o app listar os órgãos + cadastro por autenticados)
drop policy if exists "Leitura publica de orgaos ambientais" on public.orgaos_ambientais;
create policy "Leitura publica de orgaos ambientais"
on public.orgaos_ambientais for select
to anon, authenticated
using (true);

drop policy if exists "Usuarios autenticados cadastram orgaos ambientais" on public.orgaos_ambientais;
create policy "Usuarios autenticados cadastram orgaos ambientais"
on public.orgaos_ambientais for insert
to authenticated
with check (true);

-- 2.3 PROCESSOS (SELECT, INSERT, UPDATE e DELETE)
drop policy if exists "Usuarios leem seus proprios processos" on public.processos;
drop policy if exists "Usuarios criam processos" on public.processos;
drop policy if exists "Usuarios atualizam seus proprios processos" on public.processos;
drop policy if exists "Usuarios removem seus proprios processos" on public.processos;

create policy "Usuarios leem seus proprios processos"
on public.processos for select
to authenticated
using (auth.uid() = user_id or public.is_consultor_ou_admin());

create policy "Usuarios criam processos"
on public.processos for insert
to authenticated
with check (auth.uid() = user_id or public.is_consultor_ou_admin());

create policy "Usuarios atualizam seus proprios processos"
on public.processos for update
to authenticated
using (auth.uid() = user_id or public.is_consultor_ou_admin())
with check (auth.uid() = user_id or public.is_consultor_ou_admin());

create policy "Usuarios removem seus proprios processos"
on public.processos for delete
to authenticated
using (auth.uid() = user_id or public.is_consultor_ou_admin());

-- 2.4 DOCUMENTOS (OCR + Tela 04 + Tela 05)
drop policy if exists "Usuarios gerenciam documentos dos seus processos" on public.documentos;
create policy "Usuarios gerenciam documentos dos seus processos"
on public.documentos for all
to authenticated
using (
  exists (
    select 1 from public.processos p
    where p.id = documentos.processo_id
      and (p.user_id = auth.uid() or public.is_consultor_ou_admin())
  )
)
with check (
  exists (
    select 1 from public.processos p
    where p.id = documentos.processo_id
      and (p.user_id = auth.uid() or public.is_consultor_ou_admin())
  )
);

-- 2.5 PENDENCIAS (OCR + Tela 04 + Tela 05)
drop policy if exists "Usuarios gerenciam pendencias dos seus processos" on public.pendencias;
create policy "Usuarios gerenciam pendencias dos seus processos"
on public.pendencias for all
to authenticated
using (
  exists (
    select 1 from public.processos p
    where p.id = pendencias.processo_id
      and (p.user_id = auth.uid() or public.is_consultor_ou_admin())
  )
)
with check (
  exists (
    select 1 from public.processos p
    where p.id = pendencias.processo_id
      and (p.user_id = auth.uid() or public.is_consultor_ou_admin())
  )
);

-- 2.6 HISTORICO_MOVIMENTACOES (Timeline da Tela 04 + registros do OCR/Tela 05)
drop policy if exists "Usuarios gerenciam historico dos seus processos" on public.historico_movimentacoes;
create policy "Usuarios gerenciam historico dos seus processos"
on public.historico_movimentacoes for all
to authenticated
using (
  exists (
    select 1 from public.processos p
    where p.id = historico_movimentacoes.processo_id
      and (p.user_id = auth.uid() or public.is_consultor_ou_admin())
  )
)
with check (
  exists (
    select 1 from public.processos p
    where p.id = historico_movimentacoes.processo_id
      and (p.user_id = auth.uid() or public.is_consultor_ou_admin())
  )
);

-- 2.7 NOTIFICACOES
drop policy if exists "Usuarios gerenciam suas proprias notificacoes" on public.notificacoes;
create policy "Usuarios gerenciam suas proprias notificacoes"
on public.notificacoes for all
to authenticated
using (auth.uid() = user_id or public.is_consultor_ou_admin())
with check (auth.uid() = user_id or public.is_consultor_ou_admin());

-- ------------------------------------------------------------------------------
-- 3. Bucket e permissões do Supabase Storage (processos-documentos)
-- ------------------------------------------------------------------------------

-- Cria o bucket (privado) caso ainda não exista
insert into storage.buckets (id, name, public)
values ('processos-documentos', 'processos-documentos', false)
on conflict (id) do nothing;

-- Permite upload/download/exclusão na pasta do próprio usuário ({userId}/...)
drop policy if exists "Storage: usuario gerencia seus arquivos" on storage.objects;
create policy "Storage: usuario gerencia seus arquivos"
on storage.objects for all
to authenticated
using (
  bucket_id = 'processos-documentos'
  and (
    (storage.foldername(name))[1] = auth.uid()::text
    or public.is_consultor_ou_admin()
  )
)
with check (
  bucket_id = 'processos-documentos'
  and (
    (storage.foldername(name))[1] = auth.uid()::text
    or public.is_consultor_ou_admin()
  )
);

-- ------------------------------------------------------------------------------
-- 4. Catálogo completo de Órgãos Ambientais (SISNAMA - Federal, Estaduais e Municipais)
-- ------------------------------------------------------------------------------
insert into public.orgaos_ambientais (sigla, nome, esfera) values
  -- Federais
  ('IBAMA', 'Instituto Brasileiro do Meio Ambiente e dos Recursos Naturais Renováveis', 'Federal'),
  ('ICMBio', 'Instituto Chico Mendes de Conservação da Biodiversidade', 'Federal'),
  ('ANA', 'Agência Nacional de Águas e Saneamento Básico', 'Federal'),
  ('IPHAN', 'Instituto do Patrimônio Histórico e Artístico Nacional', 'Federal'),
  ('FUNAI', 'Fundação Nacional dos Povos Indígenas', 'Federal'),
  ('INCRA', 'Instituto Nacional de Colonização e Reforma Agrária', 'Federal'),
  ('ANM', 'Agência Nacional de Mineração', 'Federal'),
  ('SFB', 'Serviço Florestal Brasileiro', 'Federal'),

  -- Estaduais (OEMAs - 26 Estados + DF)
  ('NATURATINS', 'Instituto Natureza do Tocantins (TO)', 'Estadual'),
  ('IMAC', 'Instituto de Meio Ambiente do Acre (AC)', 'Estadual'),
  ('IMA-AL', 'Instituto do Meio Ambiente do Estado de Alagoas (AL)', 'Estadual'),
  ('SEMA-AP', 'Secretaria de Estado do Meio Ambiente do Amapá (AP)', 'Estadual'),
  ('IPAAM', 'Instituto de Proteção Ambiental do Amazonas (AM)', 'Estadual'),
  ('INEMA', 'Instituto do Meio Ambiente e Recursos Hídricos (BA)', 'Estadual'),
  ('SEMACE', 'Superintendência Estadual do Meio Ambiente (CE)', 'Estadual'),
  ('IBRAM-DF', 'Instituto Brasília Ambiental (DF)', 'Estadual'),
  ('IEMA', 'Instituto Estadual de Meio Ambiente e Recursos Hídricos (ES)', 'Estadual'),
  ('SEMAD-GO', 'Secretaria de Estado de Meio Ambiente e Desenvolvimento Sustentável (GO)', 'Estadual'),
  ('SEMA-MA', 'Secretaria de Estado de Meio Ambiente e Recursos Naturais (MA)', 'Estadual'),
  ('SEMA-MT', 'Secretaria de Estado de Meio Ambiente (MT)', 'Estadual'),
  ('IMASUL', 'Instituto de Meio Ambiente de Mato Grosso do Sul (MS)', 'Estadual'),
  ('SEMAD-MG', 'Secretaria de Estado de Meio Ambiente e Desenvolvimento Sustentável (MG)', 'Estadual'),
  ('SEMAS-PA', 'Secretaria de Estado de Meio Ambiente e Sustentabilidade (PA)', 'Estadual'),
  ('SUDEMA', 'Superintendência de Administração do Meio Ambiente (PB)', 'Estadual'),
  ('IAT', 'Instituto Água e Terra (PR)', 'Estadual'),
  ('CPRH', 'Agência Estadual de Meio Ambiente (PE)', 'Estadual'),
  ('SEMARH-PI', 'Secretaria de Estado do Meio Ambiente e Recursos Hídricos (PI)', 'Estadual'),
  ('INEA', 'Instituto Estadual do Ambiente (RJ)', 'Estadual'),
  ('IDEMA', 'Instituto de Desenvolvimento Sustentável e Meio Ambiente (RN)', 'Estadual'),
  ('FEPAM', 'Fundação Estadual de Proteção Ambiental (RS)', 'Estadual'),
  ('SEDAM', 'Secretaria de Estado do Desenvolvimento Ambiental (RO)', 'Estadual'),
  ('FEMARH', 'Fundação Estadual do Meio Ambiente e Recursos Hídricos (RR)', 'Estadual'),
  ('IMA-SC', 'Instituto do Meio Ambiente de Santa Catarina (SC)', 'Estadual'),
  ('CETESB', 'Companhia Ambiental do Estado de São Paulo (SP)', 'Estadual'),
  ('ADEMA', 'Administração Estadual do Meio Ambiente (SE)', 'Estadual'),

  -- Municipais
  ('FMA', 'Fundação Municipal de Meio Ambiente (Palmas-TO)', 'Municipal'),
  ('SEDEMA', 'Secretaria Municipal de Meio Ambiente', 'Municipal'),
  ('SEMMA', 'Secretaria Municipal de Meio Ambiente (SEMMA)', 'Municipal'),
  ('SMMA', 'Secretaria Municipal do Meio Ambiente (SMMA)', 'Municipal')
on conflict (sigla) do nothing;

-- ------------------------------------------------------------------------------
-- 5. Queries opcionais de verificação (descomente para conferir após executar)
-- ------------------------------------------------------------------------------
-- -- Deve listar políticas para todas as 7 tabelas em public:
-- select tablename, policyname, cmd
-- from pg_policies
-- where schemaname = 'public'
-- order by tablename, policyname;
--
-- -- Deve retornar o bucket 'processos-documentos':
-- select id, name, public
-- from storage.buckets
-- where id = 'processos-documentos';
