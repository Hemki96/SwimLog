# SwimLog Pro

Eine professionelle **offline-first** iOS-App für Schwimmtrainer zur Trainingsdokumentation und -analyse. Entwickelt mit SwiftUI und SwiftData für optimale Performance und DSGVO-Konformität.

## 🎯 Kurzbeschreibung

SwimLog Pro ermöglicht es Schwimmtrainern, Trainingseinheiten strukturiert zu dokumentieren, Athleten und Teams zu verwalten, sowie detaillierte Analysen und Berichte zu erstellen. Die App arbeitet offline-first und bietet umfassende Export-Funktionen für professionelle Berichterstattung.

## 🏊‍♂️ Features

### MVP Features (v1.0)
- **Athleten- & Teamverwaltung**: Vollständige Verwaltung von Schwimmern und Teams
- **Session-Management**: Erstellung und Verwaltung von Trainingssessions
- **Set-Tracking**: Detaillierte Aufzeichnung von Trainingssets mit allen relevanten Metadaten
- **Anwesenheitsverfolgung**: Tracking der Teilnahme an Trainings
- **Zeiten & Splits**: Aufzeichnung von Zwischenzeiten und Splits
- **RPE & Session-Load**: Rate of Perceived Exertion und Belastungsberechnung
- **Notizen**: Kategorisierte Notizen zu Athleten und Sessions

### Dashboard & Analytics
- **Weekly Volume**: Wöchentliche Trainingsvolumen-Analyse
- **Zone Distribution**: Verteilung der Trainingszonen (Pie-Chart)
- **RPE Trend**: Entwicklung der wahrgenommenen Belastung (Line-Chart)
- **Attendance Rate**: Anwesenheitsquoten (Bar-Chart)
- **PB Rate**: Personal Best Rate Tracking
- **Filter**: Nach Athlet, Team und Zeitraum

### Export-Funktionen
- **CSV-Export**: Sessions, Sets und Anwesenheitsdaten
- **PDF-Export**: Dashboard-Berichte mit PDFKit
- **DSGVO-konform**: Datenschutzkonforme Datenverarbeitung

## 🏗️ Architektur

### Technologie-Stack
- **SwiftUI**: Moderne UI-Framework
- **SwiftData**: Offline-first Datenpersistierung
- **Charts**: Native iOS-Charting
- **PDFKit**: PDF-Generierung
- **CloudKit**: Cloud-Synchronisation (geplant)

### Architekturüberblick

Die App folgt einer **modularen MVVM-Architektur** mit klarer Trennung von Daten, Business Logic und UI:

```
SwimLog/
├── Models/           # SwiftData-Entitäten (Datenmodell)
├── Services/         # Business Logic (Analytics, Export, Seed)
├── Features/         # Feature-spezifische Views
│   └── Dashboard/    # Dashboard-Feature
│       └── Charts/   # Chart-Komponenten
├── Utils/           # Hilfsfunktionen
└── Exports/         # Export-Funktionalität
```

**Technologie-Stack:**
- **SwiftUI**: Moderne, deklarative UI
- **SwiftData**: Offline-first Datenpersistierung
- **Charts**: Native iOS-Charting
- **PDFKit**: PDF-Generierung
- **Async/Await**: Nicht-blockierende Operationen

### Datenmodell
- **Athlete**: Athleten mit persönlichen Daten und PBs
- **Team**: Teams mit Athleten-Zuordnung
- **Session**: Trainingssessions mit Sets
- **Set**: Einzelne Trainingssets mit Metadaten
- **Attendance**: Anwesenheitsverfolgung
- **Split**: Zwischenzeiten und Splits
- **Note**: Kategorisierte Notizen

## 🚀 Installation & Setup

### Voraussetzungen
- Xcode 15.0+
- iOS 17.0+
- Swift 5.9+

### Build-Schritte

#### Voraussetzungen
- **Xcode 15.0+** (für iOS 17.0+ Support)
- **iOS 17.0+** (für SwiftData und Charts)
- **Swift 5.9+** (für moderne Swift-Features)

#### Installation
1. **Repository klonen**
   ```bash
   git clone https://github.com/your-username/SwimLog.git
   cd SwimLog
   ```

2. **Projekt öffnen**
   ```bash
   open SwimLog.xcodeproj
   ```

3. **Build & Run**
   - Simulator oder Gerät auswählen
   - `Cmd + R` für Build & Run
   - Demo-Daten werden automatisch geladen

#### Troubleshooting
- **SwiftData-Fehler**: iOS 17.0+ Simulator verwenden
- **Charts-Fehler**: Xcode 15.0+ erforderlich
- **Build-Fehler**: `Product > Clean Build Folder`

### Demo-Daten
Die App lädt automatisch Demo-Daten beim ersten Start:
- 4 Athleten mit verschiedenen Disziplinen
- 2 Teams (Competitive & Recreational)
- 4 Wochen Trainingsdaten
- Anwesenheits- und Notizdaten

## 📊 Dashboard-Features

### Filter-Optionen
- **Athlet**: Filterung nach einzelnen Athleten
- **Team**: Filterung nach Teams
- **Zeitraum**: Vordefinierte Zeiträume (1-12 Wochen)
- **Private Daten**: Ein-/Ausschluss privater Notizen

### Visualisierungen
- **Bar-Charts**: Weekly Volume, Attendance Rate, PB Rate
- **Pie-Chart**: Zone Distribution
- **Line-Chart**: RPE Trend
- **Summary Cards**: Übersichtskarten mit Key Metrics

