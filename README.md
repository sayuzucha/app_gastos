# Gastos Personales — App Flutter

App de control de gastos personales desarrollada en Flutter con:
- **Arquitectura**: Clean Architecture + Repository Pattern + MVVM
- **State Management**: Provider (ChangeNotifier)
- **HTTP Client**: http (singleton instanciado una sola vez)
- **UI**: Material Theme 3.0

---

## Estructura del proyecto

```
lib/
├── main.dart                    ← Inyección de dependencias manual + runApp
├── app.dart                     ← MaterialApp + MultiProvider + rutas
├── core/
│   ├── network/http_client.dart ← Singleton de http.Client
│   ├── constants/api_constants.dart
│   └── theme/app_theme.dart     ← Material Theme 3
└── features/
    ├── auth/                    ← Feature de autenticación
    │   ├── data/                ← DataSource + Model + RepositoryImpl
    │   ├── domain/              ← Entity + Repository (interfaz)
    │   └── presentation/        ← ViewModel (ChangeNotifier) + Views
    └── expenses/                ← Feature de gastos (CRUD completo)
        ├── data/
        ├── domain/
        └── presentation/
```

---

## Configuración inicial

### 1. Requisitos
- Flutter SDK >= 3.0.0
- Android Studio / VS Code con extensión Flutter

### 2. Instalar dependencias
```bash
flutter pub get
```

### 3. Configurar la URL de tu API
Abre `lib/core/constants/api_constants.dart` y cambia:
```dart
static const String baseUrl = 'http://10.0.2.2:8000/api';
```
- **Emulador Android**: usa `10.0.2.2` (apunta al localhost de tu PC)
- **Dispositivo físico**: usa la IP local de tu PC, ej: `192.168.1.X:8000`
- **Producción**: usa tu URL pública, ej: `https://mi-api.com/api`

### 4. Endpoints esperados de la API

| Método | Endpoint | Descripción |
|--------|----------|-------------|
| POST | /auth/login | Login. Body: `{email, password}`. Returns: `{id, name, email, token}` |
| POST | /auth/register | Register. Body: `{name, email, password}`. Returns: `{id, name, email, token}` |
| GET | /expenses | Lista de gastos. Header: `Authorization: Bearer {token}` |
| POST | /expenses | Crear gasto. Body: `{description, amount, category, date, notes?}` |
| PUT | /expenses/:id | Actualizar gasto |
| DELETE | /expenses/:id | Eliminar gasto |

### 5. Ejecutar la app
```bash
flutter run
```

---

## Patrones aplicados (para el informe)

### Clean Architecture
- **Data layer**: DataSources (HTTP), Models (JSON), RepositoryImpl
- **Domain layer**: Entities (Dart puro), Repository interfaces
- **Presentation layer**: ViewModels (ChangeNotifier), Views (Flutter widgets)

### Repository Pattern
Las interfaces `AuthRepository` y `ExpenseRepository` en `domain/repositories/`
definen el contrato. Las implementaciones concretas (`*RepositoryImpl`) en
`data/repositories/` lo cumplen. Las vistas nunca saben qué implementación se usa.

### MVVM
- **Model**: Entities + Models
- **View**: Archivos `*_view.dart` (solo UI, sin lógica)
- **ViewModel**: Archivos `*_viewmodel.dart` (ChangeNotifier con toda la lógica de presentación)

### Provider
`MultiProvider` en `app.dart` expone los ViewModels al árbol de widgets.
- `context.watch<T>()` → suscribe el widget a cambios del ViewModel
- `context.read<T>()` → accede al ViewModel sin suscribirse (para acciones)

### Singleton HTTP
`AppHttpClient.instance` en `core/network/http_client.dart`.
Creado una sola vez en `main.dart` y pasado manualmente a cada DataSource.

### SOLID aplicado
- **S** — Cada clase tiene una sola responsabilidad
- **O** — Repositorios extensibles sin modificar código existente
- **L** — `ExpenseModel extends Expense` sustituible por `Expense`
- **I** — Interfaces pequeñas y específicas por feature
- **D** — Las capas superiores dependen de abstracciones, no de implementaciones concretas

---

## Dependencias (pubspec.yaml)
```yaml
provider: ^6.1.2       # State management
http: ^1.2.1           # Cliente HTTP
intl: ^0.19.0          # Formateo de fechas y moneda
shared_preferences: ^2.2.3  # Persistencia local (token)
fl_chart: ^0.68.0      # Gráficas
```
