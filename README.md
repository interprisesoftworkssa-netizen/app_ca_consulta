# Consulta CA — EPI · Projeto Completo

App mobile + backend que consulta a **base oficial do MTE** (ftp.mtps.gov.br) em tempo real.

---

## Estrutura

```
backend/              → API Python/FastAPI (base oficial MTE)
├── app/
│   ├── main.py       ← FastAPI + CORS aberto
│   ├── routers/      ← Endpoints
│   ├── Services/     ← Lógica de negócio + FTP download
│   └── models/       ← Modelos Pydantic
├── config_nomes_colunas.csv
├── requirements.txt
└── Dockerfile

pwa/                  → App mobile instalável (PWA)
├── index.html        ← App completo
├── manifest.json     ← Config instalação
├── sw.js             ← Cache offline
└── icons/            ← Ícones 72–512px
```

---

## Como funciona

1. O backend baixa o arquivo `tgg_export_caepi.zip` do FTP oficial do MTE
2. Converte para DataFrame (pandas) com 19 campos por CA
3. Atualiza automaticamente todo dia às 20h10 (base atualiza às 20h)
4. O app mobile chama o endpoint `/CA/{numero}` e exibe todos os campos

---

## Campos retornados (19 campos oficiais)

| Campo | Descrição |
|-------|-----------|
| RegistroCA | Número do CA |
| DataValidade | Data de vencimento |
| Situacao | VÁLIDO / VENCIDO |
| NRProcesso | Número do processo MTE |
| CNPJ | CNPJ do fabricante |
| RazaoSocial | Razão social |
| Natureza | Nacional / Importado |
| NomeEquipamento | Nome do EPI |
| DescricaoEquipamento | Descrição técnica |
| MarcaCA | Marca/Modelo |
| Referencia | Referência do produto |
| Cor | Cor |
| AprovadoParaLaudo | Aprovado para uso |
| RestricaoLaudo | Restrições de uso |
| ObservacaoAnaliseLaudo | Observações do laudo |
| CNPJLaboratorio | CNPJ do laboratório |
| RazaoSocialLaboratorio | Nome do laboratório |
| NRLaudo | Número do laudo |
| Norma | Norma técnica |

---

## Endpoints da API

| Rota | Descrição |
|------|-----------|
| `GET /CA/{numero}` | Dados atuais do CA |
| `GET /retornarTodasAtualizacoes/{numero}` | Histórico completo |
| `GET /validarSituacao/{numero}` | Retorna true/false |
| `POST /exportarExcel` | Exporta lista de CAs em Excel |
| `POST /exportarJSON` | Exporta lista de CAs em JSON |
| `GET /health` | Status do servidor |
| `GET /swagger` | Documentação Swagger UI |

---

## PARTE 1 — Subir o backend

### Opção A: Railway (recomendado, grátis)

1. Crie conta em https://railway.app
2. New Project → Deploy from GitHub
3. Suba a pasta `backend/` como raiz do repositório
4. Railway detecta o Dockerfile automaticamente
5. Vá em Settings → Networking → Generate Domain
6. Sua URL: `https://xxx.railway.app`
7. Teste: `https://xxx.railway.app/CA/19514`

### Opção B: Docker Hub (imagem pronta)

```bash
docker pull joaoaugustomv/api_base_ca_epi:2.0
docker run -d -p 8080:80 --name ca-epi joaoaugustomv/api_base_ca_epi:2.0
```
Acesse: `http://localhost:8080/CA/19514`

### Opção C: Local (desenvolvimento)

```bash
cd backend
pip install -r requirements.txt
cd app
uvicorn main:app --reload --port 8000
```
Acesse: `http://localhost:8000/CA/19514`

> **Atenção:** Na primeira inicialização o servidor baixa ~30MB do FTP do MTE. Aguarde ~1 minuto.

---

## PARTE 2 — Instalar o app mobile

### Publicar o PWA

1. Acesse https://app.netlify.com/drop
2. Arraste a pasta `pwa/` para a área indicada
3. Receba sua URL: `https://xxx.netlify.app`

### Configurar o app

1. Abra o link do Netlify no celular
2. Aba **⚙ Configurar** → cole a URL do Railway
3. Clique **Salvar URL** → **Testar servidor**
4. Deve aparecer "✓ Servidor online!"

### Instalar na tela inicial

- **Android (Chrome):** menu ⋮ → "Adicionar à tela inicial"
- **iPhone (Safari):** botão Compartilhar → "Adicionar à Tela de Início"