### Export-Funktionen
- **CSV-Export**: Strukturierte Datenexporte
- **PDF-Export**: Professionelle Berichte
- **Share-Funktionalität**: Teilen über iOS-Share-Sheet

## 🔧 Performance

### Optimierungen
- **Offline-first**: SwiftData für lokale Persistierung
- **Lazy Loading**: Effiziente Datenladung
- **Async/Await**: Nicht-blockierende UI
- **Memory Management**: Optimierte Speichernutzung

### Ziel-Performance
- **<150ms**: Interaktionszeiten
- **Flüssige UI**: 60fps Animationen
- **Schnelle Charts**: Optimierte Chart-Rendering

## 📱 UI/UX

### Design-Prinzipien
- **Modern**: iOS 17 Design Language
- **Intuitiv**: Benutzerfreundliche Navigation
- **Responsive**: iPad-optimiertes Layout
- **Accessible**: Barrierefreie Bedienung

### Layout
- **Tab-Navigation**: Hauptfunktionen über Tabs
- **Dashboard**: Übersichtliche Analytics
- **Session-Editor**: Liste links, Detail rechts (iPad)
- **Große Timer**: Gut lesbare Zeitanzeigen

## 🔒 Datenschutz & Compliance

### DSGVO-Konformität
- **Offline-First**: Alle Daten werden lokal auf dem Gerät gespeichert
- **Opt-in Cloud-Sync**: CloudKit-Synchronisation nur nach expliziter Zustimmung
- **Datenkontrolle**: Vollständiger Export aller Daten in strukturierten Formaten
- **Löschfunktion**: Recht auf Vergessenwerden mit vollständiger Datenlöschung
- **Datenminimierung**: Nur notwendige Daten werden erhoben und verarbeitet

### Datensicherheit
- **Lokale Verschlüsselung**: SwiftData mit iOS-Standard-Verschlüsselung
- **Keine Cloud-Daten**: Standardmäßig keine Datenübertragung
- **Transparente Verarbeitung**: Klare Dokumentation der Datenverarbeitung
- **Benutzerkontrolle**: Vollständige Kontrolle über alle gespeicherten Daten

### Compliance-Features
- **Datenexport**: CSV/PDF-Export aller persönlichen Daten
- **Backup-Kontrolle**: Benutzer entscheidet über iCloud-Backup
- **Anonymisierung**: Option zur Anonymisierung von Daten
- **Audit-Trail**: Protokollierung aller Datenzugriffe (optional)

## 🧪 Testing

### Test-Strategie
- **Unit Tests**: Business Logic
- **UI Tests**: User Interface
- **Integration Tests**: Datenfluss
- **Performance Tests**: Ladezeiten

### Test-Coverage
- Services: 90%+
- Models: 85%+
- Views: 70%+

## 🗓️ Roadmap (12 Wochen)

### Woche 1-2: MVP Foundation ✅
- [x] SwiftData-Models (Athlete, Team, Session, Set, etc.)
- [x] Basis-UI mit Tab-Navigation
- [x] Dashboard mit Charts
- [x] Export-Funktionen (CSV/PDF)

### Woche 3-4: Core Features
- [ ] Session-Editor (Liste + Detail)
- [ ] Set-Management mit Timer
- [ ] Anwesenheits-Tracking
- [ ] Notizen-System

### Woche 5-6: Athleten & Teams
- [ ] Athleten-Verwaltung
- [ ] Team-Management
- [ ] Personal Best Tracking
- [ ] Profil-Bilder

### Woche 7-8: Analytics & Reports
- [ ] Erweiterte Dashboard-Filter
- [ ] Custom Date Ranges
- [ ] Performance-Trends
- [ ] Export-Optimierung

### Woche 9-10: Templates & Workflow
- [ ] Set-Templates
- [ ] Session-Templates
- [ ] Workflow-Optimierung
- [ ] Batch-Operations

### Woche 11-12: Polish & Launch
- [ ] UI/UX-Verfeinerung
- [ ] Performance-Optimierung
- [ ] Testing & Bugfixes
- [ ] App Store Preparation

### Future Releases
- **v1.1**: CloudKit-Sync, Advanced Analytics
- **v1.2**: Multi-User, Team-Communication
- **v2.0**: Web-Dashboard, API-Integration

## 🤝 Contributing

### Entwicklung
1. Fork erstellen
2. Feature-Branch erstellen
3. Änderungen committen
4. Pull Request erstellen

### Code-Standards
- **SwiftLint**: Code-Qualität
- **Documentation**: Kommentierte APIs
- **Tests**: Neue Features testen
- **Performance**: Performance-Impact prüfen

## 📄 Lizenz

MIT License - siehe [LICENSE](LICENSE) für Details.

## 📞 Support & Community

- **Issues**: [GitHub Issues](https://github.com/your-username/SwimLog/issues) für Bugs & Features
- **Documentation**: Umfassende Inline-Dokumentation im Code
- **Community**: [GitHub Discussions](https://github.com/your-username/SwimLog/discussions) für Fragen
- **Wiki**: Detaillierte Projekt-Dokumentation
- **Contributing**: Siehe [CONTRIBUTING.md](CONTRIBUTING.md) für Entwicklungsrichtlinien

---

**SwimLog Pro** - Professionelle Trainingsdokumentation für Schwimmtrainer 🏊‍♂️
