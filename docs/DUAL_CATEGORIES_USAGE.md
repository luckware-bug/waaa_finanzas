# 🎯 Categorías Duales - Guía de Uso

## 📋 ¿Qué son las Categorías Duales?

Las **categorías duales** son categorías que pueden usarse tanto para **ingresos** como para **gastos**. Esto es especialmente útil para categorías como:

- **Apuestas** - Puedes ganar (ingreso) o perder (gasto)
- **Inversiones** - Puedes ganar o perder dinero
- **Ventas** - Puedes vender (ingreso) o comprar (gasto)
- **Reembolsos** - Puedes recibir o dar reembolsos

## 🏗️ Estructura Técnica

### **Entidad Category Actualizada:**
```dart
class Category extends Equatable {
  final String id;
  final String name;
  final String icon;
  final int color;
  final TransactionType type;        // Tipo base
  final bool isDefault;
  final bool isIncome;              // Puede usarse para ingresos
  final bool isExpense;             // Puede usarse para gastos
  final bool isActive;
  final DateTime createdAt;

  // Métodos helper
  bool canBeUsedFor(TransactionType transactionType);
  bool get isDualPurpose => isIncome && isExpense;
}
```

### **Categorías Duales Incluidas:**
1. **Apuestas** (`casino`) - Color púrpura
2. **Inversiones** (`trending_up`) - Color verde
3. **Ventas** (`sell`) - Color azul
4. **Reembolsos** (`money_off`) - Color naranja

## 🔧 Implementación en la UI

### **1. Filtrado de Categorías por Tipo de Transacción:**

```dart
// En add_transaction_page.dart
Future<List<Category>> _getCategoriesForType(TransactionType type) async {
  final result = await context.read<CategoryRepository>().getCategoriesForTransactionType(type);
  return result.fold(
    (failure) => [],
    (categories) => categories,
  );
}
```

### **2. Mostrar Categorías en el Dropdown:**

```dart
// En el widget de selección de categoría
FutureBuilder<List<Category>>(
  future: _getCategoriesForType(_selectedTransactionType),
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      return DropdownButtonFormField<Category>(
        items: snapshot.data!.map((category) {
          return DropdownMenuItem<Category>(
            value: category,
            child: Row(
              children: [
                Icon(
                  Icons.getIcon(category.icon),
                  color: Color(category.color),
                ),
                SizedBox(width: 8),
                Text(category.name),
                if (category.isDualPurpose) // Indicador visual
                  Icon(
                    Icons.swap_horiz,
                    size: 16,
                    color: Colors.grey,
                  ),
              ],
            ),
          );
        }).toList(),
        onChanged: (category) {
          setState(() {
            _selectedCategory = category;
          });
        },
      );
    }
    return CircularProgressIndicator();
  },
)
```

### **3. Indicador Visual para Categorías Duales:**

```dart
Widget _buildCategoryItem(Category category) {
  return ListTile(
    leading: Icon(
      Icons.getIcon(category.icon),
      color: Color(category.color),
    ),
    title: Row(
      children: [
        Text(category.name),
        if (category.isDualPurpose)
          Container(
            margin: EdgeInsets.only(left: 8),
            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'DUAL',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ),
      ],
    ),
    subtitle: category.isDualPurpose 
      ? Text('Ingresos y Gastos')
      : Text(category.type == TransactionType.income ? 'Ingresos' : 'Gastos'),
  );
}
```

## 📊 Casos de Uso Prácticos

### **1. Apuestas:**
- **Ingreso:** Ganaste $100 en el casino
- **Gasto:** Perdiste $50 en apuestas deportivas

### **2. Inversiones:**
- **Ingreso:** Vendiste acciones con ganancia de $200
- **Gasto:** Compraste criptomonedas por $150

### **3. Ventas:**
- **Ingreso:** Vendiste un producto por $80
- **Gasto:** Compraste inventario por $60

### **4. Reembolsos:**
- **Ingreso:** Recibiste reembolso de $30
- **Gasto:** Devolviste dinero por $25

## 🎨 Mejoras de UX

### **1. Filtros Inteligentes:**
```dart
// Mostrar solo categorías relevantes para el tipo de transacción
List<Category> getRelevantCategories(TransactionType type) {
  return allCategories.where((category) => 
    category.canBeUsedFor(type)
  ).toList();
}
```

### **2. Sugerencias Contextuales:**
```dart
// Sugerir categorías duales cuando sea apropiado
List<Category> getSuggestedCategories(TransactionType type, String description) {
  List<Category> suggestions = [];
  
  if (description.toLowerCase().contains('apuesta') || 
      description.toLowerCase().contains('casino')) {
    suggestions.addAll(dualCategories.where((cat) => 
      cat.name.toLowerCase().contains('apuesta')
    ));
  }
  
  return suggestions;
}
```

### **3. Estadísticas Especiales:**
```dart
// Calcular balance neto para categorías duales
double calculateNetBalance(String categoryId) {
  final transactions = getTransactionsByCategory(categoryId);
  double income = 0;
  double expenses = 0;
  
  for (final transaction in transactions) {
    if (transaction.type == TransactionType.income) {
      income += transaction.amount;
    } else {
      expenses += transaction.amount;
    }
  }
  
  return income - expenses;
}
```

## 🔄 Migración de Datos Existentes

### **Compatibilidad hacia atrás:**
```dart
// En CategoryModelAdapter
bool isExpenseValue = true; // Por defecto true para compatibilidad
if (fields.containsKey(9)) {
  isExpenseValue = fields[9] as bool;
} else {
  // Si no existe el campo, determinar basado en el tipo
  isExpenseValue = fields[4] == TransactionType.expense;
}
```

### **Inicialización automática:**
```dart
// Las categorías duales se crean automáticamente al inicializar la app
@override
Future<void> init() async {
  _categoryBox = await Hive.openBox<CategoryModel>(AppConstants.categoriesBox);
  await initializeDefaultCategories(); // Incluye categorías duales
}
```

## 🚀 Beneficios

1. **Flexibilidad:** Una categoría para múltiples propósitos
2. **Organización:** Mejor clasificación de transacciones complejas
3. **Análisis:** Estadísticas más precisas por categoría
4. **UX:** Interfaz más intuitiva y limpia
5. **Escalabilidad:** Fácil agregar nuevas categorías duales

## 📱 Implementación en la App

Las categorías duales ya están implementadas y funcionando. Los usuarios verán:

- **"Apuestas"** en ambos dropdowns (ingresos y gastos)
- **Indicador visual** para identificar categorías duales
- **Filtrado automático** según el tipo de transacción
- **Estadísticas combinadas** en reportes

¡La funcionalidad está lista para usar! 🎉
