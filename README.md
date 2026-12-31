# SplitSmart — Smart Group Expense Splitter

SplitSmart is a full-stack **Flutter + Serverpod** group expense-splitting application designed for friends, roommates, trips, and office lunches.

It combines a shared real-time PostgreSQL ledger, intelligent debt simplification, AI-powered receipt scanning, a voice AI command agent, live group chat, and automated transactional email notifications.

---

## 🚀 Live Deployment

**Hosted on Serverpod Cloud**

| Service | URL |
|---|---|
| 🌐 Web Application | [Open SplitSmart](https://splitsmart.serverpod.space/) |
| ⚙️ API Server | [API Endpoint](https://splitsmart.api.serverpod.space/) |
| 📊 Insights | [Insights Dashboard](https://splitsmart.insights.serverpod.space/) |

---

## ✨ Key Features

### 1. Authentication & Email OTP Verification
- **User Authentication:** Secure email/password registration and login backed by PostgreSQL (`app_users`).
- **Password Security:** Per-user random salts and SHA-256 password hashing.
- **Email OTP Verification:** Generates 6-digit OTP codes with a 5-minute expiry, stored in PostgreSQL (`email_otps`).
- **Transactional Emails:** Sends branded verification emails using the Brevo Transactional Email API.
- **Persistent Sessions:** Maintains authentication sessions and theme preferences using `shared_preferences`.

### 2. Groups & Invite Codes
- Create groups with different categories: `Trip`, `Home`, `Couple`, and `Other`.
- Automatically generates unique, shareable invite codes (e.g., `GOA-4821`).
- Friends can join existing groups using invite codes.
- All group members share a synchronized expense ledger.

### 3. Expense Tracking, Flexible Splits & Debt Simplification
- **Multiple Split Methods:**
  - Equal Split
  - Custom Amount Split
  - Percentage Split
  - Itemized Split
- **Live Group Ledger:** Calculates net balances using `totalPaid - totalShare`.
- **Greedy Debt Simplification:** Matches the largest debtors with the largest creditors to minimize the number of transactions required to settle expenses.
- **Interactive Balance Cards:** View individual balances through:
  - Friends owe you
  - You owe friends
- **Quick Actions:** Send payment reminders or mark outstanding balances as paid.

### 4. AI Receipt Scanner & Item-Level Splitting
- Capture a receipt using the camera or upload an existing image.
- Uses a vision-capable Google Gemini model through the Serverpod backend.
- Automatically extracts:
  - Merchant name
  - Expense category
  - Individual line items
  - Item prices
  - Tax/GST information
- Provides a fully editable review screen before confirming the expense.
- Select the group, payer, and members sharing each individual item.
- Add missing items, edit prices, modify tax information, or delete incorrect entries.

### 5. Voice AI Agent & Natural-Language Quick Entry
- **Voice AI Agent:** Execute expense-related actions using natural spoken commands.
- Supports commands such as:
  - "Add 500 for dinner in Goa Trip."
  - "Create a group called Manali."
  - "Send reminder to Ravi."
- Uses **Deepgram Nova-2** for speech-to-text transcription and **Google Gemini** for intent recognition.
- **Natural-Language Quick Entry:** Enter descriptions such as `Dinner 1200 split with Sita and Arjun` to automatically pre-fill the expense form.

### 6. Automated Email Notifications & Payment Reminders
Powered by the **Brevo Transactional Email API**.

- **Bill Split Confirmation:** Automatically sends notifications when a bill is successfully confirmed.
- **Debtor Notifications:** Personalized emails containing the amount owed, payment details, and group information.
- **Payer Notifications:** Provides a summary of total outstanding amounts and individual member balances.
- **Payment Reminders:** Send one-tap reminder emails directly from the Settle Up screen or Home balance breakdown.
- **Duplicate Prevention:** Uses the `notificationsSent` flag to prevent duplicate notifications.

### 7. Real-Time Group Chat & Offline Email Alerts
- WhatsApp-style group chat backed by PostgreSQL (`chat_messages`).
- Real-time message synchronization using Serverpod Streaming Methods.
- Tracks member presence through `pingPresence` and `markOffline`.
- Automatically sends Brevo email notifications when offline or backgrounded members receive new group messages.

### 8. Spending Insights & Adaptive UI
- **Trip Summary:** Displays total spending and expense category breakdowns.
- **AI Spending Summary:** Generates intelligent spending insights using `AiInsightsScreen`.
- **Neo-Brutalist UI:** Modern interface with custom vector SVG illustrations.
- **Animations:** Uses Lottie animations for loading and receipt scanning.
- **Theme Support:** Animated Light/Dark mode toggle in the Profile screen.

---

## 🏗️ System Architecture

```text
Flutter App (Android / iOS / Web)
   │
   ├── Riverpod State Management
   ├── Generated Type-Safe Serverpod Client
   │
   ▼
Serverpod 3.4.14 Backend (Dart)
   │
   ├── Endpoints
   │   ├── AuthEndpoint
   │   ├── GroupEndpoint
   │   ├── ExpenseEndpoint
   │   ├── SettlementEndpoint
   │   ├── ChatEndpoint
   │   ├── GroupStreamEndpoint
   │   └── AiEndpoint
   │
   ├── Business Logic
   │   ├── SplitCalculator
   │   ├── DebtSimplifier
   │   ├── BillNotificationService
   │   └── SmtpMailer
   │
   ├── Real-Time Streaming
   │   └── Live Group Updates & Chat
   │
   ├── PostgreSQL Database
   │
   ├── Brevo Transactional Email API
   │   └── OTP, Bill Notifications & Reminders
   │
   ├── Google Gemini API
   │   └── Receipt Scanning & AI Intent Parsing
   │
   └── Deepgram Nova-2 API
       └── Voice Speech-to-Text
```

---

## 📂 Project Structure

```text
splitsmart/
│
├── splitsmart_server/                 # Serverpod Backend (Dart)
│   ├── bin/
│   │   └── main.dart                  # Server entry point
│   │
│   ├── config/
│   │   ├── development.yaml
│   │   ├── production.yaml
│   │   ├── generator.yaml
│   │   └── passwords.yaml.example
│   │
│   ├── lib/
│   │   ├── server.dart                # Server initialization & SpaRoute
│   │   └── src/
│   │       ├── business/              # Business logic
│   │       ├── endpoints/             # API endpoints
│   │       ├── models/                # Protocol & database models
│   │       └── generated/             # Generated Serverpod code
│   │
│   ├── migrations/                    # PostgreSQL migrations
│   └── web/
│       └── app/                       # Compiled Flutter Web application
│
├── splitsmart_client/                 # Generated Serverpod client
│
└── splitsmart_flutter/                # Flutter Mobile & Web Application
    ├── assets/
    │   └── animations/
    │       ├── loading.json
    │       └── bill_scan.json
    │
    └── lib/
        ├── core/                      # App configuration, theme & utilities
        ├── models/                    # Client-side domain models
        ├── providers/                 # Riverpod state management
        ├── screens/                   # Application screens
        ├── services/                  # API, session & AI services
        └── widgets/                   # Reusable UI components
```

---

## 🛠️ Tech Stack

| Layer | Technologies |
|---|---|
| Mobile & Web | Flutter, Dart |
| State Management | Riverpod (`flutter_riverpod`) |
| Backend Framework | Serverpod 3.4.14 |
| Database | PostgreSQL |
| ORM & Migrations | Serverpod ORM |
| Real-Time Communication | Serverpod Streaming Methods |
| Authentication | Email/Password, OTP Verification |
| Transactional Email | Brevo API |
| AI & Receipt Recognition | Google Gemini API |
| Speech Recognition | Deepgram Nova-2 |
| Animations | Lottie, Flutter SVG |
| Local Storage | Shared Preferences |
| Image Capture | Image Picker |
| Voice Recording | Record |
| Cloud Hosting | Serverpod Cloud |

---

## ⚙️ Local Development Setup

### Prerequisites

Make sure you have the following installed:

- Flutter SDK
- Dart SDK
- Docker Desktop
- PostgreSQL
- Serverpod CLI
- Required API credentials

### 1. Backend Setup

Navigate to the backend directory:

```powershell
cd splitsmart_server
```

Create your local secrets configuration by copying the example file:

```powershell
Copy-Item config/passwords.yaml.example config/passwords.yaml
```

Configure the following credentials in `passwords.yaml`:

- `geminiApiKey`
- `deepgramApiKey`
- `brevoApiKey`
- `brevoSenderEmail`
- Database password

**Important:** Keep API keys and credentials server-side. Never commit `passwords.yaml` to GitHub.

Start PostgreSQL and Redis using Docker:

```powershell
docker compose up -d
```

Install dependencies, generate Serverpod code, apply migrations, and start the server:

```powershell
dart pub get
serverpod generate
dart bin/main.dart --apply-migrations
```

### 2. Flutter Application Setup

Navigate to the Flutter application:

```powershell
cd ../splitsmart_flutter
```

Configure the backend URL in:

```text
lib/core/app_config.dart
```

The application uses the deployed backend by default:

```dart
useRemoteBackend = true;
```

For local development, configure the appropriate URL:

| Environment | Server URL |
|---|---|
| Android Emulator | `http://10.0.2.2:8080/` |
| Physical Device | `http://YOUR_LAN_IP:8080/` |
| Production | `https://splitsmart.api.serverpod.space/` |

Install dependencies and run the application:

```powershell
flutter pub get
flutter run
```

### 3. Deploy to Serverpod Cloud

Build the Flutter Web application:

```powershell
cd splitsmart_flutter
flutter build web --release
```

Copy the compiled web files into the Serverpod backend:

```powershell
Copy-Item -Recurse -Force build\web\* ..\splitsmart_server\web\app\
```

Navigate to the backend and deploy:

```powershell
cd ..\splitsmart_server
scloud deploy
```

---

## 🔐 Security Notes

- API credentials are stored in the backend configuration and are never exposed in the Flutter client.
- Passwords use per-user random salts and SHA-256 hashing.
- OTP verification codes expire after 5 minutes.
- Database operations are managed through Serverpod and PostgreSQL.
- Sensitive configuration files should never be committed to the repository.

---

## 👨‍💻 Project Overview

**SplitSmart** brings together expense management, real-time collaboration, AI-powered automation, and intelligent debt simplification into one application.

Instead of manually calculating who owes whom, SplitSmart makes group expense tracking and settling up simpler, faster, and smarter.

**Built with Flutter, Serverpod, PostgreSQL, Google Gemini, Deepgram, and Brevo.**
