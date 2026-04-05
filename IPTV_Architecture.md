# IPTV Player for macOS - Architettura dell'Applicazione

## Panoramica
Applicazione nativa macOS per la visualizzazione di contenuti multimediali IPTV (M3U, Xtream Codes).

## Stack Tecnologico Consigliato

### Opzione A: SwiftUI + AVKit (Consigliata)
- **Linguaggio**: Swift 5+
- **UI Framework**: SwiftUI (macOS 11+)
- **Media Playback**: AVKit / AVPlayer
- **Gestione Dati**: CoreData o SwiftData
- **Network**: URLSession, Combine

### Opzione B: Electron (Cross-platform)
- **Framework**: Electron
- **UI**: React/Vue.js
- **Playback**: VLC Web Plugin o HTML5 Video
- **Nota**: Meno performante, più pesante

---

## Struttura del Progetto (SwiftUI)

```
IPTVPlayer/
├── IPTVPlayerApp.swift          # Entry point dell'app
├── Info.plist                   # Configurazione app
├── entitlements                 # Permessi (network, file access)
│
├── Models/
│   ├── Channel.swift            # Modello canale (nome, URL, logo, gruppo)
│   ├── Playlist.swift           # Modello playlist M3U
│   ├── Category.swift           # Categorie (Live, Film, Serie)
│   └── EPGProgram.swift         # Modello guida TV (EPG)
│
├── Views/
│   ├── ContentView.swift        # Vista principale
│   ├── Sidebar/
│   │   ├── PlaylistView.swift   # Lista playlist
│   │   ├── CategoryView.swift   # Liste categorie
│   │   └── ChannelListView.swift # Lista canali filtrata
│   ├── Player/
│   │   ├── PlayerView.swift     # Vista player video
│   │   ├── PlayerControls.swift # Controlli playback
│   │   └── FullScreenPlayer.swift # Player fullscreen
│   ├── Import/
│   │   ├── ImportPlaylistView.swift # Importa M3U/Xtream
│   │   └── AddServerView.swift      # Aggiungi server Xtream
│   └── Settings/
│       ├── SettingsView.swift   # Preferenze
│       └── EPGSettingsView.swift # Config EPG
│
├── ViewModels/
│   ├── AppViewModel.swift       # Stato globale app
│   ├── PlaylistViewModel.swift  # Gestione playlist
│   ├── ChannelViewModel.swift   # Gestione canali
│   └── PlayerViewModel.swift    # Logica player
│
├── Services/
│   ├── M3UParser.swift          # Parser file M3U
│   ├── XtreamService.swift      # API Xtream Codes
│   ├── EPGFetcher.swift         # Download guida TV (XMLTV)
│   ├── NetworkMonitor.swift     # Controllo connessione
│   └── StorageService.swift     # Persistenza dati
│
├── Utilities/
│   ├── Constants.swift          # Costanti app
│   ├── Extensions.swift         # Extension Swift
│   └── Helpers.swift            # Funzioni utility
│
├── Resources/
│   ├── Assets.xcassets          # Immagini, icone, colori
│   ├── Locales/                 # Localizzazioni
│   └── Fonts/                   # Font custom
│
└── Tests/
    ├── ModelTests/
    ├── ParserTests/
    └── ViewModelTests/
```

---

## Componenti Principali

### 1. Parser M3U
- Parsing file `.m3u` e `.m3u8`
- Supporto attributi EXTINF (logo, gruppo, EPG ID)
- Gestione encoding multipli (UTF-8, Latin-1)

### 2. Client Xtream Codes
- Autenticazione API
- Fetch categorie (Live, VOD, Series)
- Fetch canali con pagination
- Supporto token refresh

### 3. Player Video
- **AVPlayer** per streaming HLS (.m3u8)
- Supporto codec: H.264, H.265/HEVC, AAC
- Controlli: Play/Pause, Volume, Fullscreen, Picture-in-Picture
- Selezione tracce audio/sottotitoli
- Buffer management per ridurre lag

### 4. Guida TV (EPG)
- Download XMLTV da URL configurato
- Parsing XML efficiente
- Match canali con EPG ID
- Visualizzazione programma corrente/prossimo

### 5. Gestione Playlist
- Importa da file (drag & drop)
- Importa da URL
- Aggiunta manuale server Xtream
- CRUD playlist (Crea, Leggi, Aggiorna, Elimina)
- Sync iCloud (opzionale)

### 6. UI/UX
- **Sidebar**: Navigazione playlist/categorie
- **Griglia Canali**: Vista thumbnail con logo
- **Lista Canali**: Vista compatta ordinabile
- **Search**: Ricerca rapida canali
- **Favorites**: Preferiti con sincronizzazione
- **Dark Mode**: Supporto nativo macOS

---

## Flusso Utente Principale

```
1. Launch App
   ↓
2. Prima apertura → Onboarding
   - Spiega funzionalità
   - Richiedi permessi (rete, notifiche)
   ↓
3. Importa Playlist
   - Carica file M3U OPPURE
   - Inserisci credenziali Xtream
   ↓
4. Parsing & Download EPG
   - Mostra progresso
   - Gestione errori
   ↓
5. Main Interface
   - Sidebar: Playlist/Categorie
   - Centro: Griglia/Lista canali
   - Click canale → Player
   ↓
6. Playback
   - Avvio stream
   - Controlli overlay
   - PiP supportato
```

---

## Funzionalità MVP (Minimum Viable Product)

### Fase 1 - Core
- [ ] Import file M3U locale
- [ ] Parser M3U base
- [ ] Lista canali semplice
- [ ] Player AVKit con HLS
- [ ] Search canali
- [ ] Dark mode

### Fase 2 - Avanzate
- [ ] Supporto Xtream Codes API
- [ ] Categorie dinamiche
- [ ] EPG (guida TV)
- [ ] Favoriti
- [ ] Recent channels

### Fase 3 - Premium
- [ ] Multi-playlist
- [ ] iCloud sync
- [ ] Parental control
- [ ] Recording (DVR)
- [ ] Chromecast/AirPlay

---

## Requisiti di Sistema

- **macOS**: 11.0 (Big Sur) minimo, consigliato 13.0+
- **Architettura**: Universal (Intel + Apple Silicon)
- **RAM**: Minimo 4GB, consigliato 8GB+
- **Rete**: Connessione internet per streaming

---

## Sicurezza & Privacy

- Nessuno storage di credential in chiaro (Keychain)
- No analytics di terze parti (opzionale)
- Traffico cifrato (HTTPS quando possibile)
- Compliance GDPR per dati utente

---

## Prossimi Passi

1. ✅ Definire architettura (questo documento)
2. Configurare progetto Xcode
3. Implementare modelli dati
4. Sviluppare parser M3U
5. Creare UI base con SwiftUI
6. Integrare AVPlayer
7. Test e ottimizzazioni

---

## Note Tecniche

- Usare `@MainActor` per UI updates
- Implementare `ObservableObject` per ViewModels
- Preferire `async/await` per operazioni async
- Usare `SwiftData` o `CoreData` per persistenza
- Considerare `VideoToolbox` per decoding hardware
