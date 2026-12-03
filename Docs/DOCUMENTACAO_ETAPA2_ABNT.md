<!-- Documentação Técnica — Etapa 2 (Normas ABNT: NBR 14724, NBR 6023, NBR 6024 e NBR 6027) -->
<!-- Versão Word formatada para impressão/PDF disponível em: Docs/ETAPA_2_EcoGestao_ABNT.docx -->

<div align="center">

**INSTITUTO FEDERAL DE EDUCAÇÃO, CIÊNCIA E TECNOLOGIA DO TOCANTINS (IFTO)**  
**CURSO SUPERIOR DE TECNOLOGIA EM ANÁLISE E DESENVOLVIMENTO DE SISTEMAS**

<br><br><br>

**ANA CAROLINE DA SILVA SOARES**  
**[NOME COMPLETO DO(A) 2º INTEGRANTE]**

<br><br><br><br>

# ECOGESTÃO: PLATAFORMA DIGITAL PARA GESTÃO E ACOMPANHAMENTO DE PROCESSOS AMBIENTAIS
## Etapa 2: Desenvolvimento das funcionalidades

<br><br><br><br><br>

**[Cidade] – TO**  
**2026**

</div>

---

<div align="center">

**ANA CAROLINE DA SILVA SOARES**  
**[NOME COMPLETO DO(A) 2º INTEGRANTE]**

<br><br><br>

# ECOGESTÃO: PLATAFORMA DIGITAL PARA GESTÃO E ACOMPANHAMENTO DE PROCESSOS AMBIENTAIS
## Etapa 2: Desenvolvimento das funcionalidades

</div>

<br>

> Documentação técnica referente à Etapa 2 (Desenvolvimento das funcionalidades), apresentada ao Prof. Vinícius Miranda Aires, como requisito parcial de avaliação no curso de Tecnologia em Análise e Desenvolvimento de Sistemas do Instituto Federal de Educação, Ciência e Tecnologia do Tocantins (IFTO).

<div align="center">

<br><br>

**[Cidade] – TO**  
**2026**

</div>

---

## SUMÁRIO

