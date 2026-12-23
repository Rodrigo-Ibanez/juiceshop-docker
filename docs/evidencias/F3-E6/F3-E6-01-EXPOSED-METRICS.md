# F3-E6-01 — Exposed Metrics

## 1. Identificação

- Etapa: Fase 3 — Etapa 6
- Família: Observability Failures
- Desafio: Exposed Metrics
- Aplicação: OWASP Juice Shop v20.3.0
- Data: 17/12/2026
- Resultado: Desafio resolvido
- Marcador:
  `X-Pentest-ID: EXPOSED-METRICS-F3E6-20261217-01`

## 2. Objetivo

Verificar se o endpoint `/metrics` expõe métricas operacionais da aplicação sem exigir autenticação ou autorização.

## 3. Requisição executada

```http
GET /metrics HTTP/1.1
Host: juiceshop.local
X-Pentest-ID: EXPOSED-METRICS-F3E6-20261217-01
```

Comando utilizado:

```powershell
$marker = "EXPOSED-METRICS-F3E6-20261217-01"
curl.exe -k -sS -i -H "X-Pentest-ID: $marker" "https://juiceshop.local/metrics"
```

## 4. Resultado observado

- Status HTTP: `200 OK`
- Content-Type: `text/plain; version=0.0.4; charset=utf-8`
- Content-Length: `26000`
- Resposta: métricas no formato Prometheus.

Foram observadas métricas relacionadas a:
- Tokens de entrada e saída de LLM.
- Uploads e erros de upload.
- Contagem de requisições HTTP.
- Outros indicadores operacionais da aplicação.

O endpoint respondeu sem autenticação explícita na rota ou no handler analisado.

## 5. Validação dos logs

Marcador utilizado:

`EXPOSED-METRICS-F3E6-20261217-01`

Resultado confirmado pelo teste:
- Marcador localizado nos logs do Nginx Edge.
- Marcador localizado nos logs do sidecar `pentest-logger`.

Os dois registros permitem correlacionar a requisição com o teste realizado.

## 6. Confirmação do desafio

O desafio `Exposed Metrics` foi confirmado como resolvido na API de challenges e no Score Board.

## 7. Causa raiz — código-fonte v20.3.0

### 7.1 Registro da rota — server.ts

Arquivo:
`server.ts`

A rota é registrada antes do Angular catch-all:

```typescript
app.get('/metrics', utils.asyncHandler(metrics.serveMetrics()))
```

Fonte oficial:
https://github.com/juice-shop/juice-shop/blob/v20.3.0/server.ts#L657-L710

### 7.2 Implementação — routes/metrics.ts

Arquivo:
`routes/metrics.ts`

O handler executa a verificação do desafio, define o tipo de conteúdo e retorna as métricas:

```typescript
challengeUtils.solveIf(challenges.exposedMetricsChallenge, () => {
  const userAgent = req.headers['user-agent'] ?? ''
  const ignoredUserAgents = config.get<string[]>('challenges.metricsIgnoredUserAgents')
  return !ignoredUserAgents.some((ignoredUserAgent) => userAgent.includes(ignoredUserAgent))
})
res.set('Content-Type', register.contentType)
res.end(await register.metrics())
```

Fonte oficial:
https://github.com/juice-shop/juice-shop/blob/v20.3.0/routes/metrics.ts#L76-L90

### 7.3 Análise

A rota disponibiliza o conteúdo de `register.metrics()` sem uma verificação explícita de autenticação ou autorização nesse fluxo.

A verificação `solveIf` está relacionada à resolução do desafio, não constitui controle de acesso ao endpoint.

## 8. Impacto

A exposição pode permitir que usuários não autorizados obtenham informações operacionais da aplicação.

Essas informações podem facilitar:
- Reconhecimento da aplicação.
- Identificação de funcionalidades e componentes.
- Compreensão de padrões de utilização.
- Preparação de ataques direcionados.

O impacto depende da sensibilidade das métricas efetivamente expostas.

## 9. Correção recomendada

Restringir o endpoint `/metrics` a uma rede interna de monitoramento ou implementar autenticação e autorização adequadas.

Medidas adicionais:
- Restringir origens autorizadas.
- Evitar exposição pública de métricas sensíveis.
- Revisar periodicamente os dados disponibilizados.
- Manter o monitoramento acessível somente aos coletores autorizados.

**Estado:** correção recomendada, ainda não aplicada ao ambiente de teste.

## 10. Estratégia de detecção

Monitorar:
- Requisições ao caminho `/metrics`.
- Origens inesperadas.
- Frequência anormal de consultas.
- Respostas HTTP 200 originadas de clientes não autorizados.

Após implementar a correção, validar:
- Acesso anônimo bloqueado com HTTP 401 ou 403.
- Coletor autorizado continua conseguindo consultar as métricas.
- Tentativas bloqueadas permanecem registradas nos logs.

## 11. Evidências

Diretório: `docs/evidencias/F3-E6/`

- `F3-E6-01-EXPOSED-METRICS-REQUEST-RESPONSE.png`
- `F3-E6-02-EXPOSED-METRICS-LOGS.png`
- `F3-E6-03-EXPOSED-METRICS-CAUSA-RAIZ.png`
- `F3-E6-04-EXPOSED-METRICS-HANDLER.png`

Pendente de confirmação/captura:
- Screenshot do Score Board mostrando o desafio resolvido.

## 12. Conclusão

O desafio Exposed Metrics foi reproduzido com sucesso. O endpoint `/metrics` respondeu com HTTP 200 e disponibilizou métricas Prometheus.

A requisição foi correlacionada nos logs do Nginx Edge e do sidecar de logging. A análise do código-fonte oficial v20.3.0 identificou a disponibilização das métricas sem controle explícito de autenticação ou autorização nesse fluxo.

A correção foi documentada como recomendação e permanece pendente de implementação e validação.
