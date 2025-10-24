# 🗄️ Esquema de Base de Datos Hive - Waaa Finance

## 📋 Resumen General

La aplicación utiliza **Hive** como base de datos local NoSQL para almacenar toda la información financiera. Hive organiza los datos en "cajas" (boxes) que funcionan como tablas independientes.

## 🏗️ Estructura de Cajas (Boxes)

### 1. 📊 **transactions_box** (TypeId: 0)
**Propósito:** Almacena todas las transacciones financieras (ingresos y gastos)

```dart
class TransactionModel {
  String id;                    // Identificador único
  double amount;                // Monto de la transacción
  String description;           // Descripción de la transacción
  DateTime date;                // Fecha de la transacción
  int typeIndex;                // 0=income, 1=expense
  String categoryId;            // ID de la categoría (FK)
  int paymentMethodIndex;       // Método de pago (enum index)
  
  // Campos para transacciones recurrentes
  String? notes;                // Notas adicionales
  List<String> tags;            // Etiquetas
  bool isRecurring;             // Es recurrente
  int? recurringPatternIndex;   // Patrón de recurrencia
  DateTime? nextRecurringDate;  // Próxima fecha de recurrencia
  bool isActive;                // Está activa
}
```

**Relaciones:**
- `categoryId` → `categories_box.id`
- `paymentMethodIndex` → Enum PaymentMethod

---

### 2. 🏷️ **categories_box** (TypeId: 1)
**Propósito:** Almacena las categorías para clasificar transacciones

```dart
class CategoryModel {
  String id;                    // Identificador único
  String name;                  // Nombre de la categoría
  String icon;                  // Nombre del icono (Material Icons)
  int color;                    // Color en formato ARGB
  TransactionType type;         // Tipo de transacción (income/expense)
  DateTime createdAt;           // Fecha de creación
  DateTime updatedAt;           // Fecha de actualización
}
```

**Relaciones:**
- `type` → Enum TransactionType
- Referenciada por `transactions_box.categoryId`

---

### 3. ⚙️ **settings_box** (TypeId: 3)
**Propósito:** Almacena la configuración financiera del usuario

```dart
class FinancialSettingsModel {
  String id;                    // Identificador único (siempre "settings")
  String currencySymbol;        // Símbolo de moneda (S/, $, etc.)
  String currencyCode;          // Código de moneda (PEN, USD, etc.)
  double monthlyBudget;         // Presupuesto mensual
  int billingCycleDay;          // Día del ciclo de facturación
  bool notificationsEnabled;    // Notificaciones habilitadas
  bool budgetAlertsEnabled;     // Alertas de presupuesto
  double budgetAlertThreshold;  // Umbral de alerta (porcentaje)
  bool darkModeEnabled;         // Modo oscuro
  String language;              // Idioma de la app
  DateTime createdAt;           // Fecha de creación
  DateTime updatedAt;           // Fecha de actualización
}
```

**Relaciones:**
- Configuración global de la aplicación
- No tiene relaciones directas con otras tablas

---

### 4. 🏦 **banks_box** (TypeId: 4)
**Propósito:** Almacena información de bancos disponibles

```dart
class BankModel {
  String id;                    // Identificador único
  String name;                  // Nombre del banco
  String? logoUrl;              // URL del logo del banco
  String? color;                // Color del banco
  DateTime createdAt;           // Fecha de creación
  DateTime updatedAt;           // Fecha de actualización
}
```

**Relaciones:**
- Referenciada por `cards_box.bankId`

---

### 5. 💳 **cards_box** (TypeId: 5)
**Propósito:** Almacena información de tarjetas de crédito/débito

```dart
class CardModel {
  String id;                    // Identificador único
  String name;                  // Nombre de la tarjeta
  String bankId;                // ID del banco (FK)
  String cardNumber;            // Número de tarjeta (enmascarado)
  String cardType;              // Tipo de tarjeta (credit/debit)
  double creditLimit;           // Límite de crédito
  double balance;               // Balance actual
  DateTime expiryDate;          // Fecha de vencimiento
  DateTime createdAt;           // Fecha de creación
  DateTime updatedAt;           // Fecha de actualización
}
```

**Relaciones:**
- `bankId` → `banks_box.id`

---

