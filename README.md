# OTD — On This Day

Een native iOS-app in Swift/SwiftUI die je fotobibliotheek doorzoekt voor foto's en video's van **deze dag in vroegere jaren** (bijv. 22 december uit 2015, 2017, 2019, ...). Je kunt items selecteren en verwijderen.

## Functies

- Vraagt bij opening volledige toegang tot de fotobibliotheek (met uitlegscherm)
- Doorzoekt alle foto's, video's en Live Photos op dag + maand (over alle jaren)
- Toont resultaten in een verticale tijdlijn, gegroepeerd per jaar
- Meervoudige selectie met visuele feedback en tellert
- Verwijder selectie via `PHAssetChangeRequest.deleteAssets` met bevestigingsdialog
- Lege staten voor: geen resultaten, geen toegang, na verwijdering
- Donkere modus, Dynamic Type, accessibility-labels
- **Privacy**: alles blijft lokaal op het toestel. Geen analytics, geen netwerk.

## Vereisten

- Xcode 15.0+
- iOS 17.0+
- Een Apple ID (gratis kan)

## Bouwinstructies in Xcode

1. Open `OTD.xcodeproj` in Xcode.
2. Selecteer je eigen **Team** (Apple ID) bij `Signing & Capabilities` voor het target `OTD`.
3. Kies een simulator of verbonden iPhone als build destination.
4. Druk op **Cmd+R** om te bouwen en te draaien.

## App op je eigen iPhone zetten (gratis Apple ID)

1. Sluit je iPhone aan via USB en vertrouw de computer.
2. In Xcode: kies je iPhone als **destination** (bovenin, naast de stop/play knoppen).
3. Ga naar `Signing & Capabilities` voor het target `OTD`:
   - Vink **Automatically manage signing** aan.
   - Selecteer je **Team** (je gratis Apple ID).
4. Druk op **Cmd+R**. Xcode bouwt en installeert de app op je telefoon.
5. Ga op je iPhone naar **Instellingen > Algemeen > VPN & Apparaatbeheer**, trust je ontwikkelaarscertificaat.

> **Let op**: Apps die met een gratis Apple ID op een fysiek apparaat worden gezet, **verlopen na 7 dagen**. Na die periode moet je de app opnieuw bouwen en installeren via Xcode. Voor permanent gebruik is een betaald Apple Developer account ($99/jaar) nodig.

## Photo Library Entitlements (Info.plist)

De app gebruikt twee keys in `Info.plist`:

- **`NSPhotoLibraryUsageDescription`** — wordt getoond wanneer de app toegang vraagt tot je fotobibliotheek (lezen). Verplicht voor `PHPhotoLibrary` access.
- **`NSPhotoLibraryAddUsageDescription`** — wordt getoond wanneer de app wil *wijzigen* in je bibliotheek (toevoegen/verwijderen). Verplicht voor `PHAssetChangeRequest` operaties.

Beide keys staan al ingesteld in `OTD/Info.plist` met Nederlandse teksten die je kunt aanpassen.

## Project Structuur

```
OTD/
├── OTDApp.swift              — App entry point
├── Models/
│   └── PhotoAsset.swift      — Datamodellen (PhotoAsset, YearSection)
├── Services/
│   └── PhotoLibraryService.swift — PhotoKit logica (fetch, thumbnail, delete)
├── ViewModels/
│   └── OnThisDayViewModel.swift  — MVVM state management
├── Views/
│   ├── ContentView.swift         — Root view met navigatie en dialogen
│   ├── PermissionExplanationView.swift — Uitleg + toestemming knop
│   ├── OnThisDayTimelineView.swift     — Tijdlijn met jaar-secties en grid
│   ├── PhotoThumbnailView.swift        — Enkelvoudige thumbnail met selectiestaat
│   └── EmptyStateView.swift            — Lege staat component
├── Assets.xcassets/          — App icon en afbeeldingen
└── Info.plist                — Bundel configuratie + photo usage descriptions
```

## Architectuur (MVVM)

- **Model**: `PhotoAsset`, `YearSection`
- **View**: alle bestanden in `Views/`
- **ViewModel**: `OnThisDayViewModel` — beheert state, selectie, loading, deletion
- **Service**: `PhotoLibraryService` — alle PhotoKit interacties (fetch, thumbnail caching, delete)

## Prestaties

- Filtering gebeurt in-memory met `Calendar.dateComponents` voor dag/maand matching.
- Thumbnails worden asynchroon geladen via `PHCachingImageManager` met `.opportunistic` delivery en `isNetworkAccessAllowed = true` voor iCloud-foto's.
- `LazyVGrid` laadt alleen zichtbare thumbnails.
- Requests worden geannuleerd in `onDisappear` om inutile netwerkwerk te voorkomen.

