\# Fase 3 — Etapa 6: Análise de Risco

\*\*Projeto:\*\* OWASP Juice Shop v20.3.0  

\*\*Data:\*\* 17/12/2026  

**Status:** Análise atualizada — execução técnica realizada e controles de infraestrutura verificados em 17/12/2026.



\## 1. Objetivo



Avaliar os riscos técnicos e operacionais envolvidos na execução dos desafios de Infraestrutura e Observabilidade da Etapa 6, especialmente aqueles que podem provocar negação de serviço, acesso a arquivos, execução de código ou comprometimento do ambiente.



A análise deve orientar a escolha dos desafios, as medidas de isolamento, a execução controlada e a restauração da configuração segura.



\## 2. Escopo



A Etapa 6 contempla os seguintes requisitos:



\- Pelo menos um desafio da família Security Misconfiguration.

\- Pelo menos um desafio da família Observability Failures.

\- Pelo menos um desafio da família XXE.

\- Pelo menos um desafio da família Insecure Deserialization.

\- Análise de causa raiz no código da versão 20.3.0.

\- Registro de requisições, respostas e logs com identificador de pentest.

\- Restauração da configuração segura, acompanhada de evidências.



\## 3. Ambiente original



O ambiente principal é um laboratório local baseado em Kubernetes Kind, com:



\- OWASP Juice Shop v20.3.0.

\- Deployment `juice-shop`.

\- Namespace `juiceshop`.

\- Banco SQLite persistente por PVC.

\- Nginx Edge como entrada HTTP/HTTPS.

\- Sidecar `pentest-logger` para observabilidade.

\- Encaminhamento do tráfego pelo Edge até o serviço da aplicação.



Esse ambiente já possui dados e configurações persistentes. Portanto, não deve ser utilizado para testes potencialmente destrutivos ou para alterações experimentais de desafios perigosos.



\## 4. Análise das proteções e desafios desabilitados



A configuração original utiliza `safetyMode: auto`.



A investigação do arquivo `data/static/challenges.yml` identificou a propriedade `disabledEnv: Docker, Heroku` nos seguintes desafios:



\- Deprecated Interface.

\- XXE Data Access.

\- XXE DoS.



A lógica de habilitação foi investigada em `lib/is-docker.js` e nas funções de habilitação dos desafios.



O detector de Docker verifica indicadores como `/.dockerenv`, `/proc/self/cgroup` e `/proc/self/mountinfo`.



No ambiente Kubernetes Kind/containerd original, os indicadores investigados não identificaram o ambiente como Docker.



\*\*Importante:\*\* não foi comprovado que todos os desafios com restrições de ambiente estejam desabilitados no banco persistente do ambiente original. O estado persistido não é necessariamente recalculado quando a configuração muda.



\## 5. Riscos de Security Misconfiguration



O desafio candidato é Deprecated Interface.



A execução deve ocorrer somente no laboratório isolado, após confirmação de que o desafio foi habilitado exclusivamente pela alteração seletiva de sua definição.



Riscos considerados:



\- Exposição de interfaces ou funcionalidades antigas.

\- Disponibilização de funcionalidades que deveriam permanecer restritas.

\- Ampliação da superfície de ataque da aplicação.



A causa raiz e o comportamento efetivo deverão ser confirmados no código da versão 20.3.0 e por evidências HTTP.



\## 6. Riscos de XXE



O desafio candidato é XXE Data Access.



A investigação do código identificou:



\- `routes/fileUpload.js` como ponto de entrada do processamento de arquivos XML.

\- `lib/xml.js` como componente responsável pelo processamento XML.

\- Uso de `libxml2-wasm`.

\- Registro de provedores de entrada que permitem acesso ao sistema de arquivos.

\- Ativação de opções de parser como `XML\_PARSE\_NOENT` e `XML\_PARSE\_DTDLOAD`.



Essas opções podem permitir expansão de entidades e carregamento de DTDs, criando risco de acesso indevido a arquivos.



Riscos considerados:



\- Leitura de arquivos acessíveis ao processo da aplicação.

\- Exposição de informações internas do ambiente.

\- Possível interação com recursos externos, caso exista conectividade disponível.



O desafio XXE DoS permanecerá restrito e não será executado nesta etapa sem uma análise específica adicional.



\## 7. Riscos de Insecure Deserialization



A família Insecure Deserialization contém desafios que podem envolver consumo excessivo de recursos ou execução de código.



Os candidatos que precisam de avaliação individual são:



\- Memory Bomb.

\- Blocked RCE DoS.

\- Successful RCE DoS.



Não será presumido que um desafio seja seguro apenas por seu nome ou por sua classificação.



Antes de selecionar um deles, será necessário analisar o código da versão 20.3.0, o comportamento do payload e os possíveis efeitos sobre o processo e o host.



\*\*Nenhum desses desafios está autorizado para execução neste momento.\*\*



\## 8. Estratégia de habilitação seletiva



Não serão utilizados mecanismos de desativação global das proteções, como:



\- `NODE\_ENV=unsafe`.

\- `safetyOverride`.

\- `safetyMode=disabled`.



O laboratório deverá manter `safetyMode: auto`.



A alteração planejada será limitada às definições dos seguintes desafios no arquivo de laboratório:



1\. Deprecated Interface.

2\. XXE Data Access.



Somente o campo `disabledEnv` desses dois desafios será removido da cópia de laboratório.



A restrição de XXE DoS e as demais restrições existentes serão preservadas.



A alteração deverá ocorrer antes da primeira inicialização do laboratório, para que a aplicação crie os registros dos desafios a partir da configuração selecionada.



\## 9. Isolamento do laboratório



Foi criada a rede Docker:



`juice-f3e6-isolated`



Características confirmadas:



\- Driver: bridge.

\- Modo interno: habilitado.

\- Sem conectividade externa pela rede interna.



Foi criado o container:



`juice-shop-f3e6-lab`



Imagem:



`juice-shop-persistent-fix:20.3.0`



O container foi criado, mas ainda não iniciado.



Não há volumes montados.



A porta publicada é limitada ao endereço local:



`127.0.0.1:3300 -> 3000/tcp`



\## 10. Limites e controles de execução



O container foi criado com os seguintes limites:



| Controle | Configuração |

|---|---|

| CPU | 1 núcleo |

| Memória | 768 MiB |

| Memória + swap | 768 MiB |

| Processos | 256 |

| Capacidades Linux | Todas removidas |

| Privilégios adicionais | Desabilitados |

| Reinicialização automática | Desabilitada |

| Volumes | Nenhum |



O limite de CPU foi confirmado por `NanoCpus: 1000000000`.



O limite de memória foi confirmado em 805306368 bytes.



O host já apresentava consumo relevante de recursos pelos containers Kind. Por isso, os limites devem ser mantidos e a execução deve ser interrompida caso haja impacto no ambiente principal.



\## 11. Critérios de evidência



Cada desafio executado deverá possuir evidências que permitam reproduzir e auditar o resultado:



\- Requisição HTTP utilizada.

\- Resposta HTTP recebida.

\- Cabeçalho `X-Pentest-ID`.

\- Registro correspondente no Nginx Edge.

\- Registro correspondente no pod, quando aplicável.

\- Identificação da causa raiz no código v20.3.0.

\- Descrição do impacto observado.

\- Correção ou mitigação recomendada.

\- Evidência de detecção e monitoramento.



O marcador deverá seguir exatamente o formato exigido pelo supervisor:



`X-Pentest-ID: <NOME-DO-DESAFIO>-F3E6-<DATA>-<NÚMERO>`



\## 12. Contenção e recuperação



Caso um teste provoque comportamento inesperado:



1\. Interromper imediatamente a execução.

2\. Não repetir o payload.

3\. Parar o container isolado, se necessário.

4\. Verificar o estado do host e do ambiente principal.

5\. Preservar logs e evidências.

6\. Restaurar a configuração original do laboratório.

7\. Confirmar que o ambiente principal permanece operacional.



O container isolado não deverá possuir volumes ou compartilhamentos com os dados do ambiente principal.



\## 13. Estado atual da preparação



Itens confirmados:



\- Análise do código de detecção de Docker.

\- Identificação das restrições `disabledEnv` relevantes.

\- Investigação do fluxo de processamento XML.

\- Criação da rede Docker interna.

\- Criação do container isolado.

\- Confirmação dos limites de CPU, memória e processos.

\- Confirmação de que o container ainda não foi iniciado.

\- Identificação de Exposed Metrics como desafio já executado e documentado na etapa.



Itens pendentes:



\- Restaurar e validar este documento reconstruído.

\- Aplicar as alterações seletivas na cópia YAML do laboratório.

\- Confirmar a configuração antes da primeira inicialização.

\- Avaliar individualmente os candidatos a Insecure Deserialization.

\- Executar os desafios aprovados e coletar evidências.

