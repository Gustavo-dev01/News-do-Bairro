---
name: "News do Bairro Design System"
description: "Sistema de design comunitário, ágil e confiável para o aplicativo News do Bairro."
---

## Overview

O **News do Bairro** é uma plataforma comunitária hiperlocal focada em transparência, cidadania ativa, utilidade pública e resposta rápida a demandas urbanas. O design combina a sobriedade institucional da gestão pública com a proximidade e o calor das interações comunitárias. O estilo visual é moderno, limpo e direto, enfatizando legibilidade em telas de smartphones sob diversas condições de iluminação natural, com forte presença de cards elevados sutis, cantos arredondados consistentes (12px) e hierarquia tipográfica precisa.

## Colors

A paleta de cores transmite confiabilidade, rapidez e acolhimento comunitário:
- **Azul Petróleo (#1D3557)**: Cor primária institucional que ancora a aplicação, simbolizando segurança, seriedade e confiabilidade cívica.
- **Laranja Vibrante (#E63946)**: Cor secundária e de acento dinâmico, usada estrategicamente para botões de alerta, publicação ativa de ocorrências, chamadas de emergência e estados de urgência.
- **Cinza Claro Off-White (#F8F9FA)**: Fundo limpo que reduz a fadiga visual e destaca os cartões de conteúdo.
- **Superfícies Brancas (#FFFFFF)**: Superfícies elevadas com sombras suaves para isolar ocorrências e opções de interação.
- **Grafite Escuro (#212529)**: Textos de corpo e títulos com alto contraste.
- **Cinza Médio (#6C757D)**: Textos de apoio, metadados de localização e carimbos de data/hora.

```yaml
colors:
  primary: "#1D3557"
  secondary: "#E63946"
  accent: "#E63946"
  background: "#F8F9FA"
  surface: "#FFFFFF"
  text-primary: "#212529"
  text-secondary: "#6C757D"
  success: "#2A9D8F"
  warning: "#E76F51"
  error: "#D90429"
  light:
    primary: "#1D3557"
    on-primary: "#FFFFFF"
    secondary: "#E63946"
    on-secondary: "#111111"
    surface: "#FFFFFF"
    on-surface: "#212529"
    surface-variant: "#F1F3F5"
    on-surface-variant: "#687078"
    outline: "#DEE2E6"
    background: "#F8F9FA"
    on-background: "#212529"
  dark:
    primary: "#8EACCD"
    on-primary: "#10233D"
    secondary: "#FF6B6B"
    on-secondary: "#3A0D12"
    surface: "#1A222D"
    on-surface: "#E9ECEF"
    surface-variant: "#243142"
    on-surface-variant: "#ADB5BD"
    outline: "#3A4B5E"
    background: "#0F1620"
    on-background: "#F8F9FA"
```

## Typography

Utilizamos a família tipográfica **Inter** (Google Fonts) em todos os pesos de interface, garantindo clareza técnica e precisão em legendas, títulos e contadores numéricos.

```yaml
typography:
  headline-xl:
    fontFamily: "Inter"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: -0.4px
  headline-xl-mobile:
    fontFamily: "Inter"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 30px
    letterSpacing: -0.3px
  headline-lg:
    fontFamily: "Inter"
    fontSize: 22px
    fontWeight: 700
    lineHeight: 28px
    letterSpacing: -0.2px
  headline-lg-mobile:
    fontFamily: "Inter"
    fontSize: 20px
    fontWeight: 700
    lineHeight: 26px
    letterSpacing: -0.2px
  headline-md:
    fontFamily: "Inter"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 24px
  subhead-lg:
    fontFamily: "Inter"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
  subhead-md:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
  body-lg:
    fontFamily: "Inter"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
  body-md:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
  body-sm:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 16px
  label-lg:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
  label-md:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
  label-sm:
    fontFamily: "Inter"
    fontSize: 11px
    fontWeight: 500
    lineHeight: 14px
```

## Layout & Spacing

O layout adota uma grade fluida mobile-first com margens laterais de 16px (gutter-md) e espaçamentos múltiplos de 4px e 8px para consistência rítmica e toque ergonômico com alvos mínimos de 48px.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 16px
  gutter-lg: 24px
  gutter-xl: 32px
  section: 24px
  page-margin: 16px
```

## Elevation & Depth

Os elementos de interface utilizam elevação suave por meio de sombras difusas (0 2px 8px rgba(0,0,0,0.06)) e bordas sutis (#DEE2E6) para cartões de conteúdo sobre o fundo off-white. Elementos flutuantes como o Floating Action Button (FAB) e modais usam sombras mais pronunciadas (0 8px 24px rgba(29,53,87,0.18)) para transmitir destaque e separação espacial.

## Shapes

A regra visual central do aplicativo é o raio de borda fixo de 12px (`rounded-md` / 12px) aplicado a botões, cards, campos de entrada, chips e modais, garantindo harmonia visual contínua e amigável.

```yaml
rounded:
  sm: 6px
  DEFAULT: 12px
  md: 12px
  lg: 16px
  xl: 20px
  full: 9999px
```

## Motion & Micro-interaction

As transições são ágeis e objetivas para manter a sensação de rapidez e agilidade comunitária.

```yaml
motion:
  state-change:
    duration: 150ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.16, 1, 0.3, 1)
  surface-exit:
    duration: 160ms
    delay: 0ms
    timingFunction: cubic-bezier(0.4, 0, 1, 1)
```

## Voice & Content Strategy

A linguagem do News do Bairro é prestativa, respeitosa e clara:
- **Tom de voz**: Solidário, institucionalmente confiável, cidadão e resolutivo.
- **Capitalização**: Sentence case em títulos de seções, botões e cartões informativos.
- **Rótulos de ação**: Verbos no infinitivo direcionados ao benefício direto ("Publicar", "Ligar agora", "Apoiar relato", "Votar").
- **Estados Vazios e Notificações**: Textos empáticos e encorajadores como "Nenhuma ocorrência registrada na sua rua ainda. Seja o primeiro a relatar!" ou "Você está em dia com as novidades!".

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html`: `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html`: `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html`: `chip-action`, `chip-input`, `chip-with-icon`
- **Input Field** → `@components/input-field.html`: `input-field-text`, `input-field-icon`
