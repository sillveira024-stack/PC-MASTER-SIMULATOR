# PC MASTER SIMULATOR
**TOMÁS ESTÚDIO • CONSERTE • MONTE • EVOLUA**

Projeto ativo: **Godot 4.3**, com renderizador **GL Compatibility** para priorizar compatibilidade com Android.

## Sistemas implementados na base atual
- Loja 3D construída proceduralmente, com balcão, estoque, bancadas, sala de testes e espera.
- NPCs clientes com modelos humanoides montados por malhas 3D, caminhada, espera e atendimento.
- Funcionários contratáveis com movimento e animação procedural de trabalho/espera.
- Peças 3D independentes e interativas: CPU, placa-mãe, RAM, GPU, SSD e fonte.
- Remoção, reinstalação e verificação de compatibilidade CPU/placa-mãe.
- Catálogo, compras, dinheiro, reputação, experiência, pesquisa tecnológica de 2025 a 2080, contratação e expansão.
- Controles de toque, movimentação em primeira pessoa e salvamento local.
- Identidade visual do jogo e do TOMÁS ESTÚDIO preservadas em SVG.

## Android
O workflow **Godot Android APK** baixa Godot 4.3 e os templates correspondentes, instala Java 17 e os componentes Android SDK/NDK exigidos pela versão, importa o projeto, valida os scripts e exporta APK ARM64. Não exige licença Unity nem secrets de licença.

Para gerar o APK: GitHub → Actions → Godot Android APK → Run workflow. O APK e o ZIP-fonte aparecem em Artifacts somente quando a validação e a exportação terminarem com sucesso.

## Sobre tamanho e conteúdo
O tamanho do APK depende dos recursos reais incluídos e da compressão da exportação. Não adicionamos arquivos vazios ou dados artificiais para atingir uma meta de megabytes. A versão atual usa geometria procedural e materiais gerados em runtime; ainda não contém um pacote de modelos humanos rigados, texturas PBR externas de alta resolução nem gravações reais de hardware. Esses recursos precisam ser adicionados como assets licenciados antes de prometer um APK de 50–100 MB.

## Pastas
- `scenes/`: cenas Godot.
- `scripts/`: lógica de jogo e sistemas.
- `assets/`: identidade visual e futuros recursos 3D/áudio/textura.
- `.github/workflows/`: validação e exportação Android.
- `UnityProject/`: protótipo legado; não é usado pelo build ativo.
