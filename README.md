# uFood 🍽️

> **Alimente o sujeito, não o sintoma.**

Diário alimentar e emocional baseado em psicanálise (Freud/Lacan) e Comer Intuitivo.

## 📱 Sobre

uFood é um aplicativo que vai além de um simples diário alimentar. Ele integra registros de comida e sentimentos em uma **Timeline Diária** unificada, permitindo visualizar a relação de causa e efeito entre emoções e comportamento alimentar.

## 🎯 Filosofia

- **Zero calorias**: Sem contagem de calorias, gramas ou macros
- **Zero peso**: Sem registro de peso corporal
- **Qualificação, não quantificação**: Foco na experiência, não nos números
- **Privacidade total**: Todos os dados ficam localmente no dispositivo

## 🏗️ Arquitetura

- **Flutter** - Framework UI multiplataforma
- **SQLite** - Banco de dados local
- **Provider** - Gerenciamento de estado

## 📁 Estrutura do Projeto

```
lib/
├── core/
│   ├── constants/
│   │   ├── app_colors.dart      # Paleta de cores
│   │   └── app_strings.dart     # Strings do app
│   └── theme/
│       └── app_theme.dart       # Tema dark mode
├── data/
│   ├── database/
│   │   └── database_helper.dart # Configuração SQLite
│   ├── models/
│   │   ├── event.dart           # Modelo de Evento
│   │   └── tag.dart             # Modelo de Tag
│   └── repositories/
│       └── event_repository.dart # Repositório de eventos
├── providers/
│   ├── events_provider.dart     # Estado dos eventos
│   └── analytics_provider.dart  # Estado das análises
├── ui/
│   ├── screens/
│   │   ├── home_screen.dart          # Tela principal
│   │   ├── timeline_screen.dart      # Timeline do dia
│   │   ├── food_record_screen.dart   # Registro alimentar
│   │   ├── feeling_record_screen.dart # Registro emocional
│   │   ├── sos_screen.dart           # Botão SOS
│   │   └── analytics_screen.dart     # Analytics
│   └── widgets/
│       ├── event_card.dart           # Card de evento
│       ├── date_navigator.dart       # Navegador de datas
│       ├── context_tag_selector.dart # Seletor de tags
│       ├── sensory_scale.dart        # Escalas sensoriais
│       └── hunger_type_selector.dart # Triagem da fome
└── main.dart
```

## 🚀 Como Executar

1. Certifique-se de ter o Flutter instalado
2. Clone o repositório
3. Execute:

```bash
flutter pub get
flutter run
```

## 📲 Funcionalidades

### 🎙️ Módulo 1: Inventário do Dia
- **Registro Alimentar**: Descrição, foto, tags de contexto, escalas de sabor e saciedade
- **Registro Emocional**: Voice-to-text, categorização de fome (corpo/coração/compulsão)

### 📅 Módulo 2: Timeline
- Feed cronológico do dia
- Visualização de eventos ordenados por hora
- Navegação entre dias

### 🚨 Módulo 3: Intervenção (SOS)
- Timer de elaboração (3 minutos)
- Frases reflexivas ("Significantes Mestres")
- Guia de respiração

### 🪞 Módulo 4: O Espelho (Analytics)
- Nuvem de Significantes (palavras frequentes)
- Calendário de Humor

## 🎨 Design

- **Dark Mode**: Tema escuro padrão
- **Cores**: Roxo profundo, Azul petróleo, Cinza chumbo
- **Tipografia**: Inter (Google Fonts)
- **Haptic Feedback**: Vibração suave em interações

## ℹ️ Conceitos

O app é baseado em conceitos da psicanálise e do Comer Intuitivo:

- **Alimente o sujeito**: Propõe alimentar quem você é de verdade — o sujeito — e não o sintoma
- **Nuvem de Significantes**: Revela padrões e temas recorrentes na sua relação com a comida
- **Calendário de Humor**: Visão mensal das emoções para identificar ciclos
- **Fome do Corpo, Coração e Id**: Três tipos de fome baseados em Freud (fisiológica, emocional e pulsional)
- **A Cura pela Fala**: Colocar em palavras aquilo que sentimos tem efeito terapêutico

## 👩‍💻 Desenvolvimento

Desenvolvido por **cheri-hub**

## 📄 Licença

Projeto open source — contribuições são bem-vindas!