\- Restaurar a configuração segura e comprovar o resultado.



\## 14. Decisão de risco e autorização



A execução dos testes de maior risco será feita exclusivamente no container isolado, nunca no ambiente principal Kubernetes.



A primeira execução ficará limitada aos desafios selecionados após validação da configuração.



XXE DoS, Memory Bomb e os desafios de RCE DoS não estão autorizados nesta fase de preparação.



Nenhuma conclusão de segurança será registrada sem evidência verificável.



\*\*Conclusão:\*\* a preparação do ambiente isolado reduziu significativamente o risco de impacto sobre o laboratório principal, mas a execução dos desafios permanece condicionada à validação da configuração, à análise individual dos riscos e à preservação das evidências.




## 15. Atualização da estratégia de execução — 17/12/2026

Após a análise inicial, foi definida a execução dos desafios selecionados no ambiente principal do Juice Shop, em vez de utilizar exclusivamente o laboratório descartável.

### Controles de contenção considerados
- Requests e limits de CPU e memória configurados no deployment.
- Isolamento de rede do ambiente Kubernetes.
- Exposição das portas do Nginx Edge restrita a 127.0.0.1.
- Monitoramento dos logs do Nginx Edge e do pod.
- Possibilidade de interromper o deployment em caso de comportamento anormal.
- Preservação do banco SQLite e dos dados da conta original.

### Riscos e limites
- XXE Data Access: risco de leitura indevida de arquivos acessíveis ao processo. Será utilizado teste controlado, sem exploração de arquivos sensíveis desnecessários.
- XXE DoS: permanece desabilitado devido ao risco de indisponibilidade.
- Insecure Deserialization / RCE DoS: risco elevado de consumo de CPU e memória e indisponibilidade. A execução dependerá de limites e critérios de interrupção.
- Security Misconfiguration: será testada por meio do desafio selecionado, sem alterações desnecessárias na infraestrutura.

### Critério de interrupção
Interromper imediatamente o teste se houver crescimento anormal de CPU ou memória, reinicialização do pod, indisponibilidade da aplicação ou degradação relevante do node.

### Restauração
Após os testes, restaurar as configurações originais, verificar a saúde do deployment, confirmar os controles de segurança e preservar as evidências coletadas.

A execução deverá manter a conta original e registrar as conclusões no Score Board principal.


## 16. Verificação complementar dos controles reais de infraestrutura

Verificação realizada em 17/12/2026, após a execução dos desafios da Etapa 6.

### 16.1 Configuração de segurança da aplicação

A configuração do Deployment foi inspecionada com `kubectl`.

Resultado observado:

- `NODE_CONFIG={"challenges":{"safetyMode":"enabled"}}`
- Não foi identificada a variável `NODE_ENV=unsafe` na configuração examinada.
- Não foi identificada a variável `safetyOverride` na configuração examinada.
- O campo `securityContext` do Pod apresentou `{}`.

O modo `safetyMode=enabled` confirma que o modo de segurança dos desafios está habilitado na configuração observada.

### 16.2 Limites de recursos

Os limites configurados nos containers são:

| Container | CPU request | CPU limit | Memória request | Memória limit |
|---|---:|---:|---:|---:|
| juice-shop | 200m | 500m | 384Mi | 768Mi |
| pentest-logger | 50m | 200m | 64Mi | 128Mi |

Limites combinados do Pod:
- CPU: 700m.
- Memória: 896Mi.

Esses limites restringem o consumo de recursos dos containers, mas não eliminam todos os riscos de negação de serviço.

### 16.3 Verificação das políticas de rede Kubernetes

Comando executado:

`kubectl get networkpolicies -A`

Resultado:

`No resources found`

Conclusão: não existem Kubernetes NetworkPolicies configuradas nos namespaces examinados. Portanto, não se deve afirmar que há segmentação ou isolamento de tráfego implementado por NetworkPolicy.

### 16.4 Verificação da rede Docker

Comando executado:

`docker network inspect kind --format "Nome={{.Name}} | Internal={{.Internal}} | Driver={{.Driver}}"`

Resultado:

`Nome=kind | Internal=false | Driver=bridge`

Conclusão: a rede Docker `kind` utiliza o driver bridge e não está configurada como rede interna. Portanto, sua configuração não comprova isolamento de rede.

### 16.5 Exposição das portas do Edge

As portas publicadas pelo container Edge estão vinculadas ao loopback:

- `127.0.0.1:80`
- `127.0.0.1:443`