## 🔗 Diagrama de Relaciones

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   transactions  │    │   categories    │    │     cards       │
│      _box       │    │      _box       │    │      _box       │
├─────────────────┤    ├─────────────────┤    ├─────────────────┤
│ id (PK)         │    │ id (PK)         │    │ id (PK)         │
│ amount          │    │ name            │    │ name            │
│ description     │    │ icon            │    │ bankId (FK) ────┼──┐
│ date            │    │ color           │    │ cardNumber      │  │
│ typeIndex       │    │ type            │    │ cardType        │  │
│ categoryId ─────┼────┼ id              │    │ creditLimit     │  │
│ paymentMethod   │    │ createdAt       │    │ balance         │  │
│ notes           │    │ updatedAt       │    │ expiryDate      │  │
│ tags            │    └─────────────────┘    │ createdAt       │  │
│ isRecurring     │                          │ updatedAt       │  │
│ recurringPattern│                          └─────────────────┘  │
│ nextRecurring   │                                               │
│ isActive        │    ┌─────────────────┐                       │
│ createdAt       │    │   settings_box  │                       │
│ updatedAt       │    ├─────────────────┤                       │
└─────────────────┘    │ id (PK)         │                       │
                       │ currencySymbol  │                       │
                       │ currencyCode    │                       │
                       │ monthlyBudget   │                       │
                       │ billingCycleDay │                       │
                       │ notifications   │                       │
                       │ budgetAlerts    │                       │
                       │ darkMode        │                       │
                       │ language        │                       │
                       │ createdAt       │                       │
                       │ updatedAt       │                       │
                       └─────────────────┘                       │
                                                                  │
                       ┌─────────────────┐                       │
                       │    banks_box    │                       │
                       ├─────────────────┤                       │
                       │ id (PK)         │                       │
                       │ name            │                       │
                       │ logoUrl         │                       │
                       │ color           │                       │
                       │ createdAt       │                       │
                       │ updatedAt       │                       │
                       └─────────────────┘                       │
                                                                  │
                       ┌─────────────────────────────────────────┘
                       │
                       └─── banks_box.id ← cards_box.bankId
```

## 📊 Estadísticas de Uso

### **Transacciones (transactions_box)**
- **Uso principal:** Registro de ingresos y gastos
- **Frecuencia:** Alta (múltiples por día)
- **Tamaño estimado:** ~200 bytes por transacción
- **Índices:** Por fecha, tipo, categoría

### **Categorías (categories_box)**
- **Uso principal:** Clasificación de transacciones
- **Frecuencia:** Baja (creación/edición ocasional)
- **Tamaño estimado:** ~100 bytes por categoría
- **Índices:** Por tipo de transacción

### **Configuración (settings_box)**
- **Uso principal:** Configuración global de la app
- **Frecuencia:** Muy baja (solo al cambiar config)
- **Tamaño estimado:** ~150 bytes
- **Índices:** Clave única "settings"

### **Bancos (banks_box)**
- **Uso principal:** Referencia para tarjetas
- **Frecuencia:** Muy baja (datos estáticos)
- **Tamaño estimado:** ~80 bytes por banco
- **Índices:** Por nombre

### **Tarjetas (cards_box)**
- **Uso principal:** Gestión de tarjetas de crédito/débito
- **Frecuencia:** Baja (creación/edición ocasional)
- **Tamaño estimado:** ~120 bytes por tarjeta
- **Índices:** Por banco, tipo

## 🔧 Configuración de Hive

### **Inicialización en main.dart:**
```dart
// Registrar adaptadores
Hive.registerAdapter(TransactionTypeAdapter());
Hive.registerAdapter(TransactionModelAdapter());
Hive.registerAdapter(CategoryModelAdapter());
Hive.registerAdapter(FinancialSettingsModelAdapter());
Hive.registerAdapter(BankModelAdapter());
Hive.registerAdapter(CardModelAdapter());
```

### **TypeIds asignados:**
- `0` - TransactionModel
- `1` - CategoryModel  
- `3` - FinancialSettingsModel
- `4` - BankModel
- `5` - CardModel

## 🚀 Optimizaciones Implementadas

### **1. Manejo Seguro de Tipos**
- Conversión segura de tipos en todos los adaptadores
- Valores por defecto para campos faltantes
- Compatibilidad con versiones anteriores

### **2. Índices y Búsquedas**
- Búsquedas optimizadas por fecha
- Filtros por tipo de transacción
- Agrupación por categorías

### **3. Integridad de Datos**
- Validación de relaciones FK
- Manejo de transacciones recurrentes
- Sincronización de timestamps

## 📱 Casos de Uso

### **Dashboard Principal**
- Consulta `transactions_box` para calcular balances
- Consulta `settings_box` para configuración de moneda
- Consulta `cards_box` para resumen de tarjetas

### **Reportes**
- Agrupación de transacciones por período
- Análisis por categorías
- Tendencias temporales

### **Gestión de Categorías**
- CRUD completo en `categories_box`
- Validación de uso en transacciones
- Colores e iconos personalizados

### **Configuración**
- Actualización de `settings_box`
- Aplicación de cambios globales
- Persistencia de preferencias

---

*Este esquema representa la estructura actual de la base de datos Hive en Waaa Finance v1.0.0*