1. [INTRODUÇÃO](#1-introdução)  
2. [IDENTIFICAÇÃO DO PROJETO E LINK ATUALIZADO DO REPOSITÓRIO](#2-identificação-do-projeto-e-link-atualizado-do-repositório)  
3. [TELAS IMPLEMENTADAS E ADEQUAÇÃO AOS WIREFRAMES ORIGINAIS](#3-telas-implementadas-e-adequação-aos-wireframes-originais)  
4. [FUNCIONALIDADES DESENVOLVIDAS, OPERAÇÕES DE CADASTRO/CONSULTA E NAVEGAÇÃO](#4-funcionalidades-desenvolvidas-operações-de-cadastroconsulta-e-navegação)  
   4.1 [Operações de Cadastro, Consulta e Atualização](#41-operações-de-cadastro-consulta-e-atualização)  
   4.2 [Configuração da Navegação entre as Telas](#42-configuração-da-navegação-entre-as-telas)  
5. [INTEGRAÇÃO COM O BANCO DE DADOS E EVIDÊNCIAS](#5-integração-com-o-banco-de-dados-e-evidências)  
6. [EVIDÊNCIAS DO DESENVOLVIMENTO](#6-evidências-do-desenvolvimento)  
   6.1 [Histórico de Commits no GitHub](#61-histórico-de-commits-no-github)  
   6.2 [Validação Estática e Testes Automatizados](#62-validação-estática-e-testes-automatizados)  
   6.3 [Prints e Evidências das Telas e do Banco](#63-prints-e-evidências-das-telas-e-do-banco)  
7. [FUNCIONALIDADES QUE AINDA PRECISAM SER CONCLUÍDAS (ETAPA 3)](#7-funcionalidades-que-ainda-precisam-ser-concluídas-etapa-3)  
8. [CONSIDERAÇÕES FINAIS](#8-considerações-finais)  
[REFERÊNCIAS](#referências)

---

## 1 INTRODUÇÃO

Após a definição da arquitetura, a criação do esquema relacional no Supabase e a estruturação inicial concluídas na Etapa 1, o desenvolvimento do sistema **EcoGestão** avançou para a implementação efetiva de suas interfaces e regras de negócio. A plataforma tem como objetivo permitir que clientes de consultorias ambientais, produtores rurais e empreendedores acompanhem processos de licenciamento ambiental junto a órgãos como NATURATINS, IBAMA, SEDEMA e SEMAD de forma centralizada e transparente.

Em atendimento aos requisitos da **Etapa 2 — Desenvolvimento das funcionalidades**, este documento apresenta o link atualizado do repositório, a descrição das telas implementadas e sua adequação aos wireframes originais, o detalhamento das operações de cadastro, consulta e navegação entre telas, as evidências da integração com o banco de dados PostgreSQL no Supabase, os resultados dos testes automatizados e o levantamento das pendências funcionais planejadas para a Etapa 3.

---

## 2 IDENTIFICAÇÃO DO PROJETO E LINK ATUALIZADO DO REPOSITÓRIO

* **Nome do sistema:** EcoGestão — Consultoria e Gestão Ambiental.
* **Finalidade:** Plataforma digital em Flutter integrada ao Supabase e à API do Google Gemini para centralizar a consulta de processos ambientais, o acompanhamento do histórico de movimentações, o tratamento de pendências documentais e o cadastro automatizado de protocolos via leitura OCR.
* **Integrantes da dupla:**
  * Ana Caroline da Silva Soares;
  * `[Inserir nome completo do(a) 2º integrante]`.
* **Link atualizado do repositório (GitHub):** `https://github.com/anacaroli25/eco_gestao` (atualizado até o commit `86685c9`).
* **Link dos wireframes originais (Figma):** `https://www.figma.com/design/DsWIHIG9aQ89z6P6BrMbOL/Sem-t%C3%ADtulo?node-id=0-1&m=dev&t=NX04Sq0jwUGhJudB-1`

---

## 3 TELAS IMPLEMENTADAS E ADEQUAÇÃO AOS WIREFRAMES ORIGINAIS

As cinco telas concebidas no projeto de Interação Humano-Computador (`Trab. IHC 5 Telas1.pdf` e Figma) foram implementadas em Flutter preservando a paleta institucional (`#176B3A`, `#57A66C`, `#E8F3EA` e `#F5F7F5`), as tipografias **Poppins** (títulos) e **Inter** (textos e formulários), a hierarquia visual em cards arredondados, os indicadores coloridos de status e os textos de feedback ao usuário. A Tabela 1 relaciona cada wireframe original à sua implementação no código-fonte.

**Tabela 1 – Comparativo entre wireframes originais e telas implementadas**

| Wireframe Original (Figma / IHC) | Tela Implementada (Arquivo Dart) | Adequação Visual e Funcional |
| :--- | :--- | :--- |
| **01 — Cadastro e Login** | `login_screen.dart` (`LoginScreen`) | Logotipo, selo `PORTAL DO CLIENTE`, rótulos acima dos campos, alternância Entrar/Criar conta, validação mínima de 6 caracteres e modal de recuperação de senha. |
| **Menu Inferior** | `main_shell_screen.dart` (`MainShellScreen`) | Barra inferior fixa com as 4 abas previstas (*Início*, *Processos*, *Notificações* e *Perfil*) mantendo estado via `IndexedStack`. |
| **02 — Home / Início** | `home_screen.dart` (`HomeScreen`) | Saudação personalizada, grade com 4 contadores (*Em andamento*, *Em análise*, *Com pendências*, *Licenças emitidas*), processos recentes e botão *"Ver todos os processos"*. |
| **03 — Processos** | `processos_list_screen.dart` (`ProcessosListScreen`) | Botão *"+ Adicionar processo"*, busca textual por empreendimento/protocolo/órgão, filtros combinados por órgão e status, contador e cards padronizados (`ProcessoCard`). |
| **Cadastro por Documento (OCR)** | `novo_processo_ocr_screen.dart` (`NovoProcessoOcrScreen`) | Expansão da ação *"Adicionar processo"* com leitura multimodal por IA Gemini, revisão editável, checklist de pendências e seletor de prazo. |
| **04 — Detalhes do Processo** | `processo_detalhes_screen.dart` (`ProcessoDetalhesScreen`) | Divulgação progressiva com dados cadastrais, linha do tempo (`historico_movimentacoes`), documentos anexados com modal de download e acesso às pendências. |
| **05 — Pendências e Ações** | `pendencias_acoes_screen.dart` (`PendenciasAcoesScreen`) | Banner *"Pendência identificada"*, lista de documentos solicitados, anexo de PDF/JPG/PNG até 10 MB, observações opcionais e tela de sucesso *"Documentos enviados com sucesso!"*. |
| **Perfil do Usuário** | `profile_screen.dart` (`ProfileScreen`) | Exibição de nome e e-mail do usuário autenticado e botão de logout com diálogo de confirmação. |

Fonte: Elaborado pelos autores (2026).

---

## 4 FUNCIONALIDADES DESENVOLVIDAS, OPERAÇÕES DE CADASTRO/CONSULTA E NAVEGAÇÃO

### 4.1 Operações de Cadastro, Consulta e Atualização

As operações principais do sistema encontram-se organizadas na camada de dados e integradas às telas da aplicação:

1. **Cadastro e Autenticação de Usuários (`AuthService`):**
   * Cadastro com `signUp` (salvando `nome_completo` nos metadados e sincronizando `public.profiles` via `ensureProfile`), login com `signInWithPassword`, envio de link de recuperação de senha (`sendPasswordReset`), encerramento de sessão (`signOut`) e tradução de exceções para português (`mapErrorMessage`).
2. **Cadastro de Processos com OCR Inteligente (`GeminiOcrService` e `OcrPipelineService`):**
   * Permite selecionar arquivo PDF (`file_picker`) ou imagem (`image_picker`), enviar os bytes em Base64 à API REST do Google Gemini (`gemini-3.5-flash-lite` com fallback para `gemini-3-flash-preview`), receber JSON estruturado com os dados do processo e pendências identificadas, permitir edição/confirmação pelo usuário e executar a persistência completa no Supabase Storage e nas tabelas `processos`, `documentos`, `pendencias` e `historico_movimentacoes`.
3. **Consulta, Busca e Filtragem de Processos (`ProcessosRepository`):**
   * Consulta processos vinculados ao usuário autenticado com *join* em `orgaos_ambientais(sigla, nome)`, filtragem por órgão e status, busca textual em tempo real por empreendimento, número de protocolo ou sigla do órgão, além do cálculo dos contadores para os cards da Home (`getContadores`) e suporte a dados de demonstração no primeiro acesso.
4. **Consulta de Detalhes, Timeline e Documentos (`ProcessoDetalhesRepository`):**
   * Carrega o pacote completo do processo (`ProcessoDetalhesBundle`) reunindo dados atualizados, linha do tempo (`historico_movimentacoes`), documentos anexados (`documentos`) com geração de URL assinada (`createSignedUrl`) e pendências relacionadas.
5. **Envio de Comprovações e Atualização de Pendências (`PendenciasRepository`):**
   * Valida formato (PDF, JPG ou PNG) e limite de 10 MB por arquivo na interface; realiza upload para `{userId}/respostas/{processoId}/...` no Storage; registra o documento em `documentos`; atualiza as pendências selecionadas para o status `em_analise_consultoria` vinculando `documento_resposta_id`; insere novo evento em `historico_movimentacoes`; e atualiza o status do processo em `processos` para `em_analise` quando não restam pendências abertas.

### 4.2 Configuração da Navegação entre as Telas

O roteamento e a sincronização de estado entre as telas foram estruturados em três níveis:

* **Portão de Autenticação Reativo (`_AuthGate` em `lib/main.dart`):** utiliza `StreamBuilder<AuthState>` escutando `supabaseClient.auth.onAuthStateChange`. Ao autenticar, o usuário é direcionado automaticamente para `MainShellScreen`; ao encerrar a sessão, retorna à `LoginScreen`.
* **Navegação por Abas (`MainShellScreen`):** utiliza `BottomNavigationBar` com 4 abas e `IndexedStack`, propagando um contador `_refreshTick` e callbacks (`onDataChanged`, `onNavigateToProcessos`, `onNavigateToHome`) para atualizar automaticamente os contadores da Home e a listagem de processos após cadastros ou envios de pendências.
* **Fluxo Hierárquico de Acompanhamento:** ao tocar em um card na `HomeScreen` ou na `ProcessosListScreen`, o usuário navega via `Navigator.push` para a `ProcessoDetalhesScreen` (Tela 04). Havendo pendências, acessa a `PendenciasAcoesScreen` (Tela 05) e, após concluir o envio, pode acionar *"Voltar ao painel principal"*, retornando à aba Início com os contadores atualizados (`'go_home'`).

---

## 5 INTEGRAÇÃO COM O BANCO DE DADOS E EVIDÊNCIAS

A aplicação comunica-se diretamente com o banco relacional **PostgreSQL** e com o **Storage** do Supabase por meio do cliente centralizado `supabaseClient` (`supabase_flutter: ^2.18.3`). No commit `86685c9`, o arquivo `supabase_schema.sql` foi ampliado com políticas de **Row Level Security (RLS)** para atualização de `processos` (`UPDATE`) e gerenciamento de `pendencias`, `historico_movimentacoes` e `notificacoes`, complementadas pelo script `supabase_rls_e_storage.sql` (trigger automática de `profiles` e políticas do bucket privado `processos-documentos`).

A Tabela 2 sintetiza a integração efetiva entre cada módulo do aplicativo e os objetos do banco de dados.

**Tabela 2 – Mapeamento da integração entre módulos Flutter e banco de dados Supabase**

| Módulo / Repositório | Tabelas e Bucket Utilizados | Operações Realizadas |
| :--- | :--- | :--- |
| `AuthService` | `auth.users`, `public.profiles` | Cadastro, login, reset de senha, consulta (`SELECT`) e garantia de perfil (`UPSERT`). |
| `ProcessosRepository` | `public.processos`, `public.orgaos_ambientais` | Listagem com filtros e join (`SELECT`), cálculo de métricas e inserção (`INSERT`). |
| `OcrPipelineService` | `processos-documentos` (Storage), `processos`, `documentos`, `pendencias`, `historico_movimentacoes` | Upload binário (`uploadBinary`) e inserções sequenciais (`INSERT`) após revisão do OCR. |
| `ProcessoDetalhesRepository` | `processos`, `historico_movimentacoes`, `documentos`, `pendencias`, `processos-documentos` | Consulta consolidada (`SELECT`) e geração de link temporário (`createSignedUrl`). |
| `PendenciasRepository` | `processos-documentos` (Storage), `documentos`, `pendencias`, `historico_movimentacoes`, `processos` | Upload de comprovantes, registro de documento (`INSERT`), atualização de pendências e processo (`UPDATE`) e registro na timeline (`INSERT`). |

Fonte: Elaborado pelos autores (2026).

---

## 6 EVIDÊNCIAS DO DESENVOLVIMENTO

### 6.1 Histórico de Commits no GitHub

O desenvolvimento incremental da dupla encontra-se registrado na branch `main` do repositório `https://github.com/anacaroli25/eco_gestao`, conforme a Tabela 3.

**Tabela 3 – Histórico de commits relevantes até a Etapa 2**

| Hash | Mensagem do Commit | Principais Entregas |
| :--- | :--- | :--- |
| `f6ea56c` | *Conexão inicial concluída* | Estrutura Flutter, tema visual, dependências e conexão validada com o Supabase. |
| `17e7b2f` | *Criação tela screen, home* | Tela 01 (`LoginScreen`), `AuthService`, `MainShellScreen` e `ProfileScreen`. |
| `57ee62f` | *4. Telas 02 e 03 (Home e Processos)* | Implementação de `HomeScreen`, `ProcessosListScreen`, `ProcessosRepository` e `ProcessoCard`. |
| `2922df0` | *5. OCR com Gemini ("Adicionar Processo")* | Implementação de `GeminiOcrService`, `OcrPipelineService`, `GeminiExtractedData` e `NovoProcessoOcrScreen`. |
| `f6b7596` | *Documentação OCR* | Relatório técnico do pipeline de OCR (`Docs/OCR_GEMINI.md`). |
| `e2337b6` | *Entrega: Etapas inicias EcoGestão* | Consolidação dos artefatos da Etapa 1 no repositório. |
| `86685c9` | *6. Telas 04 e 05 (Detalhes e Pendências)* | Implementação das Telas 04 e 05, repositórios de detalhes/pendências, políticas RLS no `supabase_schema.sql` e ampliação dos testes em `test/widget_test.dart`. |

Fonte: Elaborado pelos autores a partir do histórico Git (2026).

### 6.2 Validação Estática e Testes Automatizados

Após a atualização para o commit `86685c9`, executaram-se os comandos de validação do projeto Flutter:

* **Análise estática (`flutter analyze`):** concluída com **`No issues found!`** (0 erros e 0 avisos em todo o projeto).
* **Testes automatizados (`flutter test`):** todos os **5 testes de widget** em `test/widget_test.dart` foram aprovados (**`+5: All tests passed!`**), validando:
  1. Exibição da Tela 01 de Login e alternância para o formulário de Cadastro;
  2. Validação de campos obrigatórios (`E-mail` e `Senha`) na Tela 01;
  3. Navegação pelo menu inferior entre *Início*, *Processos*, *Notificações* e *Perfil*;
  4. Renderização da Tela 04 (`ProcessoDetalhesScreen`) com informações, linha do tempo, documentos e botão de resolução de pendências;
  5. Renderização da Tela 05 (`PendenciasAcoesScreen`) listando documentos solicitados e validando o bloqueio de envio sem arquivo anexado.

### 6.3 Prints e Evidências das Telas e do Banco

* **Figura 1 – Tela 01 (Login/Cadastro) e Tela 02 (Home / Início) em execução**  
  `[Inserir aqui os prints das Telas 01 e 02 rodando no navegador/emulador]`  
  *Fonte: Elaborado pelos autores (2026).*

* **Figura 2 – Tela 03 (Listagem de Processos com filtros) e Cadastro via OCR Gemini**  
  `[Inserir aqui os prints da Tela 03 e da tela NovoProcessoOcrScreen extraindo dados do documento]`  
  *Fonte: Elaborado pelos autores (2026).*

* **Figura 3 – Tela 04 (Detalhes do Processo, Timeline e Documentos Anexados)**  
  `[Inserir aqui o print da ProcessoDetalhesScreen mostrando a linha do tempo e documentos]`  
  *Fonte: Elaborado pelos autores (2026).*

* **Figura 4 – Tela 05 (Pendências, Anexo de Documentos e Confirmação de Envio)**  
  `[Inserir aqui os prints da PendenciasAcoesScreen antes e após o envio com sucesso]`  
  *Fonte: Elaborado pelos autores (2026).*

* **Figura 5 – Evidência de integração com o banco de dados Supabase (Tabelas e Storage)**  
  `[Inserir aqui os prints do painel do Supabase mostrando registros gravados em processos/pendencias/documentos e arquivos no bucket processos-documentos]`  
  *Fonte: Elaborado pelos autores (2026).*

* **Figura 6 – Execução de `flutter analyze`, `flutter test` e histórico no GitHub (`86685c9`)**  
  `[Inserir aqui o print do terminal com os 5 testes aprovados e da página de commits no GitHub]`  
  *Fonte: Elaborado pelos autores (2026).*

---

## 7 FUNCIONALIDADES QUE AINDA PRECISAM SER CONCLUÍDAS (ETAPA 3)

Embora as cinco telas principais do fluxo do cliente e o módulo de OCR já estejam implementados e integrados ao banco, permanecem previstas para conclusão na **Etapa 3**:

1. **Aba de Notificações integrada ao banco (`public.notificacoes`):** atualmente a aba **Notificações** em `MainShellScreen` exibe um painel provisório (`_TabPlaceholder`) e o card *"Notificações recentes"* na `HomeScreen` possui conteúdo estático; será implementado o repositório e a tela de notificações reais com marcação de leitura e alertas dinâmicos.
2. **Edição completa do Perfil do Cliente:** expandir a `ProfileScreen` para permitir consultar e atualizar os demais campos da tabela `profiles` (`nome_completo`, `cpf_cnpj` e `telefone`).
3. **Fluxo de visão da Consultoria (`consultor` / `admin`):** implementar ações específicas para a equipe técnica da consultoria validar documentos enviados em `em_analise_consultoria`, alterar o status do processo e registrar a emissão de licenças.
4. **Remoção/controle do modo demonstração e revisão final:** desativar ou restringir os dados de demonstração de fallback no ambiente de produção, revisar responsividade de todas as telas e executar bateria completa de testes ponta a ponta.
5. **Hospedagem e disponibilização online:** publicar a aplicação Web em ambiente de hospedagem na internet (ex.: Firebase Hosting, Vercel ou Netlify) com validação de acesso público via navegador, conforme previsto para a entrega final.

---

## 8 CONSIDERAÇÕES FINAIS

Na Etapa 2, o projeto **EcoGestão** evoluiu da estrutura inicial para uma aplicação funcional e aderente aos wireframes originais. As cinco telas do fluxo principal do cliente, a navegação reativa e por abas, a integração com o PostgreSQL e Storage do Supabase, o módulo de leitura documental via OCR com Google Gemini e os cinco testes automatizados aprovados comprovam a consolidação das funcionalidades centrais do sistema. As pendências remanescentes encontram-se claramente mapeadas para finalização, testes globais e publicação online na Etapa 3.

---

## REFERÊNCIAS

ASSOCIAÇÃO BRASILEIRA DE NORMAS TÉCNICAS. **ABNT NBR 6023**: Informação e documentação — Referências — Elaboração. Rio de Janeiro: ABNT, 2018.

ASSOCIAÇÃO BRASILEIRA DE NORMAS TÉCNICAS. **ABNT NBR 6024**: Informação e documentação — Numeração progressiva das seções de um documento — Apresentação. Rio de Janeiro: ABNT, 2012.

ASSOCIAÇÃO BRASILEIRA DE NORMAS TÉCNICAS. **ABNT NBR 6027**: Informação e documentação — Sumário — Apresentação. Rio de Janeiro: ABNT, 2012.

ASSOCIAÇÃO BRASILEIRA DE NORMAS TÉCNICAS. **ABNT NBR 14724**: Informação e documentação — Trabalhos acadêmicos — Apresentação. Rio de Janeiro: ABNT, 2011.

GOOGLE. **Flutter Documentation**. Disponível em: https://docs.flutter.dev/. Acesso em: 26 nov. 2026.

GOOGLE. **Gemini API Documentation**. Google AI for Developers. Disponível em: https://ai.google.dev/gemini-api/docs. Acesso em: 26 nov. 2026.

SUPABASE. **Supabase Documentation**: Auth, Database & Storage. Disponível em: https://supabase.com/docs. Acesso em: 26 nov. 2026.
