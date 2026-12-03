<!-- Documentação Técnica — Etapa 3 (Normas ABNT: NBR 14724, NBR 6023, NBR 6024 e NBR 6027) -->

<div align="center">

**INSTITUTO FEDERAL DE EDUCAÇÃO, CIÊNCIA E TECNOLOGIA DO TOCANTINS (IFTO)**  
**CURSO SUPERIOR DE TECNOLOGIA EM ANÁLISE E DESENVOLVIMENTO DE SISTEMAS**

<br><br><br>

**ANA CAROLINE DA SILVA SOARES**  
**[NOME COMPLETO DO(A) 2º INTEGRANTE]**

<br><br><br><br>

# ECOGESTÃO: PLATAFORMA DIGITAL PARA GESTÃO E ACOMPANHAMENTO DE PROCESSOS AMBIENTAIS
## Etapa 3: Finalização das funcionalidades, testes e disponibilização online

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
## Etapa 3: Finalização das funcionalidades, testes e disponibilização online

</div>

<br>

> Documentação técnica referente à Etapa 3 (Finalização e disponibilização do sistema), apresentada ao Prof. Vinícius Miranda Aires, como requisito final de avaliação no curso de Tecnologia em Análise e Desenvolvimento de Sistemas do Instituto Federal de Educação, Ciência e Tecnologia do Tocantins (IFTO).

<div align="center">

<br><br>

**[Cidade] – TO**  
**2026**

</div>

---

## SUMÁRIO

