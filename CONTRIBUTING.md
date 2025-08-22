# Contributing to SwimLog Pro

Vielen Dank für Ihr Interesse an der Entwicklung von SwimLog Pro! 🏊‍♂️

## 🚀 Schnellstart

### Voraussetzungen
- Xcode 15.0+
- iOS 17.0+
- Swift 5.9+
- Git

### Setup
1. Repository forken
2. Lokal klonen: `git clone https://github.com/YOUR_USERNAME/SwimLog.git`
3. Branch erstellen: `git checkout -b feature/your-feature-name`
4. Änderungen entwickeln
5. Tests ausführen
6. Commit & Push
7. Pull Request erstellen

## 📋 Entwicklungsworkflow

### Branch-Naming
- `feature/feature-name` - Neue Features
- `bugfix/bug-description` - Bugfixes
- `hotfix/urgent-fix` - Dringende Fixes
- `docs/documentation-update` - Dokumentation

### Commit-Messages
```
feat: add new dashboard chart
fix: resolve memory leak in analytics service
docs: update README with new features
test: add unit tests for export service
refactor: improve chart performance
```

### Code-Standards
- **SwiftLint** für Code-Qualität
- **SwiftFormat** für konsistente Formatierung
- **Documentation** für öffentliche APIs
- **Tests** für neue Features (mind. 80% Coverage)

## 🧪 Testing

### Unit Tests
```bash
# Alle Tests ausführen
xcodebuild test -scheme SwimLog -destination 'platform=iOS Simulator,name=iPhone 15'

# Spezifische Tests
xcodebuild test -scheme SwimLog -only-testing:SwimLogTests/AnalyticsServiceTests
```

### UI Tests
```bash
xcodebuild test -scheme SwimLog -only-testing:SwimLogUITests
```

### Performance Tests
- Ladezeiten < 150ms für UI-Interaktionen
- Memory Usage < 100MB
- Battery Impact minimieren

## 📱 UI/UX Guidelines

### Design-Prinzipien
- **iOS 17 Design Language** befolgen
- **Accessibility** für alle Nutzer
- **Responsive Design** für iPhone & iPad
- **Dark Mode** Support

### Komponenten
- Wiederverwendbare SwiftUI-Komponenten
- Konsistente Farben und Typografie
- Intuitive Navigation

## 🔒 Datenschutz

### DSGVO-Compliance
- **Lokale Speicherung** bevorzugen
- **Opt-in** für Cloud-Sync
- **Datenminimierung** praktizieren
- **Löschfunktionen** implementieren

### Sicherheit
- **Keine sensiblen Daten** in Logs
- **Verschlüsselung** für Cloud-Daten
- **Secure Coding** Praktiken

## 📝 Pull Request Checklist

- [ ] Code folgt Style-Guide
- [ ] Tests hinzugefügt/aktualisiert
- [ ] Dokumentation aktualisiert
- [ ] Performance getestet
- [ ] Accessibility geprüft
- [ ] Dark Mode getestet
- [ ] iPad-Layout geprüft

## 🐛 Bug Reports

### Bug Report Template
```
**Beschreibung:**
Kurze Beschreibung des Problems

**Schritte zur Reproduktion:**
1. Öffne App
2. Gehe zu...
3. Klicke auf...
4. Fehler tritt auf

**Erwartetes Verhalten:**
Was sollte passieren

**Tatsächliches Verhalten:**
Was passiert tatsächlich

**Umgebung:**
- iOS Version: 17.0
- Gerät: iPhone 15
- App Version: 1.0.0

**Screenshots:**
Falls relevant
```

## 💡 Feature Requests

### Feature Request Template
```
**Feature-Beschreibung:**
Kurze Beschreibung des gewünschten Features

**Use Case:**
Warum wird dieses Feature benötigt

**Mockups/Screenshots:**
Falls verfügbar

**Alternativen:**
Bereits vorhandene Lösungen
```

## 📞 Support

- **Issues**: GitHub Issues für Bugs & Features
- **Discussions**: GitHub Discussions für Fragen
- **Wiki**: Projekt-Dokumentation

## 📄 Lizenz

Mit dem Beitrag zu diesem Projekt stimmen Sie zu, dass Ihre Änderungen unter der MIT-Lizenz veröffentlicht werden.

---

**Vielen Dank für Ihre Beiträge!** 🏊‍♂️✨
