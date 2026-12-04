# News do Bairro — Arquitetura de Implementação em Flutter

Documentação técnica e guia de engenharia para o desenvolvimento do aplicativo **News do Bairro** utilizando **Flutter** (Material 3), com base no Design System (@node_6117731698288673413) e no fluxo de 14 telas validado no canvas.

---

## 1. Dependências Principais (`pubspec.yaml`)

```yaml
name: news_do_bairro
description: Plataforma comunitária hiperlocal de zeladoria urbana e engajamento cidadão.
version: 1.0.0+1
environment:
  sdk: ">=3.2.0 <4.0.0"

dependencies:
  flutter:
    sdk: flutter
  # Tipografia oficial
  google_fonts: ^6.1.0
  # Ícones oficiais Material Symbols
  material_symbols_icons: ^0.18.0
  # Navegação declarativa
  go_router: ^13.0.0
  # Gerência de estado recomendada
  flutter_riverpod: ^2.4.9
  # Mapas hiperlocais
  flutter_map: ^6.1.0
  latlong2: ^0.9.0
  # Localização & GPS
  geolocator: ^10.1.0
  # Câmera e Fotos
  image_picker: ^1.0.7
  # Compartilhamento & Links
  share_plus: ^7.2.1
  url_launcher: ^6.2.2
  # Armazenamento local / offline
  shared_preferences: ^2.2.2
```

---

## 2. Tema Global & Tokens de Design (`lib/core/theme/app_theme.dart`)

Alinhamento com @node_6117731698288673413:
- **Primary**: `#1D3557` (Azul Petróleo)
- **Secondary / Accent**: `#E63946` (Laranja Vibrante)
- **Background**: `#F8F9FA`
- **Surface**: `#FFFFFF`
- **Border Radius Padrão**: `12.0` (`BorderRadius.circular(12)`)
- **Altura dos Botões de Ação**: `48.0`

```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color primary = Color(0xFF1D3557);
  static const Color secondary = Color(0xFFE63946);
  static const Color accent = Color(0xFFE63946);
  static const Color background = Color(0xFFF8F9FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F3F5);
  static const Color outline = Color(0xFFDEE2E6);
  
  static const Color textPrimary = Color(0xFF212529);
  static const Color textSecondary = Color(0xFF6C757D);
  
  static const Color success = Color(0xFF2A9D8F);
  static const Color warning = Color(0xFFE76F51);
  static const Color error = Color(0xFFD90429);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.secondary,
        onSecondary: Colors.white,
        error: AppColors.error,
        onError: Colors.white,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: GoogleFonts.interTextTheme().copyWith(
        headlineLarge: GoogleFonts.inter(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
          letterSpacing: -0.3,
        ),
        headlineMedium: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
        titleMedium: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.textPrimary,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary,
        ),
      ),
      cardTheme: CardTheme(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.outline, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }
}
```

---

## 3. Estrutura de Pastas do Projeto Flutter

```
lib/
├── core/
│   ├── theme/
│   │   └── app_theme.dart
│   ├── router/
│   │   └── app_router.dart
│   └── network/
│       └── connectivity_listener.dart
├── shared/
│   └── widgets/
│       ├── app_button.dart
│       ├── app_card.dart
│       ├── app_chip.dart
│       ├── app_text_field.dart
│       └── skeleton_loader.dart
├── features/
│   ├── auth/
│   │   └── presentation/login_screen.dart           # Tela 1 (@node_16787299613679672734)
│   ├── occurrences/
│   │   ├── presentation/
│   │   │   ├── occurrences_feed_screen.dart        # Tela 2 (@node_6395795622057829033)
│   │   │   ├── map_feed_screen.dart                 # Tela 3 (@node_12697654578650351443)
│   │   │   ├── create_occurrence_screen.dart       # Tela 4 (@node_13892182504415364717)
│   │   │   ├── occurrence_detail_screen.dart       # Tela 10 (@node_7240072775632036083)
│   │   │   ├── occurrence_route_screen.dart        # Tela 13 (@node_17034234781963912617)
│   │   │   └── submission_success_screen.dart       # Tela 14 (@node_10317765083952959330)
│   ├── announcements/
│   │   └── presentation/
│   │       └── create_announcement_screen.dart     # Tela 5 (@node_5870636031248962872)
│   ├── polls/
│   │   └── presentation/
│   │       ├── citizen_polls_screen.dart           # Tela 6 (@node_16347939160347299680)
│   │       └── poll_detail_screen.dart             # Tela 11 (@node_12384647070964484878)
│   ├── emergency/
│   │   └── presentation/
│   │       └── useful_contacts_screen.dart         # Tela 7 (@node_14969789772686631588)
│   ├── profile/
│   │   └── presentation/
│   │       ├── user_profile_screen.dart            # Tela 8 (@node_6155935770556562623)
│   │       └── edit_profile_screen.dart            # Tela 12 (@node_16591499803719884676)
│   └── notifications/
│       └── presentation/
│           └── notifications_center_screen.dart    # Tela 9 (@node_3977205525243560602)
└── main.dart
```

---

## 4. Tabela de Rotas com `GoRouter` (`lib/core/router/app_router.dart`)

| Rota | Tela Canvas | Descrição |
|---|---|---|
| `/login` | @node_16787299613679672734 | Login com celular, SMS e seleção de bairro |
| `/ocorrencias` | @node_6395795622057829033 | Feed de relatos com filtros, comentários e exclusão |
| `/mapa` | @node_12697654578650351443 | Mapa interativo com pins filtráveis e raio em km |
| `/criar-ocorrencia`| @node_13892182504415364717 | Formulário com fotos, GPS e toggle de anonimato |
| `/criar-aviso` | @node_5870636031248962872 | Publicação em texto com categorias de ação |
| `/enquetes` | @node_16347939160347299680 | Votação cívica participativa |
| `/enquete/:id` | @node_12384647070964484878 | Detalhes e comentários de voto |
| `/emergencia` | @node_14969789772686631588 | Telefones úteis com discagem direta |
| `/perfil` | @node_6155935770556562623 | Estatísticas do morador e preferências |
| `/editar-perfil` | @node_16591499803719884676 | Alteração de dados cadastrais |
| `/notificacoes` | @node_3977205525243560602 | Alertas de status e reuniões do bairro |
| `/ocorrencia/:id`| @node_7240072775632036083 | Linha do tempo oficial e comentários |
| `/rota/:id` | @node_17034234781963912617 | Trajeto a pé ou de carro até o local |
| `/sucesso-envio` | @node_10317765083952959330 | Protocolo com código e tempo de resposta |

---

## 5. Próximos Passos
1. Geração dos arquivos de modelo e telas em Dart dentro do diretório `lib/`.
2. Criação do arquivo `main.dart` com execução pronta para `flutter run`.
