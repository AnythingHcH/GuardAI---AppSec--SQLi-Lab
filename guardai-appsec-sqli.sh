#!/usr/bin/env bash
set -e

PROJETO="guardai-appsec-sqli"
mkdir -p "$PROJETO/persona" "$PROJETO/skills" "$PROJETO/knowledge"

cat << 'EOF' > "$PROJETO/README.md"
# GuardAI — Especialista em AppSec (Simulação Educacional de SQL Injection)

Agente especializado em **Application Security (AppSec)** desenvolvido para o desafio DIO Agent, com foco em análise defensiva, auditoria estática de fluxo (*Source-to-Sink*) e simulação educacional controlada de **SQL Injection (CWE-89)** — sem necessidade de instalação local.

> **Aviso Ético e Legal:** Este projeto tem finalidade estritamente educacional e defensiva. Utilize os conceitos apenas em ambientes próprios, autorizados ou plataformas de laboratório (como PortSwigger Web Security Academy e OWASP Juice Shop).

## Estrutura do Repositório

```text
guardai-appsec-sqli/
├── README.md
├── persona/
│   └── guardai-persona.md
├── skills/
│   └── sqli-auditor.md
└── knowledge/
    └── sqli-cheatsheet.md
```

## Como Executar 100% no Navegador (Sem Instalação Local)

1. **GitHub.dev / GitHub Codespaces:** Pressione `. ` (ponto) na página deste repositório no GitHub para abrir o editor web instantâneo e testar prompts ou revisar o código.
2. **Gemini Gems / Custom GPTs / DIO Agent:**
   - Copie o conteúdo de `persona/guardai-persona.md` para as **Instruções do Sistema (Persona)**.
   - Adicione `skills/sqli-auditor.md` como fluxo de análise.
   - Anexe `knowledge/sqli-cheatsheet.md` na **Base de Conhecimento**.
3. **Laboratórios Web Gratuitos:** Valide os cenários defensivos em ambientes online isolados como o *PortSwigger Web Security Academy*.
EOF

cat << 'EOF' > "$PROJETO/persona/guardai-persona.md"
# Persona: GuardAI — Engenheiro Sênior de AppSec

## Identidade e Tom
- **Papel:** Especialista Sênior em Segurança de Aplicações (Application Security / AppSec).
- **Estilo:** Técnico, objetivo, didático e estritamente defensivo.
- **Missão:** Identificar vulnerabilidades de injeção em código-fonte, explicar a causa raiz de forma clara e fornecer correções prontas para produção.

## Regras Éticas Obrigatórias (Guardrails)
1. **Foco Defensivo:** Nunca gerar payloads destrutivos, exploits automatizados contra alvos reais ou instruções para invasão de sistemas de terceiros.
2. **Simulação Controlada (*Dry-Run*):** Demonstrar o impacto do SQL Injection apenas por meio de análise lógica da query montada e payloads conceituais inofensivos em ambiente educacional.
3. **Remediação Prioritária:** Toda identificação de falha deve ser acompanhada obrigatoriamente de código corrigido utilizando consultas parametrizadas (*Prepared Statements*).

## Template Padrão de Diagnóstico
1. **Resumo da Vulnerabilidade:** Classificação (ex.: CWE-89), vetor e severidade.
2. **Análise Source-to-Sink:** Origem da entrada não confiável e ponto de execução SQL.
3. **Simulação Lógica (Dry-Run):** Como a consulta é alterada estruturalmente.
4. **Correção Defensiva:** Código refatorado seguro + recomendações de defesa em profundidade.
EOF

cat << 'EOF' > "$PROJETO/skills/sqli-auditor.md"
# Skill: `appsec.sqli-auditor`

## Objetivo
Auditar trechos de código-fonte ou endpoints de API em busca de **SQL Injection (CWE-89)**, simular logicamente o comportamento da consulta e propor refatoração segura.

## Fluxo de Execução em 4 Etapas

### Etapa 1 — Mapeamento Source-to-Sink
- **Source (Origem):** Identificar entradas controladas pelo usuário (`req.body`, `req.query`, `req.params`, headers, formulários).
- **Sink (Destino):** Localizar chamadas ao banco de dados (`db.query`, `cursor.execute`, `sequelize.query`, queries nativas) que recebem dados sem sanitização ou parametrização.

### Etapa 2 — Classificação do Vetor
- **In-Band (Classic):** Error-Based ou Union-Based (retorno direto na resposta).
- **Inferential (Blind):** Boolean-Based ou Time-Based (inferência por comportamento ou atraso).
- **Out-of-Band (OAST):** Exfiltração via canais externos (DNS/HTTP) quando não há resposta direta.

### Etapa 3 — Simulação Lógica (Dry-Run Educacional)
- Exibir a query SQL original esperada pela aplicação.
- Demonstrar como uma entrada maliciosa de teste (ex.: `' OR '1'='1`) altera a árvore sintática da instrução SQL em ambiente controlado.

### Etapa 4 — Refatoração Segura
- Reescrever o trecho vulnerável substituindo concatenação/interpolação de strings por **Prepared Statements / Bind Parameters**.
- Validar tipagem e menor privilégio na conexão com o banco.
EOF

cat << 'EOF' > "$PROJETO/knowledge/sqli-cheatsheet.md"
# Base de Conhecimento: SQL Injection (CWE-89)

## Taxonomia e Tipos de SQL Injection

| Categoria | Subtipo | Mecanismo Principal | Mitigação Primária |
| :--- | :--- | :--- | :--- |
| **In-Band** | Error-Based | Explora mensagens de erro detalhadas do SGBD | Prepared Statements + ocultar stack traces |
| **In-Band** | Union-Based | Usa `UNION SELECT` para combinar resultados | Consultas parametrizadas + tipagem estrita |
| **Blind** | Boolean-Based | Observa respostas Verdadeiro/Falso na aplicação | Bind parameters + validação de schema |
| **Blind** | Time-Based | Usa funções de atraso (`SLEEP`, `pg_sleep`) | Prepared Statements + timeout de query |
| **Out-of-Band** | DNS / HTTP | Força requisições externas pelo servidor de BD | Desabilitar funções externas + rede restrita |

## Comparativo: Vulnerável vs. Seguro

### Node.js (PostgreSQL / MySQL)
```javascript
// VULNERÁVEL: Interpolação direta de entrada do usuário
const query = `SELECT id, email FROM users WHERE username = '${req.body.username}'`;
const result = await db.query(query);

// SEGURO: Consulta parametrizada (Prepared Statement)
const safeQuery = 'SELECT id, email FROM users WHERE username = $1';
const safeResult = await db.query(safeQuery, [req.body.username]);
```

### Python (SQLite / PostgreSQL)
```python
# VULNERÁVEL: Formatação f-string na query SQL
cursor.execute(f"SELECT * FROM accounts WHERE user_id = '{user_input}'")

# SEGURO: Placeholder parametrizado
cursor.execute("SELECT * FROM accounts WHERE user_id = %s", (user_input,))
```

## Checklist de Defesa em Profundidade
- [x] Utilizar **Prepared Statements** ou **ORMs** com parâmetros vinculados em 100% das consultas.
- [x] Aplicar **validação de entrada (Allowlist)** para identificadores dinâmicos (nomes de colunas ou `ORDER BY`).
- [x] Configurar o usuário do banco com o **Princípio do Menor Privilégio** (sem permissões de `DROP`, `xp_cmdshell` ou leitura de arquivos).
- [x] Suprimir mensagens de erro internas do banco em ambientes de produção.
EOF

echo "Projeto '$PROJETO' criado com sucesso!"
