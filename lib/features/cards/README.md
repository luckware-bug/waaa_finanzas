# Funcionalidad de Tarjetas Bancarias

## Descripción
Esta funcionalidad permite a los usuarios gestionar sus tarjetas bancarias de diferentes tipos (débito, crédito y prepago) y bancos, con información detallada sobre saldos, límites de crédito y estados.

## Características Principales

### 1. Gestión de Bancos
- Lista de bancos predefinidos (Banco Nacional, Banco Popular, etc.)
- Soporte para agregar nuevos bancos
- Información de color y logo del banco

### 2. Gestión de Tarjetas
- **Tipos de tarjetas soportados:**
  - Débito: Muestra saldo disponible
  - Crédito: Muestra límite de crédito y crédito disponible
  - Prepago: Muestra saldo disponible

- **Estados de tarjetas:**
  - Activa
  - Inactiva
  - Bloqueada
  - Expirada

- **Información de tarjeta:**
  - Nombre personalizado
  - Banco asociado
  - Últimos 4 dígitos del número
  - Fecha de expiración
  - Color personalizado
  - Notas adicionales

### 3. Interfaz de Usuario

#### Página de Lista de Tarjetas
- Resumen financiero con saldo total y crédito disponible
- Búsqueda de tarjetas por nombre o banco
- Filtros por tipo de tarjeta
- Lista de tarjetas con información clave
- Acciones rápidas (agregar, editar, eliminar)

#### Formulario de Agregar/Editar Tarjeta
- Campos específicos según el tipo de tarjeta
- Validación de datos
- Selector de color personalizado
- Selector de fecha de expiración
- Información financiera detallada

#### Integración con Dashboard
- Resumen de tarjetas en la página principal
- Total de saldo y crédito disponible
- Acceso rápido a la gestión de tarjetas

## Estructura de Archivos

```
lib/features/cards/
├── domain/
│   ├── entities/
│   │   ├── bank.dart          # Entidad Banco
│   │   └── card.dart          # Entidad Tarjeta
│   └── repositories/
│       ├── bank_repository.dart
│       └── card_repository.dart
├── data/
│   ├── models/
│   │   ├── bank_model.dart    # Modelo Hive para Banco
│   │   └── card_model.dart    # Modelo Hive para Tarjeta
│   ├── repositories/
│   │   ├── bank_repository_impl.dart
│   │   └── card_repository_impl.dart
│   └── services/
│       └── hive_service.dart  # Servicio de inicialización
└── presentation/
    ├── cubit/
    │   ├── bank_cubit.dart    # Estado de bancos
    │   └── card_cubit.dart    # Estado de tarjetas
    ├── pages/
    │   ├── cards_list_page.dart
    │   └── add_edit_card_page.dart
    └── widgets/
        ├── card_item_widget.dart
        └── card_summary_widget.dart
```

## Uso

### Agregar una Nueva Tarjeta
1. Ir a la página de tarjetas desde el dashboard
2. Presionar el botón "+" o "Agregar Tarjeta"
3. Completar el formulario con la información requerida
4. Seleccionar el banco, tipo y estado de la tarjeta
5. Ingresar información financiera según el tipo
6. Guardar la tarjeta

### Editar una Tarjeta Existente
1. Desde la lista de tarjetas, presionar el menú de opciones
2. Seleccionar "Editar"
3. Modificar la información necesaria
4. Guardar los cambios

### Filtrar Tarjetas
1. Presionar el ícono de filtro en la página de tarjetas
2. Seleccionar el tipo de tarjeta deseado
3. Aplicar el filtro

## Integración con el Sistema Financiero

Las tarjetas se integran automáticamente con el sistema financiero principal:

- **Saldo Total**: Suma de todos los saldos de tarjetas de débito y prepago
- **Crédito Disponible**: Suma de todo el crédito disponible de tarjetas de crédito
- **Resumen en Dashboard**: Muestra el estado financiero general incluyendo tarjetas

## Persistencia de Datos

Los datos se almacenan localmente usando Hive:
- Bancos: Box 'banks'
- Tarjetas: Box 'cards'
- Adaptadores personalizados para serialización segura

## Consideraciones de Seguridad

- Solo se almacenan los últimos 4 dígitos del número de tarjeta
- No se almacena información sensible completa
- Los datos se mantienen localmente en el dispositivo
