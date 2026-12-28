SQL Injection — Login Admin e Login Jim

1\. Objetivo

Documentar a causa raiz dos desafios Login Admin e Login Jim no OWASP Juice Shop v20.3.0 e apresentar uma proposta de correção.

2\. Ambiente analisado

\- Aplicação: OWASP Juice Shop 20.3.0

\- Sequelize: 6.37.8

\- Arquivo: /juice-shop/routes/login.ts

\- Linha vulnerável: 34

3\. Causa raiz identificada

Código original:

models.sequelize.query(`SELECT \* FROM Users WHERE email = '${req.body.email || ''}' AND password = '${security.hash(req.body.password || '')}' AND deletedAt IS NULL`, { model: UserModel, plain: true })





A vulnerabilidade ocorre porque os valores recebidos do usuário são interpolados diretamente na instrução SQL. Isso permite que entradas manipuladas alterem a estrutura lógica da consulta.

4\. Correção proposta

Substituir a interpolação direta por parâmetros vinculados do Sequelize:

const email = req.body.email || ''

const password = security.hash(req.body.password || '')



models.sequelize.query(

&#x20; 'SELECT \* FROM Users WHERE email = $email AND password = $password AND deletedAt IS NULL',

&#x20; {

&#x20;   bind: { email, password },

&#x20;   model: UserModel,

&#x20;   plain: true

&#x20; }

)





A parametrização separa a instrução SQL dos valores recebidos, impedindo que esses valores sejam interpretados como parte da estrutura da consulta.

5\. Relação entre Login Admin e Login Jim

Os dois desafios compartilham a mesma consulta vulnerável na linha 34 de routes/login.ts.



O próprio código identifica os desafios loginAdminChallenge e loginJimChallenge na mesma linha.



Assim, a mesma correção por parâmetros vinculados atende à causa raiz dos dois desafios.

6\. Evidências relacionadas

Login Admin

\- F3-E2-03-sqli-login-bypass-admin.png

\- F3-E2-04-correlacao-logs-sqli-login.png

Login Jim

\- F3-E2-09-sqli-login-jim-sucesso.png

\- F3-E2-10-correlacao-logs-sqli-jim.png

\- F3-E2-11-login-jim-fix-it-validado.png

7\. Status da correção

Proposta documentada. Implementação e reteste não realizados nesta revisão.



A aplicação em execução permanece com a consulta original. O trecho corrigido apresentado é uma proposta técnica e não deve ser interpretado como correção já aplicada ou validada.

8\. Conclusão

A análise confirmou que Login Admin e Login Jim compartilham a mesma causa raiz de SQL Injection.



A utilização de parâmetros vinculados do Sequelize 6.37.8 é a correção proposta para eliminar a interpolação direta dos valores na consulta SQL.
