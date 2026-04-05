# LuxeTV - IPTV Player per macOS

**High Fashion UI/UX • Moderno • Elegante • Intuitivo**

## 🎨 Filosofia di Design

LuxeTV ridefinisce l'esperienza IPTV con un'estetica "high fashion" ispirata a Netflix:
- **Minimalismo elegante**: spazi bianchi, tipografia raffinata
- **Dark theme premium**: nero profondo con accenti oro
- **Micro-interazioni fluide**: animazioni sofisticate
- **Contenuti al centro**: interfaccia immersiva che scompare

## 🏗️ Architettura del Progetto

```
LuxeTV/
├── Package.swift                 # Swift Package Manager config
├── Sources/LuxeTV/
│   ├── LuxeTVApp.swift          # Entry point dell'app
│   ├── Models/
│   │   └── Models.swift         # Channel, Category, Playlist, Program
│   ├── Views/
│   │   └── Screens/
│   │       └── ContentView.swift    # UI principale
│   ├── ViewModels/
│   │   └── PlaylistViewModel.swift  # State management
│   ├── Services/
│   │   └── M3UParser.swift      # Parser M3U/M3U8
│   ├── Extensions/
│   │   └── Theme.swift          # Design system (colori, typography, spacing)
│   └── Resources/               # Asset e risorse
└── Tests/
    └── LuxeTVTests/             # Unit tests
```

## 🎯 Features Implementate

### Core
- ✅ **Parser M3U/M3U8** completo con supporto attributi (tvg-logo, group-title, tvg-id)
- ✅ **Modelli dati** Swift type-safe (Channel, Category, Playlist, Program)
- ✅ **Design System** "High Fashion" con palette colori luxury
- ✅ **UI Netflix-style** con sidebar categorie e griglia canali
- ✅ **Ricerca istantanea** dei canali
- ✅ **Animazioni fluide** con spring physics
- ✅ **Dark mode** elegante nativa

### UI Components
- **Welcome Screen** animata con onboarding minimale
- **Sidebar laterale** con lista categorie e contatore canali
- **Channel Grid** responsive con card hover effects
- **Player Overlay** con controlli minimali
- **Import Playlist Sheet** per aggiungere nuove playlist

### UX Excellence
- Transizioni smooth tra stati
- Loading states con skeleton placeholders
- Error handling user-friendly
- Keyboard shortcuts (⌘N per nuova playlist)
- Hover effects sofisticati

## 🚀 Prossimi Step

### MVP (Priorità Alta)
1. **AVPlayer Integration** - Riproduzione video reale con AVKit
2. **Fullscreen Mode** - Supporto fullscreen nativo
3. **Playlist Persistence** - Salvataggio playlist in UserDefaults/CoreData
4. **Drag & Drop** - Importa file M3U tramite drag
5. **Remote URL Support** - Fetch da URL remoti con timeout

### Features Premium
- **EPG Guide** - Guida TV elettronica con XMLTV
- **Favorites System** - Preferiti e watchlist
- **Recent Channels** - Cronologia riproduzione
- **Multi-Playlist** - Gestione multiple playlist
- **Search Globale** - Ricerca avanzata con filtri
- **Chromecast/AirPlay** - Casting support
- **PIP Mode** - Picture in Picture

## 🛠️ Stack Tecnologico

- **Linguaggio**: Swift 5.9+
- **Framework**: SwiftUI + AVKit
- **Deployment Target**: macOS 13.0+
- **Architecture**: MVVM (Model-View-ViewModel)
- **Package Manager**: Swift Package Manager

## 📦 Installazione & Build

### Requisiti
- macOS 13.0 o successivo
- Xcode 15.0+
- Swift 5.9+

### Build da Terminale
```bash
cd LuxeTV
swift build
```

### Apri in Xcode
```bash
open LuxeTV.xcodeproj
# O crea nuovo progetto Xcode e importa i file
```

## 🎨 Design Tokens

### Color Palette
```swift
.luxeBlack = #0A0A0A      // Background primario
.luxeCharcoal = #141414   // Background secondario
.luxeGold = #D4AF37       // Accento luxury
.luxeWhite = #FAFAFA      // Testo primario
```

### Typography
- Large Title: 48pt Light
- Title: 34pt Regular
- Body: 17pt Regular
- Tracking generoso per eleganza

### Spacing Scale
- xs: 4pt | sm: 8pt | md: 16pt | lg: 24pt | xl: 32pt | xxl: 48pt

## 📝 Note di Sviluppo

### Best Practices Seguite
- Codice modulare e componibile
- Separation of concerns (MVVM)
- Type safety con struct immutabili
- Animazioni dichiarative
- Accessibilità base (VoiceOver ready)

### TODO Immediate
- [ ] Fix M3UParser regex per edge cases
- [ ] Aggiungere caching immagini logo
- [ ] Implementare retry logic per stream falliti
- [ ] Aggiungere loading skeletons
- [ ] Test con playlist reali grandi (1000+ canali)

## 📄 License

MIT License - Vedere LICENSE file

---

**LuxeTV** - Where IPTV meets High Fashion ✨
