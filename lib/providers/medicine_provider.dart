import 'package:flutter/foundation.dart';
import '../models/medicine.dart';
import '../database/database_helper.dart';
import '../services/notification_service.dart';

class MedicineProvider extends ChangeNotifier {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final NotificationService _notificationService = NotificationService();

  List<Medicine> _medicines = [];
  bool _isLoading = false;

  List<Medicine> get medicines {
    // Sort by time before returning
    _medicines.sort((a, b) => a.compareTo(b));
    return List.unmodifiable(_medicines);
  }

  bool get isLoading => _isLoading;

  // Load all medicines from database
  Future<void> loadMedicines() async {
    _isLoading = true;
    notifyListeners();

    try {
      _medicines = await _databaseHelper.getAllMedicines();
    } catch (e) {
      print('Error loading medicines: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add new medicine
  Future<bool> addMedicine({
    required String name,
    required String dose,
    required DateTime time,
  }) async {
    try {
      final medicine = Medicine(
        name: name,
        dose: dose,
        time: time,
      );

      final id = await _databaseHelper.insertMedicine(medicine);

      // Schedule notification
      await _notificationService.scheduleMedicineReminder(
        id: id,
        medicineName: name,
        dose: dose,
        scheduledTime: time,
      );

      // Reload medicines
      await loadMedicines();
      return true;
    } catch (e) {
      print('Error adding medicine: $e');
      return false;
    }
  }

  // Update existing medicine
  Future<bool> updateMedicine({
    required int id,
    required String name,
    required String dose,
    required DateTime time,
  }) async {
    try {
      final medicine = Medicine(
        id: id,
        name: name,
        dose: dose,
        time: time,
      );

      await _databaseHelper.updateMedicine(medicine);

      // Reschedule notification
      await _notificationService.cancelNotification(id);
      await _notificationService.scheduleMedicineReminder(
        id: id,
        medicineName: name,
        dose: dose,
        scheduledTime: time,
      );

      // Reload medicines
      await loadMedicines();
      return true;
    } catch (e) {
      print('Error updating medicine: $e');
      return false;
    }
  }

  // Delete medicine
  Future<bool> deleteMedicine(int id) async {
    try {
      await _databaseHelper.deleteMedicine(id);

      // Cancel notification
      await _notificationService.cancelNotification(id);

      // Reload medicines
      await loadMedicines();
      return true;
    } catch (e) {
      print('Error deleting medicine: $e');
      return false;
    }
  }

  // Delete all medicines
  Future<bool> deleteAllMedicines() async {
    try {
      await _databaseHelper.deleteAllMedicines();
      await _notificationService.cancelAllNotifications();
      await loadMedicines();
      return true;
    } catch (e) {
      print('Error deleting all medicines: $e');
      return false;
    }
  }
}