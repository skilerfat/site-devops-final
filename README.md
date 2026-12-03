# Horta Viva - Site DevOps

Projeto da atividade final de DevOps (Fatec Lins), feito em dupla por Leo e Pedro.

## O que é
Site estático com três páginas (inicio, sobre e contato), validado e publicado por uma pipeline.

## Estrutura
- site/: páginas HTML, CSS e imagens
- package.json: dependências, incluindo o HTMLHint

## Como validar o HTML
    npm ci
    npx htmlhint "site/**/*.html"

## Fluxo de trabalho
1. Criar uma branch para a alteração
2. Fazer commits com mensagens claras
3. Abrir um Pull Request
4. O colega revisa e comenta
5. Juntar ao main
