# Microsoft Entra ID Sign-ins by HTTP (template Zabbix)

Monitora tentativas de acesso (sign-ins) ao Microsoft Entra ID via Microsoft Graph API, classificando cada
tentativa em **login bem-sucedido**, **tentativa bloqueada por Conditional Access** (ex.: bloqueio
geográfico) e **falha de logon** (senha/MFA incorretos). Descobre automaticamente (LLD) os países de
origem diferentes do país configurado como confiável, com contadores e alertas por país.

## Pré-requisitos

- **Licenciamento**: é necessária pelo menos uma licença Microsoft Entra ID P1 (ou P2) no tenant para
  consultar sign-in logs via Microsoft Graph API. Sem isso, o item mestre recebe erro de licença
  insuficiente. Ver [licenciamento do Entra ID](https://learn.microsoft.com/entra/identity/monitoring-health/reference-reports-data-retention).
  Importante: mesmo com P1 no tenant, **apenas usuários com licença que inclua Entra ID P1/P2** (ex.:
  Microsoft 365 Business Premium) são de fato cobertos por políticas de Conditional Access. Usuários com
  planos sem P1 (ex.: Business Standard) não são bloqueados pela política, mesmo que ela esteja ativa.
- Um aplicativo registrado no Microsoft Entra ID (App registration) com:
  - Permissões de aplicativo (Application permissions) no Microsoft Graph: `AuditLog.Read.All` e
    `Directory.Read.All`.
  - Consentimento de administrador concedido.
  - Um client secret gerado.
- Zabbix server/proxy com saída HTTPS liberada para `login.microsoftonline.com` e `graph.microsoft.com`.

## Instalação

1. Importe `entra_id_signins.yaml` em **Data collection > Templates > Import**.
2. Vincule o template a um host.
3. Preencha as macros **no host** (não no template, para não expor Tenant ID/Client ID em exports futuros):
   - `{$MS365.TENANT.ID}`
   - `{$MS365.APP.ID}`
   - `{$MS365.PASSWORD}` (secret text — nunca é exportado em texto plano)
4. Ajuste conforme necessário: `{$SIGNIN.HOME.COUNTRY}`, `{$SIGNIN.LOOKBACK.MINUTES}`,
   `{$SIGNIN.FAILED.THRESHOLD}`, `{$SIGNIN.TIMEZONE.OFFSET}`, `{$SIGNIN.ALLOWED.DOMAINS}`.
5. Confira em *Monitoring > Latest data*: o item `signin.get` deve retornar um JSON preenchido e
   `signin.collector.error` deve estar vazio.

## Itens principais

| Item | Descrição |
|---|---|
| `signin.get` | Item mestre (Script) — autentica e consulta `/auditLogs/signIns`. |
| `signin.collector.error` | Mensagem de erro do coletor, se houver. |
| `signin.total` / `signin.success` / `signin.blocked` / `signin.failed_auth` | Contadores agregados da janela de coleta. |
| `signin.success.non_home` | Logins bem-sucedidos fora do país confiável. |
| `signin.events.blocked` / `signin.events.failed_auth` / `signin.events.success_non_home` | Detalhe (JSON) de cada evento: conta, IP, país, horário (UTC e local). |
| `signin.country.discovery` (LLD) | Descoberta automática de países de origem fora do confiável, com contadores e triggers por país. |
| `signin.user.discovery` (LLD) | Descoberta automática de contas com falha de logon na janela de coleta, somando qualquer país (inclusive o confiável), com trigger de possível força bruta por conta. |

## Triggers

- Falha ao coletar dados (erro tratado pelo script).
- Sem dados recebidos há mais de 1h (falha grave: rede, item não suportado, etc.).
- Login bem-sucedido fora do país confiável (severidade HIGH).
- Tentativas bloqueadas por Conditional Access.
- Alto volume de falhas de logon (possível força bruta) — geral e por país.
- Possível força bruta contra uma conta específica (3+ falhas da mesma conta na janela, qualquer país, inclusive o confiável).

## Limitações conhecidas

- A janela de coleta (`{$SIGNIN.LOOKBACK.MINUTES}`) se sobrepõe entre execuções para evitar lacunas por
  atraso de replicação do Graph. Isso significa que um mesmo evento pode aparecer em duas coletas
  seguidas, e os triggers baseados em `last()` resolvem sozinhos apenas quando o evento sai da janela
  (normalmente entre 20 e 35 minutos após o evento original).
- `signin.events.*` limita a 300 eventos por coleta.
- Sign-in logs do Entra ID são armazenados em UTC; o campo `time_local` de cada evento é apenas uma
  conversão de exibição via `{$SIGNIN.TIMEZONE.OFFSET}`, não afeta a consulta à API.

## Licença

Sem licença de terceiros associada — sinta-se à vontade para adaptar.