1. [INTRODUÇÃO](#1-introdução)  
2. [IDENTIFICAÇÃO DOS INTEGRANTES E SUAS CONTRIBUIÇÕES](#2-identificação-dos-integrantes-e-suas-contribuições)  
3. [LINKS DE ACESSO E CREDENCIAIS PARA AVALIAÇÃO](#3-links-de-acesso-e-credenciais-para-avaliação)  
4. [DESCRIÇÃO DAS FUNCIONALIDADES IMPLEMENTADAS](#4-descrição-das-funcionalidades-implementadas)  
   4.1 [Autenticação, Cadastro e Perfil do Usuário](#41-autenticação-cadastro-e-perfil-do-usuário)  
   4.2 [Painel Inicial (Home) e Indicadores de Status](#42-painel-inicial-home-e-indicadores-de-status)  
   4.3 [Listagem, Busca, Filtros e Cadastro Automatizado via OCR (Gemini)](#43-listagem-busca-filtros-e-cadastro-automatizado-via-ocr-gemini)  
   4.4 [Detalhes do Processo, Linha do Tempo e Documentos](#44-detalhes-do-processo-linha-do-tempo-e-documentos)  
   4.5 [Gestão de Pendências, Envio de Comprovações e Notificações](#45-gestão-de-pendências-envio-de-comprovações-e-notificações)  
5. [CONCLUSÃO DA INTEGRAÇÃO COM O BANCO DE DADOS](#5-conclusão-da-integração-com-o-banco-de-dados)  
6. [REVISÃO DE INTERFACES, NAVEGAÇÃO, TESTES E CORREÇÕES](#6-revisão-de-interfaces-navegação-testes-e-correções)  
7. [HOSPEDAGEM DA APLICAÇÃO E VERIFICAÇÃO DE ACESSO ONLINE](#7-hospedagem-da-aplicação-e-verificação-de-acesso-online)  
8. [PRINTS DAS PRINCIPAIS FUNCIONALIDADES](#8-prints-das-principais-funcionalidades)  
9. [CONSIDERAÇÕES FINAIS](#9-considerações-finais)  
[REFERÊNCIAS](#referências)

---

## 1 INTRODUÇÃO

O projeto **EcoGestão** consiste em uma plataforma digital voltada à gestão e ao acompanhamento transparente de processos de licenciamento ambiental junto a órgãos como **NATURATINS**, **IBAMA**, **SEDEMA** e **SEMAD**. Idealizado para atender produtores rurais, proprietários de empreendimentos e clientes de consultorias ambientais, o sistema centraliza informações cadastrais, histórico de movimentações, documentos anexados, solicitações de complementação (pendências) e leitura automatizada de documentos via Inteligência Artificial.

Na **Etapa 1**, foram definidos os requisitos, a identidade visual, o modelo relacional no Supabase e a arquitetura inicial. Na **Etapa 2**, implementaram-se as cinco telas centrais do fluxo do cliente, a integração com o banco de dados PostgreSQL, o armazenamento de arquivos no Supabase Storage e o módulo de leitura OCR com a API do Google Gemini.

Nesta **Etapa 3 — Finalização e disponibilização do sistema**, consolidam-se todas as funcionalidades previstas, concluem-se os ajustes de integração com o banco de dados, realizam-se a revisão completa de interfaces, navegação, testes funcionais e correções de erros, culminando na publicação da aplicação na internet (versão Web hospedada em servidor VPS) com disponibilização de link público e credenciais para avaliação docente.

---

## 2 IDENTIFICAÇÃO DOS INTEGRANTES E SUAS CONTRIBUIÇÕES

O desenvolvimento do sistema **EcoGestão** foi realizado em dupla, com divisão colaborativa entre design de interface, modelagem de dados, implementação em Flutter, integração com inteligência artificial, testes e publicação. A Tabela 1 apresenta a identificação dos integrantes e suas respectivas contribuições ao longo do projeto.

**Tabela 1 – Identificação dos integrantes e contribuições no projeto**

| Integrante | Papel Principal | Contribuições Realizadas |
| :--- | :--- | :--- |
| **Ana Caroline da Silva Soares** | Design de Interface (IHC), Prototipação e Desenvolvimento | Concepção da proposta de negócio e identidade visual; elaboração dos wireframes das 5 telas no Figma (`Trab. IHC 5 Telas1.pdf`); implementação e revisão de interfaces no Flutter; organização do repositório no GitHub; elaboração das documentações técnicas e validação de fluxos de navegação. |
| **[Nome Completo do(a) 2º Integrante]** | Arquitetura, Banco de Dados, Integração e Deploy | Estruturação do banco de dados no Supabase (`supabase_schema.sql` e `supabase_rls_e_storage.sql`); configuração de autenticação e políticas RLS; implementação dos repositórios e do pipeline OCR com Google Gemini (`GeminiOcrService` e `OcrPipelineService`); execução de testes e hospedagem da aplicação na VPS. |

> **Observação para revisão da dupla:** ajustem na Tabela 1 as atividades específicas realizadas por cada integrante nesta entrega final antes da conversão/envio ao professor.

Fonte: Elaborado pelos autores (2026).

---

## 3 LINKS DE ACESSO E CREDENCIAIS PARA AVALIAÇÃO

Para possibilitar a inspeção do código-fonte e a realização de testes práticos diretamente pela internet, disponibilizam-se abaixo os endereços oficiais e as credenciais de acesso do ambiente publicado:

* **Link de acesso ao sistema online (Flutter Web):** `[Inserir URL pública após deploy na VPS, ex.: https://ecogestao.seudominio.com.br]`
* **Link do repositório do código-fonte (GitHub):** `https://github.com/anacaroli25/eco_gestao`
* **Link dos wireframes originais (Figma):** `https://www.figma.com/design/DsWIHIG9aQ89z6P6BrMbOL/Sem-t%C3%ADtulo?node-id=0-1&m=dev&t=NX04Sq0jwUGhJudB-1`

**Tabela 2 – Credenciais de acesso para avaliação do sistema**

| Perfil de Acesso | E-mail | Senha | Finalidade para Teste |
| :--- | :--- | :--- | :--- |
| **Cliente (Padrão)** | `[Inserir e-mail de teste no Supabase]` | `[Inserir senha de teste]` | Consultar processos pré-cadastrados, visualizar detalhes/timeline, testar o módulo de OCR e enviar comprovantes de pendências. |

> **Nota:** além da conta de avaliação acima, o sistema permite o cadastro livre de novos usuários na própria tela inicial (*"Criar minha conta"*).

---

## 4 DESCRIÇÃO DAS FUNCIONALIDADES IMPLEMENTADAS

A aplicação foi construída em **Flutter**, seguindo a identidade visual definida no estudo de Interação Humano-Computador (cores institucionais `#176B3A`, `#57A66C`, `#E8F3EA` e `#F5F7F5`; tipografias **Poppins** e **Inter**) e organizada de forma modular em camadas de interface, modelos e repositórios.

### 4.1 Autenticação, Cadastro e Perfil do Usuário
* **Login e Cadastro (`LoginScreen` / `AuthService`):** autenticação segura via **Supabase Auth** com e-mail e senha, validação de campos obrigatórios, exigência mínima de 6 caracteres para senha, opção de exibição/ocultação da senha e recuperação de acesso por e-mail (*"Esqueci minha senha"*).
* **Sincronização Automática de Perfil:** ao criar conta ou autenticar, o método `ensureProfile` e o gatilho de banco garantem a existência do registro correspondente na tabela `public.profiles`.
* **Gerenciamento de Perfil (`ProfileScreen`):** exibição dos dados do usuário autenticado, atualização de informações cadastrais (`nome_completo`, `cpf_cnpj`, `telefone`) e encerramento seguro de sessão com diálogo de confirmação.

### 4.2 Painel Inicial (Home) e Indicadores de Status
* **Resumo Executivo (`HomeScreen`):** saudação personalizada com o primeiro nome do usuário e grade com quatro cards de contagem em tempo real: *Em andamento*, *Em análise*, *Com pendências* e *Licenças emitidas*.
* **Acompanhamento Rápido:** exibição dos processos mais recentes com acesso direto aos detalhes e atalho *"Ver todos os processos"* para a listagem completa.
* **Alertas Recentes:** bloco de notificações recentes mantendo o usuário informado sobre solicitações documentais e movimentações.

### 4.3 Listagem, Busca, Filtros e Cadastro Automatizado via OCR (Gemini)
* **Listagem Padronizada (`ProcessosListScreen` / `ProcessoCard`):** apresentação uniforme de empreendimento, número de protocolo, órgão ambiental, tipo de licença e badge colorida de status.
* **Busca e Filtros Combinados:** pesquisa textual instantânea (por empreendimento, protocolo ou órgão) combinada com filtros por órgão ambiental e por status do processo.
* **Cadastro Inteligente por OCR (`NovoProcessoOcrScreen` / `GeminiOcrService` / `OcrPipelineService`):** ao acionar *"+ Adicionar processo"*, o usuário pode selecionar um documento em **PDF** ou **imagem (JPG/PNG)**; o módulo envia o arquivo à API multimodal do **Google Gemini** (`gemini-3.5-flash-lite` com fallback para `gemini-3-flash-preview`), extrai automaticamente protocolo, empreendimento, órgão, tipo de licença, status sugerido, resumo e lista de pendências em formato JSON estruturado, permitindo revisão manual antes da gravação definitiva no banco.

### 4.4 Detalhes do Processo, Linha do Tempo e Documentos
* **Divulgação Progressiva (`ProcessoDetalhesScreen` / `ProcessoDetalhesRepository`):** exibição completa dos dados do processo selecionado, evitando sobrecarga visual nas telas anteriores.
* **Histórico de Movimentações:** linha do tempo cronológica extraída de `historico_movimentacoes`, diferenciando visualmente etapas concluídas, em andamento e aguardando execução.
* **Documentos Anexados:** listagem dos arquivos armazenados no bucket privado `processos-documentos` com geração de URL temporária assinada (`createSignedUrl`) para visualização e download seguro.

### 4.5 Gestão de Pendências, Envio de Comprovações e Notificações
* **Resolução de Pendências (`PendenciasAcoesScreen` / `PendenciasRepository`):** listagem das exigências solicitadas pelo órgão ambiental, seleção de um ou mais itens, validação de formato (PDF, JPG ou PNG) e tamanho máximo de **10 MB** por arquivo, campo de observações opcionais e envio para conferência da consultoria.
* **Feedback Imediato e Retorno Seguro:** após o envio, o sistema registra o documento no Storage e no banco, atualiza o status da pendência para `em_analise_consultoria`, insere evento na linha do tempo e exibe a tela de confirmação *"Documentos enviados com sucesso!"* com opção de retorno direto ao painel principal.
* **Notificações (`public.notificacoes`):** centralização dos avisos de atualização processual e pendências vinculadas à conta do usuário.

---

## 5 CONCLUSÃO DA INTEGRAÇÃO COM O BANCO DE DADOS

A persistência e a segurança dos dados são gerenciadas integralmente pelo **Supabase** (PostgreSQL + Auth + Storage), com esquema relacional estruturado nos scripts `supabase_schema.sql` e `supabase_rls_e_storage.sql`. A Tabela 3 resume o mapeamento completo entre as tabelas/buckets e as operações da aplicação.

**Tabela 3 – Consolidação da integração entre aplicação Flutter e Supabase**

| Recurso no Supabase | Tipo | Papel no Sistema | Políticas e Regras Aplicadas |
| :--- | :--- | :--- | :--- |
| `auth.users` | Autenticação | Controle de acesso e sessões | Login por e-mail/senha, recuperação de senha e sessão reativa via `_AuthGate`. |
| `public.profiles` | Tabela | Dados cadastrais do cliente/consultor | RLS restrito ao próprio `auth.uid()` e trigger automática pós-cadastro. |
| `public.orgaos_ambientais` | Tabela | Catálogo de órgãos (NATURATINS, IBAMA, SEDEMA, SEMAD) | Leitura para preenchimento de filtros e associação automática via OCR. |
| `public.processos` | Tabela | Cadastro principal dos processos ambientais | RLS garantindo isolamento por `user_id` (e acesso de leitura/gestão para consultores). |
| `public.documentos` | Tabela | Metadados dos arquivos e resultado JSON do OCR | Registro de `storage_path`, `ocr_status` e `ocr_dados_extraidos` (`jsonb`). |
| `public.pendencias` | Tabela | Exigências documentais e status de resolução | Vínculo com `documento_resposta_id` e atualização para `em_analise_consultoria`. |
| `public.historico_movimentacoes` | Tabela | Linha do tempo de eventos do processo | Inserção automática no cadastro via OCR e no envio de pendências. |
| `public.notificacoes` | Tabela | Alertas de movimentação ao usuário | Consulta e marcação de leitura por `user_id`. |
| `processos-documentos` | Storage Bucket | Armazenamento privado de PDFs e imagens | Acesso autenticado com geração de links assinados temporários (`createSignedUrl`). |

Fonte: Elaborado pelos autores (2026).

---

## 6 REVISÃO DE INTERFACES, NAVEGAÇÃO, TESTES E CORREÇÕES

Na preparação para a entrega final, foram conduzidas revisões visuais, testes automatizados e validações manuais ponta a ponta:

* **Revisão de Interfaces e Navegação:**
  * Verificação da consistência entre as 5 telas principais e o menu inferior (`MainShellScreen` com `IndexedStack`), garantindo atualização automática dos contadores da Home e da lista de processos via callbacks (`_refreshTick`) após novos cadastros ou envios de pendências.
  * Ajustes de responsividade e compatibilidade para execução em navegadores Web (desktop e dispositivos móveis), preservando espaçamentos, legibilidade e prevenção de erros em formulários.
* **Testes Automatizados e Análise Estática:**
  * Execução de `flutter analyze` para garantia de ausência de erros e alertas estáticos no código Dart.
  * Execução da suíte `flutter test` (`test/widget_test.dart`), validando fluxo de Login/Cadastro, validação de campos obrigatórios, navegação entre as 4 abas do menu inferior, renderização de detalhes/linha do tempo e bloqueio de envio de pendência sem anexo.
* **Principais Correções Realizadas na Etapa Final:**
  * Sincronização e ajuste das políticas de **Row Level Security (RLS)** e de permissões do bucket privado `processos-documentos` para permitir inserção, leitura e atualização consistentes pelo usuário autenticado.
  * Tratamento de respostas multimodais da API do Gemini (extração segura de JSON com fallback de modelo e preenchimento editável em caso de campos ausentes no documento).
  * `[Adicionar aqui eventuais correções pontuais realizadas após os testes finais na versão Web/VPS]`.

---

## 7 HOSPEDAGEM DA APLICAÇÃO E VERIFICAÇÃO DE ACESSO ONLINE

Para disponibilizar o sistema pela internet sem exigir instalação de aplicativo pelo avaliador, optou-se pela compilação da aplicação para **Flutter Web** (`flutter build web --release`) e hospedagem em servidor **VPS na Hostinger**.

### 7.1 Arquitetura de Publicação
1. **Geração do Build de Produção:** compilação dos arquivos estáticos (`HTML`, `JavaScript`, `CSS` e `assets`) para o diretório `build/web/`.
2. **Servidor Web (Nginx na VPS Hostinger):** configuração de bloco de servidor apontando para o diretório publicado, com diretiva `try_files $uri $uri/ /index.html;` para suportar corretamente a navegação SPA (Single Page Application).
3. **Certificado SSL (HTTPS):** habilitação de HTTPS via Let's Encrypt/Certbot no domínio configurado, assegurando tráfego criptografado entre o navegador do usuário, a VPS, o Supabase e a API do Gemini.
4. **Configuração de URLs no Supabase:** registro da URL pública da aplicação em *Authentication → URL Configuration* (*Site URL* e *Redirect URLs*) no painel do Supabase.

### 7.2 Verificação de Acesso pela Internet
Após a publicação na VPS, realizaram-se testes de acesso externo em navegadores distintos (desktop e mobile), validando:
* `[ ]` Carregamento completo da aplicação pelo link público HTTPS;
* `[ ]` Autenticação com as credenciais de avaliação e manutenção de sessão;
* `[ ]` Consulta de processos, filtros, visualização de detalhes e download de documentos;
* `[ ]` Upload de arquivo via navegador, leitura OCR com Gemini e envio de pendências com persistência confirmada no Supabase.

> **Nota para revisão:** após finalizar o deploy na VPS Hostinger e testar o link público, marquem os itens acima como `[x]` e registrem eventuais observações do teste externo.

---

## 8 PRINTS DAS PRINCIPAIS FUNCIONALIDADES

Abaixo estão reservados os espaços para inserção das capturas de tela da aplicação em execução no ambiente online publicado:

* **Figura 1 – Tela 01 (Login e Cadastro) acessada pelo navegador via link online**  
  `[Inserir print da Tela 01 rodando na URL pública da VPS]`  
  *Fonte: Elaborado pelos autores (2026).*

* **Figura 2 – Tela 02 (Painel Inicial / Home) com contadores e processos recentes**  
  `[Inserir print da Tela 02 com os indicadores de status carregados do banco]`  
  *Fonte: Elaborado pelos autores (2026).*

* **Figura 3 – Tela 03 (Listagem de Processos com busca e filtros) e Cadastro via OCR Gemini**  
  `[Inserir prints da Tela 03 e da tela NovoProcessoOcrScreen com dados extraídos do documento]`  
  *Fonte: Elaborado pelos autores (2026).*

* **Figura 4 – Tela 04 (Detalhes do Processo, Timeline de Movimentações e Documentos)**  
  `[Inserir print da Tela 04 exibindo histórico e documentos anexados]`  
  *Fonte: Elaborado pelos autores (2026).*

* **Figura 5 – Tela 05 (Pendências, Envio de Comprovações e Tela de Confirmação)**  
  `[Inserir prints da Tela 05 antes e após o envio com sucesso]`  
  *Fonte: Elaborado pelos autores (2026).*

* **Figura 6 – Aba de Notificações e Tela de Perfil do Usuário**  
  `[Inserir prints das telas de Notificações e Perfil]`  
  *Fonte: Elaborado pelos autores (2026).*

* **Figura 7 – Evidência do banco de dados Supabase e do acesso público na VPS Hostinger**  
  `[Inserir print do painel do Supabase / barra de endereço HTTPS da VPS em funcionamento]`  
  *Fonte: Elaborado pelos autores (2026).*

---

## 9 CONSIDERAÇÕES FINAIS

Com a conclusão da **Etapa 3**, o sistema **EcoGestão** consolida todas as funcionalidades planejadas desde a concepção em IHC até a entrega em produção. A integração entre **Flutter**, **Supabase** (Auth, PostgreSQL e Storage) e **Google Gemini API** (OCR multimodal) resultou em uma solução funcional, responsiva e acessível pela internet, atendendo ao objetivo de centralizar e simplificar o acompanhamento de processos de licenciamento ambiental para clientes e consultorias.

---

## REFERÊNCIAS

ASSOCIAÇÃO BRASILEIRA DE NORMAS TÉCNICAS. **ABNT NBR 6023**: Informação e documentação — Referências — Elaboração. Rio de Janeiro: ABNT, 2018.

ASSOCIAÇÃO BRASILEIRA DE NORMAS TÉCNICAS. **ABNT NBR 6024**: Informação e documentação — Numeração progressiva das seções de um documento — Apresentação. Rio de Janeiro: ABNT, 2012.

ASSOCIAÇÃO BRASILEIRA DE NORMAS TÉCNICAS. **ABNT NBR 6027**: Informação e documentação — Sumário — Apresentação. Rio de Janeiro: ABNT, 2012.

ASSOCIAÇÃO BRASILEIRA DE NORMAS TÉCNICAS. **ABNT NBR 14724**: Informação e documentação — Trabalhos acadêmicos — Apresentação. Rio de Janeiro: ABNT, 2011.

GOOGLE. **Flutter Documentation**: Web deployment & build release. Disponível em: https://docs.flutter.dev/deployment/web. Acesso em: 3 dez. 2026.

GOOGLE. **Gemini API Documentation**. Google AI for Developers. Disponível em: https://ai.google.dev/gemini-api/docs. Acesso em: 3 dez. 2026.

SUPABASE. **Supabase Documentation**: Auth, Database, Storage & RLS. Disponível em: https://supabase.com/docs. Acesso em: 3 dez. 2026.
