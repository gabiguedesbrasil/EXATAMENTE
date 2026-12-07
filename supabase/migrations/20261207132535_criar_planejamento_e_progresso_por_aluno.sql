create table public.planejamentos_semanais (
  usuario_id uuid not null references auth.users(id) on delete cascade,
  conteudo_id uuid not null references public.conteudos(id) on delete cascade,
  semana_inicio date not null,
  criado_em timestamptz not null default now(),
  constraint planejamentos_semanais_pkey primary key (usuario_id, conteudo_id, semana_inicio)
);

comment on table public.planejamentos_semanais is
  'Temas escolhidos por cada participante para estudar em uma semana. A disciplina é identificada pelo conteudo_id.';
comment on column public.planejamentos_semanais.semana_inicio is
  'Data da segunda-feira que inicia a semana do planejamento.';

create index planejamentos_semanais_usuario_semana_idx
  on public.planejamentos_semanais (usuario_id, semana_inicio);
create index planejamentos_semanais_conteudo_idx
  on public.planejamentos_semanais (conteudo_id);

alter table public.planejamentos_semanais enable row level security;

create policy "Participante pode visualizar seu planejamento semanal"
  on public.planejamentos_semanais for select to authenticated
  using ((select auth.uid()) = usuario_id);

create policy "Participante pode adicionar temas ao próprio planejamento"
  on public.planejamentos_semanais for insert to authenticated
  with check ((select auth.uid()) = usuario_id);

create policy "Participante pode atualizar seu próprio planejamento"
  on public.planejamentos_semanais for update to authenticated
  using ((select auth.uid()) = usuario_id)
  with check ((select auth.uid()) = usuario_id);

create policy "Participante pode remover temas do próprio planejamento"
  on public.planejamentos_semanais for delete to authenticated
  using ((select auth.uid()) = usuario_id);

grant select, insert, update, delete on public.planejamentos_semanais to authenticated;

create table public.progresso_conteudos (
  usuario_id uuid not null references auth.users(id) on delete cascade,
  conteudo_id uuid not null references public.conteudos(id) on delete cascade,
  concluido boolean not null default false,
  atualizado_em timestamptz not null default now(),
  constraint progresso_conteudos_pkey primary key (usuario_id, conteudo_id)
);

comment on table public.progresso_conteudos is
  'Registra individualmente se cada participante marcou um conteúdo do mapa pedagógico como concluído.';

alter table public.progresso_conteudos enable row level security;

create policy "Participante pode visualizar seu próprio progresso"
  on public.progresso_conteudos for select to authenticated
  using ((select auth.uid()) = usuario_id);

create policy "Participante pode registrar seu próprio progresso"
  on public.progresso_conteudos for insert to authenticated
  with check ((select auth.uid()) = usuario_id);

create policy "Participante pode atualizar seu próprio progresso"
  on public.progresso_conteudos for update to authenticated
  using ((select auth.uid()) = usuario_id)
  with check ((select auth.uid()) = usuario_id);

create policy "Participante pode remover seu próprio progresso"
  on public.progresso_conteudos for delete to authenticated
  using ((select auth.uid()) = usuario_id);

grant select, insert, update, delete on public.progresso_conteudos to authenticated;
