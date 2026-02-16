# LedgerPro — Requisitos do Sistema (Fintech)  
**Plataformas:** Android + iOS  
**Backend:** Firebase (Auth, Firestore, Cloud Functions, Storage)  
**Arquitetura (app):** MVVM + Camadas (UI / Domain / Data) + DI (provider) + Navegação (go_router)  
**Objetivo:** Aplicação fintech “ponta a ponta” com alto padrão de qualidade, confiabilidade e testabilidade.

> Este documento é a referência única de requisitos e “definition of done” do projeto.  
> Ele não é um plano de implementação; é o contrato do que o sistema deve fazer e garantir.

---

## 1) Visão geral do produto

### 1.1 Problema que resolve
Permitir que o usuário registre, organize e analise sua vida financeira com:
- **Lançamentos confiáveis e auditáveis** (ledger imutável).
- **Saldos consistentes** (derivados do ledger, não editados diretamente).
- **Orçamentos e metas** (budgeting).
- **Importação e conciliação** de extratos (CSV).
- **Anexos** (comprovantes).
- **Segurança forte** (auth + regras + validação server-side).

### 1.2 Princípios do produto
- **Auditabilidade**: alterações críticas devem ser rastreáveis.
- **Consistência**: saldo e agregações não podem ser “corrompidos” por offline/concorrência.
- **Resiliência**: app deve se comportar bem em rede ruim/offline.
- **Qualidade**: cobertura de testes por camada e regras de segurança testadas.

---

## 2) Escopo por módulos (funcional)

### 2.1 Autenticação e sessão (Auth)
**RF-AUTH-01 — Login**
- Usuário deve autenticar via e-mail e senha (Firebase Auth).
- Erros devem ser exibidos de forma clara (ex.: credenciais inválidas, usuário não encontrado, rede).

**RF-AUTH-02 — Logout**
- Usuário deve encerrar a sessão.
- App deve redirecionar para a tela de login.

**RF-AUTH-03 — Criação de conta (signup)**
- Usuário deve criar conta com e-mail e senha.
- Deve existir validação de senha mínima (UI) e tratamento de erro.

**RF-AUTH-04 — Recuperação de senha**
- Usuário solicita e-mail de recuperação.

**RF-AUTH-05 — Sessão reativa**
- App deve reagir automaticamente a mudanças no estado de autenticação (ex.: token expirado, logout em outro dispositivo).

**RF-AUTH-06 — Proteção de rotas**
- Rotas internas exigem sessão autenticada.
- Tela de “splash/checking” deve existir para lidar com inicialização/estado.

---

### 2.2 Perfil do usuário
**RF-PROFILE-01 — Perfil**
- Guardar dados do usuário (ex.: nome, moeda padrão, preferências).
- Alterações devem ser persistidas e refletidas na UI.

**RF-PROFILE-02 — Preferências**
- Moeda padrão, fuso/locale, formato de data e configurações de privacidade.

---

### 2.3 Contas financeiras (Accounts)
**RF-ACC-01 — CRUD de contas**
- Criar conta (ex.: Carteira, Banco, Cartão).
- Listar contas.
- Editar metadados (nome, ícone, cor, tipo).
- Arquivar conta (soft delete) para manter histórico.

**RF-ACC-02 — Tipos**
- Suportar ao menos: `cash`, `bank`, `credit_card`.

**RF-ACC-03 — Permissões**
- Usuário só acessa as próprias contas.

---

### 2.4 Ledger imutável (Lançamentos)
**Conceito central:** lançamentos são **imutáveis** (append-only).  
Não “edita” lançamento crítico; usa **estorno/ajuste**.

**RF-LEDGER-01 — Criar lançamento**
- Criar `LedgerEntry` com:
  - `accountId`
  - `type` (income/expense/transfer)
  - `amount` (Money)
  - `date` (timestamp)
  - `categoryId` (opcional)
  - `description` (opcional)
  - `receipt` (opcional)
  - `idempotencyKey` (obrigatório em operações críticas)
- Deve validar:
  - valor > 0
  - moeda consistente
  - campos obrigatórios presentes
- Deve retornar sucesso/erro via `Result`.

**RF-LEDGER-02 — Listar lançamentos**
- Listar por conta e/ou período.
- Suportar paginação (infinita ou por páginas).
- Suportar filtros: período, tipo, categoria, texto.

