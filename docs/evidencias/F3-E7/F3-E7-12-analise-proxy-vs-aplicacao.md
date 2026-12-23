# F3-E7-12 — Mitigação no proxy versus correção na aplicação

## Objetivo

Documentar por que o bloqueio de /metrics no Nginx Edge é uma medida compensatória, não uma correção da aplicação.

## O que foi comprovado

A regra configurada no Nginx bloqueou seis variações de /metrics com HTTP 403.

Os logs confirmaram:
- status=403
- upstream=-
- upstream_status=-

A rota / continuou funcionando com HTTP 200 e upstream_status=200.

Isso comprova que o Nginx bloqueia as requisições antes de encaminhá-las à aplicação pelo caminho testado.

## Limitação da mitigação

O bloqueio ocorre na camada de proxy reverso. Ele não remove o endpoint da aplicação, não altera sua implementação e não comprova a existência de controles de autenticação e autorização na origem.

Outros caminhos de acesso, como comunicação interna direta com o serviço ou outra entrada de rede, podem não estar sujeitos à mesma regra. Esses caminhos não foram testados nesta atividade.

## Correção recomendada na origem

- Se métricas não forem necessárias, desabilitar ou remover sua exposição na aplicação.
- Se forem necessárias, implementar autenticação e autorização no próprio endpoint e restringir sua exposição à rede.
- Manter o bloqueio no Nginx como camada adicional de defesa.

## Conclusão

A mitigação no Nginx reduz a exposição externa pelo caminho testado, mas não substitui uma correção na aplicação. O proxy atua como uma barreira adicional, enquanto a aplicação deve aplicar seus próprios controles de segurança.

## Referências oficiais

- OWASP REST Security Cheat Sheet:
  https://cheatsheetseries.owasp.org/cheatsheets/REST_Security_Cheat_Sheet.html
- OWASP Developer Guide — Security Principles:
  https://devguide.owasp.org/en/02-foundations/03-security-principles/
- NGINX — How nginx processes a request:
  https://nginx.org/en/docs/http/request_processing.html
