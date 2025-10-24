# 💰 Waaa Finanzas

Una aplicación móvil de finanzas personales desarrollada en Flutter que permite a cualquier persona, especialmente sin conocimientos financieros, controlar y entender sus ingresos y gastos personales de manera simple, rápida y visual.

## 🌟 Características Principales

### ✅ Implementadas (MVP)
- **📝 Gestión de Transacciones**: Registro completo de ingresos y gastos
- **📂 Sistema de Categorías**: 14 categorías predeterminadas + personalizables
- **📊 Resumen Financiero**: Balance, totales de ingresos y gastos en tiempo real
- **🔍 Filtros Avanzados**: Por tipo, categoría y rango de fechas
- **📱 Interfaz Moderna**: Material Design 3 con tema claro/oscuro
- **💾 Almacenamiento Local**: Datos seguros con Hive (SQLite)
- **🏗️ Arquitectura Limpia**: Clean Architecture + BLoC + GetIt

### 🚀 Próximas Implementaciones
- **📈 Reportes y Gráficos**: Visualización de datos con fl_chart
- **🎯 Presupuestos Inteligentes**: Límites por categoría con alertas
- **🔄 Transacciones Recurrentes**: Automatización de pagos regulares
- **📤 Exportación de Datos**: CSV/PDF para análisis externo
- **☁️ Sincronización en la Nube**: Backup automático con Firebase
- **🤖 IA Financiera**: Análisis de patrones y sugerencias inteligentes
- **🎮 Gamificación**: Desafíos de ahorro y logros

## 🏗️ Arquitectura Técnica

### Stack Tecnológico
- **Frontend**: Flutter 3.x con Material Design 3
- **State Management**: BLoC Pattern
- **Dependency Injection**: GetIt + Injectable
- **Local Storage**: Hive (NoSQL)
- **HTTP Client**: Dio
- **Charts**: fl_chart
- **Architecture**: Clean Architecture

### Estructura del Proyecto
```
lib/
├── core/                    # Funcionalidades centrales
│   ├── constants/          # Constantes de la app
│   ├── di/                 # Inyección de dependencias
│   ├── errors/             # Manejo de errores
│   ├── network/            # Cliente HTTP
│   └── utils/              # Utilidades
├── features/               # Módulos de funcionalidades
│   ├── transactions/       # Gestión de transacciones
│   ├── categories/         # Sistema de categorías
│   ├── reports/           # Reportes y visualización
│   └── settings/          # Configuración
├── shared/                # Componentes compartidos
│   ├── theme/             # Temas de la app
│   └── widgets/           # Widgets reutilizables
└── main.dart              # Punto de entrada
```

## 🚀 Instalación y Configuración

### Prerrequisitos
- Flutter SDK 3.9.2 o superior
- Dart SDK 3.9.2 o superior
- Android Studio / VS Code
- Git

### Pasos de Instalación

1. **Clonar el repositorio**
```bash
git clone https://github.com/tu-usuario/waaa_finanzas.git
cd waaa_finanzas
```

2. **Instalar dependencias**
```bash
flutter pub get
```

3. **Generar código**
```bash
flutter packages pub run build_runner build
```

4. **Ejecutar la aplicación**
```bash
flutter run
```

## 📱 Capturas de Pantalla

*Las capturas de pantalla se agregarán próximamente*

## 🎯 Roadmap de Desarrollo

### Fase 1 - MVP Básico ✅
- [x] Estructura del proyecto
- [x] Gestión de transacciones
- [x] Sistema de categorías
- [x] Interfaz básica
- [x] Almacenamiento local

### Fase 2 - Funcionalidades Avanzadas 🔄
- [ ] Reportes y gráficos
- [ ] Presupuestos inteligentes
- [ ] Transacciones recurrentes
- [ ] Exportación de datos

### Fase 3 - Integración y Cloud ☁️
- [ ] Sincronización en la nube
- [ ] Backup automático
- [ ] Multi-dispositivo
- [ ] API REST

### Fase 4 - IA y Automatización 🤖
- [ ] Análisis de patrones
- [ ] Sugerencias inteligentes
- [ ] Reconocimiento de recibos
- [ ] Predicciones financieras

### Fase 5 - Monetización 💰
- [ ] Versión Premium
- [ ] Suscripciones
- [ ] Integración bancaria
- [ ] Marketplace de servicios

## 🤝 Contribuir

Las contribuciones son bienvenidas! Por favor:

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📄 Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo `LICENSE` para más detalles.

## 👥 Equipo

- **Desarrollador Principal**: [Tu Nombre]
- **Diseñador UX/UI**: [Nombre del Diseñador]
- **Consultor Financiero**: [Nombre del Consultor]

## 📞 Contacto

- **Email**: tu-email@ejemplo.com
- **LinkedIn**: [Tu LinkedIn]
- **Twitter**: [@tu_twitter]

## 🙏 Agradecimientos

- Flutter Team por el framework
- Comunidad BLoC por los patrones
- Hive por el almacenamiento local
- Todos los contribuidores de paquetes utilizados

---

**💡 ¿Tienes ideas para mejorar la app? ¡Estamos abiertos a sugerencias!**