**RF-LEDGER-03 — Detalhe do lançamento**
- Tela de detalhe com todos os campos e ações permitidas.

**RF-LEDGER-04 — Estorno/ajuste**
- Para “corrigir” um lançamento, criar um novo lançamento de ajuste (reversão parcial/total).
- Deve manter referência ao lançamento original (link).

**RF-LEDGER-05 — Audit trail**
- Registros importantes devem gerar evento de auditoria (criação de lançamento, upload, import, match).

---

### 2.5 Saldos e agregações (Balances / Summaries)
**Princípio:** saldo é **derivado** do ledger.

**RF-BAL-01 — Saldo por conta**
- Exibir saldo atual por conta.
- Saldo não pode ser editado diretamente pelo cliente.

**RF-BAL-02 — Atualização consistente**
- Ao criar lançamento, saldo deve ser atualizado automaticamente no backend (Cloud Function).
- Em caso de falha, UI deve exibir erro e não “confirmar” saldo.

**RF-BAL-03 — Resumo mensal**
- Exibir total de receitas/despesas por mês.
- Possível materialização via collection `monthly_summaries` (server-side).

---

### 2.6 Categorias e centros de custo
**RF-CAT-01 — Categorias**
- CRUD de categorias (nome, tipo, ícone).
- Categorias podem ser associadas a lançamentos.

**RF-CAT-02 — Centros de custo (opcional no MVP, recomendado)**
- Permite segmentar gastos por “projetos/áreas”.

---

### 2.7 Orçamentos e metas (Budgets)
**RF-BUD-01 — Criar orçamento mensal**
- Definir orçamento por categoria (ou global).
- Definir metas (ex.: economizar X).

**RF-BUD-02 — Dashboard de orçamento**
- Exibir:
  - gasto atual vs orçamento
  - % atingido
  - alertas (ex.: >80%, >100%)
- Deve considerar período e timezone.

**RF-BUD-03 — Regras de cálculo**
- Cálculos devem ser feitos no domínio (testáveis).
- Agregações pesadas podem ser materializadas server-side.

---

### 2.8 Comprovantes (Storage)
**RF-REC-01 — Upload**
- Upload de imagem/PDF do recibo.
- Mostrar progresso (UI).
- Tratamento de falhas e retry.

**RF-REC-02 — Vincular ao lançamento**
- Após upload, armazenar referência no `LedgerEntry` (URL/path + metadados).

**RF-REC-03 — Visualização**
- Visualizar comprovante no detalhe do lançamento.

---

### 2.9 Importação CSV + Conciliação
**RF-IMP-01 — Upload de extrato**
- Usuário faz upload de CSV (layout definido).
- Sistema cria um registro de import (`imports/{importId}`) com status.

**RF-IMP-02 — Pipeline assíncrono**
- Status possíveis: `queued`, `processing`, `done`, `error`.
- Processamento ocorre server-side (Cloud Function), populando `import_rows`.

**RF-IMP-03 — Tela de importações**
- Listar importações, status e detalhes de erros.

**RF-RECNC-01 — Conciliação**
- Tela para revisar linhas importadas e realizar ações:
  - `match` com lançamento existente
  - `create` lançamento a partir da linha
  - `ignore` (descartar)
- Regra de matching mínima:
  - por data (janela configurável) + valor + similaridade simples de descrição.

**RF-RECNC-02 — Exceções**
- Linhas sem match entram em “exceções” para revisão.
- Ações devem registrar audit trail.

---

### 2.10 Administração e RBAC (papéis)
**RF-RBAC-01 — Roles**
- Ao menos: `user` e `admin`.
- Admin pode acessar telas de inspeção/diagnóstico (escopo limitado ao próprio usuário, a menos que haja multi-tenant real).

**RF-RBAC-02 — Rotas protegidas**
- Rotas de admin só acessíveis para `admin`.

---

## 3) Requisitos não-funcionais (NFR)

### 3.1 Segurança
**NFR-SEC-01 — Ownership**
- Firestore Rules devem garantir que usuário só lê/escreve dados sob seu `uid`.

**NFR-SEC-02 — Schema validation**
- Rules devem validar estrutura mínima (campos obrigatórios, tipos, ranges simples).

**NFR-SEC-03 — Operações críticas via Functions**
- Criação de lançamento e atualização de saldo devem ocorrer via Callable Functions (server-side validation).

**NFR-SEC-04 — App Check (recomendado)**
- Habilitar App Check para reduzir abuso de recursos.

