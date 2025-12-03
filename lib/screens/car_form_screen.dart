import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../models/car.dart';
import '../services/supabase_service.dart';

class CarFormScreen extends StatefulWidget {
  final Car? car;
  
  const CarFormScreen({super.key, this.car});

  @override
  State<CarFormScreen> createState() => _CarFormScreenState();
}

class _CarFormScreenState extends State<CarFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = SupabaseService();
  
  late TextEditingController _brandController;
  late TextEditingController _modelController;
  late TextEditingController _yearController;
  late TextEditingController _priceController;
  late TextEditingController _descriptionController;
  late TextEditingController _engineController;
  late TextEditingController _horsepowerController;
  
  String _transmission = 'Automatic';
  String _fuelType = 'Gasoline';
  String? _imageUrl;
  Uint8List? _selectedImageBytes;
  bool _isLoading = false;

  bool get _isEditing => widget.car != null;

  @override
  void initState() {
    super.initState();
    final car = widget.car;
    _brandController = TextEditingController(text: car?.brand ?? '');
    _modelController = TextEditingController(text: car?.model ?? '');
    _yearController = TextEditingController(text: car?.year.toString() ?? '2024');
    _priceController = TextEditingController(text: car?.price.toStringAsFixed(0) ?? '');
    _descriptionController = TextEditingController(text: car?.description ?? '');
    _engineController = TextEditingController(text: car?.engine ?? '');
    _horsepowerController = TextEditingController(text: car?.horsepower.toString() ?? '0');
    _transmission = car?.transmission ?? 'Automatic';
    _fuelType = car?.fuelType ?? 'Gasoline';
    _imageUrl = car?.imageUrl;
  }

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _engineController.dispose();
    _horsepowerController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1200, imageQuality: 85);
      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() => _selectedImageBytes = bytes);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _saveCar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String? finalImageUrl = _imageUrl;

      // Upload new image if selected
      if (_selectedImageBytes != null) {
        finalImageUrl = await _service.uploadImage(_selectedImageBytes!, 'car_${DateTime.now().millisecondsSinceEpoch}.jpg');
      }

      final car = Car(
        brand: _brandController.text.trim(),
        model: _modelController.text.trim(),
        year: int.parse(_yearController.text),
        price: double.parse(_priceController.text),
        description: _descriptionController.text.trim(),
        engine: _engineController.text.trim(),
        horsepower: int.tryParse(_horsepowerController.text) ?? 0,
        transmission: _transmission,
        fuelType: _fuelType,
        imageUrl: finalImageUrl,
      );

      if (_isEditing) {
        await _service.updateCar(widget.car!.id!, car);
      } else {
        await _service.createCar(car);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing ? 'Car updated successfully!' : 'Car added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Car' : 'Add New Car'),
        actions: [
          TextButton.icon(
            onPressed: _isLoading ? null : _saveCar,
            icon: _isLoading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save),
            label: const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Image Picker
            _buildImagePicker(),
            const SizedBox(height: 24),
            // Basic Info Section
            _buildSectionTitle('Basic Information'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildTextField(_brandController, 'Brand', Icons.business, required: true)),
                const SizedBox(width: 12),
                Expanded(child: _buildTextField(_modelController, 'Model', Icons.directions_car, required: true)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildTextField(_yearController, 'Year', Icons.calendar_today, keyboardType: TextInputType.number, required: true)),
                const SizedBox(width: 12),
                Expanded(child: _buildTextField(_priceController, 'Price (\$)', Icons.attach_money, keyboardType: TextInputType.number, required: true)),
              ],
            ),
            const SizedBox(height: 24),
            // Specs Section
            _buildSectionTitle('Specifications'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildTextField(_engineController, 'Engine', Icons.engineering)),
                const SizedBox(width: 12),
                Expanded(child: _buildTextField(_horsepowerController, 'Horsepower', Icons.speed, keyboardType: TextInputType.number)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildDropdown('Transmission', _transmission, ['Automatic', 'Manual', 'CVT', 'DCT'], (v) => setState(() => _transmission = v!))),
                const SizedBox(width: 12),
                Expanded(child: _buildDropdown('Fuel Type', _fuelType, ['Gasoline', 'Diesel', 'Electric', 'Hybrid', 'Plug-in Hybrid'], (v) => setState(() => _fuelType = v!))),
              ],
            ),
            const SizedBox(height: 24),
            // Description
            _buildSectionTitle('Description'),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Enter car description...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[300]!, width: 2, style: BorderStyle.solid),
        ),
        child: _selectedImageBytes != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.memory(_selectedImageBytes!, fit: BoxFit.cover, width: double.infinity),
              )
            : _imageUrl != null && _imageUrl!.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.network(_imageUrl!, fit: BoxFit.cover, width: double.infinity,
                      errorBuilder: (_, __, ___) => _buildImagePlaceholder(),
                    ),
                  )
                : _buildImagePlaceholder(),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_photo_alternate, size: 48, color: Colors.grey[500]),
        const SizedBox(height: 8),
        Text('Tap to add car image', style: TextStyle(color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold));
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool required = false, TextInputType? keyboardType}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: keyboardType == TextInputType.number ? [FilteringTextInputFormatter.digitsOnly] : null,
      validator: required ? (v) => v == null || v.isEmpty ? 'Required' : null : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
      ),
    );
  }
}