Isso restringe a publicação dessas portas às interfaces locais do host, conforme a configuração observada.

### 16.6 Avaliação consolidada

Controles confirmados:
- Modo de segurança dos desafios habilitado.
- Limites de CPU e memória definidos para os containers.
- Portas HTTP e HTTPS do Edge publicadas no loopback.

Limitações identificadas:
- Ausência de Kubernetes NetworkPolicies.
- Rede Docker `kind` configurada com `Internal=false`.
- `securityContext` do Pod sem configurações adicionais explícitas.

A análise de risco deve considerar essas limitações e não atribuir ao ambiente mecanismos de isolamento que não foram implementados.

### 16.7 Conclusão da verificação

A configuração observada apresenta controles de execução e limitação de recursos, além da publicação local das portas do Edge. Não foi identificada configuração insegura `NODE_ENV=unsafe` ou `safetyOverride` nos campos examinados.

O estado atual confirma `safetyMode=enabled`. Esta constatação documenta a configuração observada e não representa, isoladamente, prova de uma alteração e restauração anterior.

As vulnerabilidades demonstradas durante os desafios permanecem registradas como resultados do teste no alvo OWASP Juice Shop v20.3.0. As correções descritas nos relatórios individuais são recomendações de mitigação e não foram aplicadas ao código original do alvo.

## 17. Consolidação final — estratégia executada e estado do ambiente

Esta seção consolida a diferença entre o planejamento inicial e a execução efetivamente realizada em 17/12/2026. Quando houver divergência, esta seção e os resultados documentados nas evidências individuais representam o estado final verificado.

### 17.1 Estratégia efetivamente utilizada

Os desafios selecionados foram executados no ambiente principal do OWASP Juice Shop, preservando a conta original, o banco persistente e o registro de progresso no Score Board.

O laboratório descartável descrito nas seções 9 e 10 pertence à etapa de preparação. Ele não foi utilizado para os testes documentados nesta etapa e não deve ser considerado como mecanismo de isolamento efetivamente aplicado durante a execução.

### 17.2 Desafios executados e resultados

- Exposed Metrics — Observability Failures: concluído.
- Deprecated Interface — Security Misconfiguration: concluído.
- XXE Data Access — XXE: concluído.
- Blocked RCE DoS — Insecure Deserialization: concluído.

Para cada desafio, foram preservadas evidências de requisição/resposta, resultado no Score Board, logs com identificador de pentest e análise de causa raiz no código da versão 20.3.0, conforme os relatórios e arquivos de evidência individuais.

### 17.3 Desafios não executados

Permaneceram fora do escopo de execução:

- XXE DoS.
- Memory Bomb.
- Successful RCE DoS.

O teste de Blocked RCE DoS demonstrou o comportamento específico de detecção de loop infinito pelo mecanismo observado. Esse resultado não comprova proteção geral contra todas as formas de negação de serviço ou escape de sandbox.

### 17.4 Correção das premissas de isolamento

As verificações da seção 16 demonstraram que:

- Não existem Kubernetes NetworkPolicies configuradas nos namespaces examinados.
- A rede Docker `kind` não é interna (`Internal=false`).
- As portas do Edge estão publicadas no loopback.
- Existem limites de CPU e memória nos containers.
- O Deployment apresenta `safetyMode=enabled`.

Portanto, a execução no ambiente principal não deve ser descrita como realizada sob isolamento de rede Kubernetes ou em uma rede Docker interna. Os limites de recursos e a publicação local do Edge são controles observados, mas não substituem segmentação de rede.

### 17.5 Interpretação das seções anteriores

As seções 1 a 14 registram a análise e o planejamento inicial. As decisões de execução nelas descritas foram posteriormente atualizadas pela seção 15 e pela execução documentada na seção 17.

A seção 16 registra a verificação posterior dos controles reais. Não se deve interpretar a configuração atual como prova de que todas as configurações anteriores foram alteradas e restauradas.

### 17.6 Conclusão consolidada

A análise de risco foi complementada com os controles efetivamente observados, as limitações de isolamento e os resultados dos desafios executados.

As vulnerabilidades demonstradas pertencem ao alvo de teste OWASP Juice Shop v20.3.0. As recomendações de correção não foram aplicadas ao código original, preservando a integridade do alvo utilizado no pentest.

Os desafios de maior risco que não foram executados permanecem explicitamente fora do escopo realizado. A conclusão desta etapa deve considerar os resultados comprovados e não atribuir ao ambiente proteções que não foram verificadas.