**NFR-SEC-05 — Proteção de Storage**
- Regras do Storage devem restringir leitura/escrita por usuário e por tipo de arquivo.

---

### 3.2 Confiabilidade e consistência
**NFR-REL-01 — Idempotência**
- Operações críticas devem aceitar `idempotencyKey` para evitar duplicidade em retries/offline.

**NFR-REL-02 — Tratamento de falhas**
- Falhas de rede devem ser tratadas com mensagens úteis e estados consistentes.

**NFR-REL-03 — Sem “saldo manual”**
- UI nunca altera saldo diretamente; saldo é derivado.

---

### 3.3 Performance e escala
**NFR-PERF-01 — Paginação**
- Listas de lançamentos devem ser paginadas.
- Evitar consultas que leem “tudo”.

**NFR-PERF-02 — Cache local**
- Aproveitar cache offline do Firestore; definir estratégia de “stale-while-revalidate” quando aplicável.

**NFR-PERF-03 — Agregações**
- Agregações custosas devem ser materializadas (balances/summaries) por Function.

---

### 3.4 UX e acessibilidade
**NFR-UX-01 — Estados explícitos**
- Telas devem ter estados: loading, empty, data, error.

**NFR-UX-02 — Feedback imediato**
- Ações críticas devem indicar progresso (Command running) e resultado.

**NFR-UX-03 — Acessibilidade mínima**
- Labels, contraste razoável, suporte a fontes maiores (no mínimo sem quebrar layout).

---

### 3.5 Observabilidade
**NFR-OBS-01 — Logging**
- Logs estruturados para ações críticas (client e functions).
- Incluir correlation id por operação quando possível.

**NFR-OBS-02 — Crash reporting (recomendado)**
- Integrar ferramenta (ex.: Crashlytics) para capturar crashes (opcional, mas ideal).

---

### 3.6 Testabilidade e qualidade
**NFR-TEST-01 — Testes por camada**
- Unit tests:
  - domain (regras, Money, Budget calc)
  - repositories (mapeamento e fluxos)
  - viewmodels (estados e commands)
- Widget tests:
  - telas principais + comportamento de navegação
- Segurança:
  - testes de Firestore Rules no Emulator Suite (casos permitidos e negados).

**NFR-TEST-02 — Determinismo**
- Funções de cálculo devem ser determinísticas e puras no domínio.

---

## 4) Requisitos arquiteturais (contratos e padrões)

### 4.1 Camadas e responsabilidades
**UI Layer**
- `View` (widgets): renderização + eventos, lógica mínima de layout.
- `ViewModel`: UI state + ações; não acessa Firebase diretamente.

**Domain Layer**
- Modelos e regras de negócio (sem imports de Firebase).
- Use cases quando regras ficarem complexas/reutilizadas.

**Data Layer**
- `Services`: IO puro (FirebaseAuth, Firestore, Functions, Storage).
- `Repositories`: SSOT; coordena dados e expõe interface para UI/Domain.

### 4.2 UDF e SSOT
- UDF: UI envia eventos → VM/UseCase → Repository → atualiza streams → UI renderiza.
- SSOT: cada tipo de dado tem um repository dono (ex.: `LedgerRepository`).

### 4.3 Tratamento de erro
- Todas as operações async retornam `Result<T>`.
- UI não usa try/catch para fluxo normal; ela interpreta `Result` e `Command`.

### 4.4 Commands
- Toda ação de usuário com side effect usa `Command` (login, criar lançamento, upload, importar, match).

### 4.5 DI e composição
- `provider` no topo (composition root).
- Instâncias de services/repos criadas via `Provider`.
- ViewModels criados por feature/rota, injetando repos.

### 4.6 Navegação
- `go_router` com guards (auth + role).
- Redirect síncrono; usar “checking/splash” para estados iniciais.

---

## 5) Modelo de domínio (mínimo)

### 5.1 Money
- Campos: `currencyCode`, `minorUnits` (ex.: centavos)
- Regras:
  - evitar double para valores monetários
  - operações seguras (add/subtract) e validação

### 5.2 Account
- `id`, `name`, `type`, `currency`, `archived`

### 5.3 LedgerEntry (imutável)
- `id`, `accountId`, `type`, `money`, `date`, `categoryId?`, `description?`, `receiptRef?`, `createdAt`, `originalEntryId?` (para estorno/ajuste), `idempotencyKey`

