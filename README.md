# 🐶 Cãozinho Cozy — Tamagotchi & Tarefas

<p align="center">
  <img src="puppy-normal.png" alt="Cãozinho Cozy" width="180" />
</p>

Uma aplicação cozy em estilo pixel/retro que junta um **Tamagotchi** de um cãozinho com uma **lista de tarefas** e progresso diário — tudo guardado localmente no teu dispositivo (`localStorage`).

---

## 📁 Estrutura do Repositório

```text
.
├── index.html                  # Jogo completo (HTML + CSS + JS)
├── puppy-normal.png            # Sprite normal / ícone
├── puppy-happy.png             # Sprite feliz
├── puppy-read.png              # Sprite a ler
├── puppy-sleep.png             # Sprite a dormir
├── macos/                      # App nativa macOS (Swift + WKWebView)
│   ├── main.swift
│   ├── make_icon.swift
│   ├── Info.plist
│   └── build_macos.sh
├── windows/                    # App nativa Windows (.NET 8 + WebView2)
│   ├── CaozinhoCozy.csproj
│   ├── Program.cs
│   └── app.ico
└── .github/workflows/
    └── build.yml               # Compilação automática para macOS e Windows
```

---

## 🌐 Jogar no Browser (ou GitHub Pages)

Podes abrir o ficheiro `index.html` diretamente no browser, ou ativar o **GitHub Pages** neste repositório:
1. Vai a **Settings → Pages** no GitHub.
2. Em **Source**, escolhe `Deploy from a branch` → `main` (pasta `/ (root)`).
3. Abre o link gerado — no **Windows (Edge/Chrome)** podes clicar em *Aplicações → Instalar este site como aplicação* para o usar como app de secretária.

---

## 🍎 Compilar App Nativa para macOS

Requer apenas o Xcode Command Line Tools (`swiftc`, já incluído no macOS):

```bash
chmod +x macos/build_macos.sh
./macos/build_macos.sh
```

A app `Cãozinho Cozy.app` (com o ícone do cãozinho) será criada na pasta `dist/`.

---

## 🪟 Compilar App Nativa para Windows

Requer o [.NET 8 SDK](https://dotnet.microsoft.com/download) e o **Microsoft Edge WebView2** (já incluído no Windows 10/11):

```powershell
dotnet publish windows/CaozinhoCozy.csproj -c Release -r win-x64 --self-contained false -o dist/windows
```

Depois basta abrir `dist/windows/CaozinhoCozy.exe`.

> **Dica:** Ao fazeres push para o GitHub, o workflow em `.github/workflows/build.yml` compila automaticamente as versões **macOS** e **Windows** no separador **Actions**!
