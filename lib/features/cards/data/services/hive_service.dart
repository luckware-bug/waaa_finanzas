import 'package:hive/hive.dart';
import '../models/bank_model.dart';
import '../models/card_model.dart';

class HiveService {
  static bool _initialized = false;
  
  static Future<void> init() async {
    if (_initialized) return;
    
    try {
      // Registrar adaptadores
      Hive.registerAdapter(BankModelAdapter());
      Hive.registerAdapter(CardModelAdapter());
      
      // Abrir cajas de forma segura con manejo de errores
      try {
        await Future.wait([
          Hive.openBox<BankModel>('banks'),
          Hive.openBox<CardModel>('cards'),
        ]);
      } catch (e) {
        print('Error opening boxes, cleaning and retrying: $e');
        // Limpiar cajas problemáticas
        try {
          await Hive.deleteBoxFromDisk('banks');
        } catch (_) {}
        try {
          await Hive.deleteBoxFromDisk('cards');
        } catch (_) {}
        
        // Reintentar abrir las cajas
        await Future.wait([
          Hive.openBox<BankModel>('banks'),
          Hive.openBox<CardModel>('cards'),
        ]);
      }
      
      // Crear bancos predefinidos si no existen
      await _createDefaultBanks();
      
      _initialized = true;
    } catch (e) {
      print('Error initializing Hive service: $e');
      _initialized = false;
    }
  }

  static Future<void> _createDefaultBanks() async {
    final bankBox = Hive.box<BankModel>('banks');
    
    if (bankBox.isEmpty) {
      final defaultBanks = [
        BankModel(
          id: 'banco_1',
          name: 'Banco Nacional',
          color: '#1976D2',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        BankModel(
          id: 'banco_2',
          name: 'Banco Popular',
          color: '#388E3C',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        BankModel(
          id: 'banco_3',
          name: 'Banco de Crédito',
          color: '#F57C00',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        BankModel(
          id: 'banco_4',
          name: 'Banco Internacional',
          color: '#7B1FA2',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        BankModel(
          id: 'banco_5',
          name: 'Banco Comercial',
          color: '#D32F2F',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        BankModel(
          id: 'banco_6',
          name: 'Banco de Ahorros',
          color: '#00796B',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      ];

      for (final bank in defaultBanks) {
        await bankBox.put(bank.id, bank);
      }
    }
  }
}
