# Fimathe XAU Auto Dashboard — MVP 0.2

## Mudanças
- Preferências de risco e estado da demonstração persistem no armazenamento local do navegador.
- Emergency Stop demonstrativo fica travado até limpar os dados locais/reiniciar o estado salvo; ele não atua no MT5.
- Registro local das ações de demonstração, com horário e limite de 12 eventos.
- Validação de inteiros para máximo de operações/dia e validação dos intervalos dos parâmetros.
- Texto e estados permanecem explicitamente identificados como simulados.

## Limitações
- Nenhuma API, autenticação, servidor, VPS, MT5 ou Exness conectados.
- O botão ON/OFF é apenas visual/local; não envia ordens.
- Valores de conta, trades e sinais exibidos no painel permanecem exemplos estáticos.
- localStorage não é armazenamento seguro nem sincronizado entre dispositivos.