### 5.4 Budget
- `month`, `categoryId?`, `limitMoney`, `alertThresholds`

### 5.5 Import
- `id`, `status`, `uploadedAt`, `processedAt?`, `error?`, `fileRef`
- `ImportRow`: `date`, `amount`, `description`, `status` (unmatched/matched/ignored), `matchedEntryId?`

---

## 6) Firestore (proposta de collections)
> Estrutura por usuário (tenant = uid).

- `users/{uid}` (profile, settings)
- `users/{uid}/accounts/{accountId}`
- `users/{uid}/ledger_entries/{entryId}`
- `users/{uid}/balances/{accountId}` (materializado)
- `users/{uid}/monthly_summaries/{yyyyMM}` (materializado)
- `users/{uid}/categories/{categoryId}`
- `users/{uid}/budgets/{budgetId}`
- `users/{uid}/imports/{importId}`
- `users/{uid}/imports/{importId}/rows/{rowId}`
- `users/{uid}/audit_events/{eventId}`

---

## 7) Cloud Functions (mínimo necessário)

**FN-01 — createLedgerEntry (callable)**
- Input: dados do lançamento + idempotencyKey
- Valida: schema, regras de domínio básicas, ownership
- Writes:
  - cria `ledger_entries/{entryId}`
  - atualiza `balances/{accountId}`
  - atualiza `monthly_summaries/{yyyyMM}`
  - grava `audit_events`

**FN-02 — processImportCsv (trigger ou callable)**
- Ao criar import/arquivo finalizado:
  - lê CSV
  - cria rows
  - marca status e erros
  - grava audit event

**FN-03 — attachReceiptToEntry (opcional)**
- Valida que receipt pertence ao usuário e vincula ao lançamento.

---

## 8) Storage (comprovantes / import CSV)
- Pastas por usuário:
  - `users/{uid}/receipts/{entryId}/{fileName}`
  - `users/{uid}/imports/{importId}/{fileName}`

Requisitos:
- Restringir leitura/escrita por uid.
- Limitar tipo/tamanho de arquivo (rules e validação no client).

---

## 9) Offline, sync e resiliência
- Firestore oferece cache offline.
- Requisitos do app:
  - Mostrar dados cacheados quando offline.
  - Ações críticas devem lidar com retry e idempotência.
  - UI deve indicar “pendente de sincronização” quando apropriado (ex.: status local do command).

---

## 10) Testes e critérios de aceite por fase

### Fase 0 (Skeleton)
- [ ] Firebase inicializa sem erros
- [ ] DI configurado (services/repos/vms)
- [ ] Router com splash + guard
- [ ] Telas base (splash/login/home)

### Fase 1 (Auth)
- [ ] login/logout/signup/reset
- [ ] redirect correto para cada estado
- [ ] unit test VM (session) + widget test redirect

### Fase 2–3 (Ledger + saldo consistente)
- [ ] criar lançamento via function
- [ ] saldo e resumo atualizam
- [ ] idempotencyKey evita duplicidade
- [ ] testes domain + repo + VM

### Fase 4 (Receipts)
- [ ] upload com progresso
- [ ] vincular e visualizar

### Fase 5 (Budgets)
- [ ] regras de cálculo testadas
- [ ] dashboard mensal

### Fase 6 (Import/Conciliação)
- [ ] pipeline assíncrono completo
- [ ] reconciliação com ações e auditoria

### Fase 7 (Rules/Emulator/RBAC)
- [ ] rules restringem ownership
- [ ] testes de rules (permit/deny)
- [ ] rotas admin protegidas

### Fase 8 (Resiliência/Observabilidade)
- [ ] comportamento offline aceitável
- [ ] erros padronizados
- [ ] logs/captura de crash (se habilitado)

---

## 11) Fora de escopo (por enquanto)
- Integração com bancos/OFX nativo
- Pagamentos reais, PIX, cartões
- KYC/AML
- Multi-tenant corporativo (várias contas sob uma empresa)
- Notificações push avançadas

---

## 12) Glossário rápido
- **SSOT:** Single Source of Truth (fonte única de verdade)
- **UDF:** Unidirectional Data Flow (fluxo unidirecional de dados)
- **Ledger:** registro de lançamentos (imutável)
- **Materialização:** armazenar agregações (saldo/resumo) derivadas do ledger
- **Idempotência:** repetir a mesma requisição não duplica o efeito
