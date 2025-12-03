import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/car.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // ==================== CARS CRUD ====================

  Future<List<Car>> getCars() async {
    final response = await _client
        .from('cars')
        .select()
        .order('created_at', ascending: false);
    return (response as List).map((json) => Car.fromJson(json)).toList();
  }

  Future<Car?> getCarById(String id) async {
    final response = await _client
        .from('cars')
        .select()
        .eq('id', id)
        .single();
    return Car.fromJson(response);
  }

  Future<Car> createCar(Car car) async {
    final response = await _client
        .from('cars')
        .insert(car.toJson())
        .select()
        .single();
    return Car.fromJson(response);
  }

  Future<Car> updateCar(String id, Car car) async {
    final response = await _client
        .from('cars')
        .update(car.toJson())
        .eq('id', id)
        .select()
        .single();
    return Car.fromJson(response);
  }

  Future<void> deleteCar(String id) async {
    await _client.from('cars').delete().eq('id', id);
  }

  // ==================== IMAGE UPLOAD ====================

  Future<String?> uploadImage(Uint8List imageBytes, String fileName) async {
    try {
      final String path = 'cars/${DateTime.now().millisecondsSinceEpoch}_$fileName';
      
      await _client.storage.from('image').uploadBinary(
        path,
        imageBytes,
        fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
      );

      final String publicUrl = _client.storage.from('image').getPublicUrl(path);
      return publicUrl;
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }
}
