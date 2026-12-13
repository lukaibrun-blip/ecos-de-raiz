# Ecos de Raiz

RPG 2D top-down em pixel art, com batalhas por turnos (LUTAR, AGIR, ITEM, MERCY), desvio de projéteis, três rotas (pacifista, neutra, genocida) e vários finais. Roda no navegador, sem build, sem dependências.

## Jogar

Abra `index.html` no navegador, ou use a preview do projeto. Nada precisa ser instalado.

- **PC:** setas/WASD para andar, `Z` confirma, `X` cancela/corre, `C` menu.
- **Celular:** analógico virtual à esquerda e botões Z / X / C à direita. Gire para o modo deitado.
- O save fica no `localStorage` do navegador (menu `C` → Salvar).

## Downloads (APK / IPA)

Cada push na `main` dispara o workflow [Build APK / IPA](.github/workflows/build.yml), que compila os dois pacotes com Cordova e publica um release:

- **Android** — `EcosDeRaiz-1.0.0.apk` (assinado em modo debug, instala direto com "fontes desconhecidas" liberado).
- **iOS** — `EcosDeRaiz-1.0.0-unsigned.ipa` (compilado sem assinatura pela CI; para instalar no iPhone é preciso re-assinar com Sideloadly, AltStore ou Xcode e uma conta Apple).

Pacotes ficam em **Releases** do repositório.

## Estrutura

```
index.html              o jogo inteiro (canvas 2D, sem assets externos)
assets/icon.png         ícone do jogo
mobile/config.xml       projeto Cordova que embrulha o index.html
.github/workflows/      build do APK e do IPA + release automático
```

## Build local (opcional)

```bash
npm install -g cordova@12
cd mobile
mkdir -p www && cp ../index.html www/ && cp -r ../assets www/
cordova platform add android
cordova build android
```

Para iOS o build precisa de macOS com Xcode.
