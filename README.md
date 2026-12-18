# PC MASTER SIMULATOR
**TOMÁS ESTÚDIO — CONSERTE • MONTE • EVOLUA**

Projeto original para Android em Godot 4, com visual 3D otimizado para dispositivos móveis.

## Estado atual
Esta primeira entrega estabelece a estrutura executável: menu inicial, ambiente 3D de assistência técnica, movimentação em primeira pessoa, interação básica, painel de serviço e salvamento local. Sistemas avançados (NPCs completos, catálogo extenso, campanhas 2025–2080 e expansão) serão adicionados em etapas testáveis.

## Abrir no Godot
1. Instale Godot 4.3 ou superior.
2. Importe a pasta como projeto existente selecionando `project.godot`.
3. Execute a cena principal.

## APK Android via GitHub Actions
Acesse **Actions → Android APK → Run workflow**. O artefato APK será anexado à execução quando a exportação terminar com sucesso.

## Otimização inicial
- Renderer Compatibility (OpenGL), adequado a uma gama maior de celulares.
- Geometria procedural simples para a primeira loja.
- Sombras desativadas inicialmente; iluminação baked/ambiental.
- Resolução 3D e qualidade ajustáveis.
- Sem dependência de serviços online durante o jogo.

## Requisitos de conteúdo
O tamanho final depende dos modelos, texturas, áudio e demais recursos reais adicionados. Não há preenchimento artificial para atingir 50 MB.
