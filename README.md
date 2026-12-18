# PC MASTER SIMULATOR — Unity Edition
**TOMÁS ESTÚDIO • CONSERTE • MONTE • EVOLUA**

Este repositório está migrando de Godot para **Unity 6.3 LTS (6000.3.0f1)**. O projeto Unity fica em `UnityProject/`; os arquivos antigos de Godot permanecem temporariamente no histórico do repositório para não perder a implementação anterior.

## Sistemas na nova base Unity
- Loja 3D procedural em primeira pessoa, com movimento por teclado e controles de toque.
- Clientes que caminham até o balcão e aguardam atendimento.
- Técnicos contratáveis, peças 3D separadas e interativas na bancada.
- Remoção/reinstalação, diagnóstico e compatibilidade CPU/placa-mãe.
- Catálogo de peças, saldo, pagamentos, reputação, experiência e salvamento local.
- Pesquisa tecnológica em ciclos de cinco anos, de 2025 até 2080.
- Expansão da assistência com novas bancadas.

## Abrir no Unity
Abra a pasta `UnityProject` no Unity Hub usando a versão indicada em `ProjectSettings/ProjectVersion.txt`. A cena inicial é criada automaticamente pelo Editor; também pode executar **PC Master > Generate Main Scene** e pressionar Play.

## APK via GitHub Actions
O workflow empacota o projeto-fonte ZIP. Para habilitar a compilação Android, configure a secret `UNITY_LICENSE` com a licença do Unity e a variável `UNITY_BUILD_ENABLED=true`. Sem a licença Unity, o workflow entrega o ZIP-fonte e não finge que gerou APK.

## Conteúdo e tamanho
A base procedural usa geometria e materiais gerados em tempo de execução. O APK não é artificialmente inflado. Para chegar a 50–100 MB com conteúdo real, ainda precisam ser adicionados modelos humanos rigados, modelos detalhados de hardware, texturas e gravações de áudio licenciadas; esses arquivos não estão presentes na pasta de assets atual.

Os arquivos originais de identidade visual `game_icon.svg` e `studio_mark.svg` também são preservados em `UnityProject/Assets/Branding/`.
