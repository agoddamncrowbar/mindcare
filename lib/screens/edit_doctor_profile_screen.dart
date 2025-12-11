import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class EditDoctorProfileScreen extends StatefulWidget {
  const EditDoctorProfileScreen({super.key});

  @override
  State<EditDoctorProfileScreen> createState() => _EditDoctorProfileScreenState();
}

class _EditDoctorProfileScreenState extends State<EditDoctorProfileScreen> {
  final uid = FirebaseAuth.instance.currentUser!.uid;
  late final DatabaseReference ref = FirebaseDatabase.instance.ref("doctors/$uid");

  final _fullNameController = TextEditingController();
  final _organizationController = TextEditingController();
  final _qualificationController = TextEditingController();
  final _yearsExperienceController = TextEditingController();
  final _bioController = TextEditingController();
  final _contactController = TextEditingController();

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final snapshot = await ref.get();
    final data = snapshot.value as Map?;
    if (data != null) {
      setState(() {
        _fullNameController.text = data["fullName"] ?? '';
        _organizationController.text = data["organization"] ?? '';
        _qualificationController.text = data["qualification"] ?? '';
        _contactController.text = data["contact"] ?? '';
        _yearsExperienceController.text = (data["yearsExperience"] ?? 0).toString();
        _bioController.text = data["bio"] ?? '';
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (_fullNameController.text.isEmpty || _qualificationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in Name and Qualification.")),
      );
      return;
    }

    try {
      await ref.update({
        "fullName": _fullNameController.text.trim(),
        "organization": _organizationController.text.trim(),
        "qualification": _qualificationController.text.trim(),
        "yearsExperience": int.tryParse(_yearsExperienceController.text.trim()) ?? 0,
        "contact": _contactController.text.trim(),
        "bio": _bioController.text.trim(),
      });
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to save profile: $e")),
        );
      }
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _organizationController.dispose();
    _qualificationController.dispose();
    _yearsExperienceController.dispose();
    _bioController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6B9080);
    const secondaryColor = Color(0xFFA4C3B2);
    const bgColor = Color(0xFFF6FFF8);
    const surfaceColor = Color(0xFFFFFFFF);
    const textPrimary = Color(0xFF2F3E46);
    const textSecondary = Color(0xFF757575);

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: surfaceColor,
          title: const Text(
            "Edit Profile",
            style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, color: primaryColor),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: surfaceColor,
        elevation: 2,
        title: const Text(
          "Edit Doctor Profile",
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, color: primaryColor),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.save, color: primaryColor),
            onPressed: _saveProfile,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildTextField(_fullNameController, "Full Name", textPrimary, textSecondary, surfaceColor, secondaryColor),
            const SizedBox(height: 12),
            _buildTextField(_organizationController, "Organization", textPrimary, textSecondary, surfaceColor, secondaryColor),
            const SizedBox(height: 12),
            _buildTextField(_qualificationController, "Qualification", textPrimary, textSecondary, surfaceColor, secondaryColor),
            const SizedBox(height: 12),
            _buildTextField(_contactController, "Contact", textPrimary, textSecondary, surfaceColor, secondaryColor, keyboardType: TextInputType.phone),
            const SizedBox(height: 12),
            _buildTextField(_yearsExperienceController, "Years of Experience", textPrimary, textSecondary, surfaceColor, secondaryColor, keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            _buildTextField(_bioController, "Bio", textPrimary, textSecondary, surfaceColor, secondaryColor, maxLines: 5),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    Color textColor,
    Color hintColor,
    Color fillColor,
    Color borderColor, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: TextStyle(color: textColor, fontFamily: 'Lato'),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: hintColor),
        filled: true,
        fillColor: fillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: const Color(0xFF6B9080), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }
}
