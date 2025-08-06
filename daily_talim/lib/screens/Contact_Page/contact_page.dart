import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;


// Contact Page



class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  _ContactPageState createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  String? _selectedCategory;
  bool _isSubmitting = false;

  final _formKey = GlobalKey<FormState>();

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return; // Return if the form is not valid
    }

    setState(() {
      _isSubmitting = true;
    });

    final url = Uri.parse("https://yourapi.com/contact"); // আপনার API URL দিন
    final headers = {"Content-Type": "application/json"};
    final body = jsonEncode({
      "name": _nameController.text,
      "email": _emailController.text,
      "phone": _phoneController.text,
      "category": _selectedCategory,
      "subject": _subjectController.text,
      "message": _messageController.text,
    });

    try {
      final response = await http.post(url, headers: headers, body: body);

      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        _showMessage("আপনার বার্তা সফলভাবে পাঠানো হয়েছে!");
        _clearFields();
      } else {
        _showMessage("❌ কিছু ভুল হয়েছে! আবার চেষ্টা করুন।");
      }
    } catch (error) {
      _showMessage("⚠️ নেটওয়ার্ক সমস্যার কারণে সাবমিট করতে ব্যর্থ!");
      print("Error: $error");
    }

    setState(() {
      _isSubmitting = false;
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 2),
    ));
  }

  void _clearFields() {
    _nameController.clear();
    _emailController.clear();
    _phoneController.clear();
    _subjectController.clear();
    _messageController.clear();
    setState(() {
      _selectedCategory = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("যোগাযোগ"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 15),

                _buildTextField("পূর্ণ নাম", _nameController, validator: (value) {
                  if (value!.isEmpty) return 'দয়া করে পূর্ণ নাম লিখুন';
                  return null;
                }),

                _buildTextField("ইমেইল ঠিকানা", _emailController, validator: (value) {
                  if (value!.isEmpty) return 'দয়া করে ইমেইল ঠিকানা লিখুন';
                  return null;
                }),

                _buildTextField("ফোন নম্বর", _phoneController, validator: (value) {
                  if (value!.isEmpty) return 'দয়া করে ফোন নম্বর লিখুন';
                  return null;
                }),

                _buildDropdownField(),

                _buildTextField("বিষয়", _subjectController),

                _buildTextField("বার্তা", _messageController, maxLines: 4),

                SizedBox(
                  width: double.infinity,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _handleSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: _isSubmitting
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("জমা দিন", style: TextStyle(fontSize: 18, color: Colors.black)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {String? Function(String?)? validator, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey[200],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
        ),
        validator: validator,
      ),
    );
  }

  Widget _buildDropdownField() {
    return DropdownButtonFormField<String>(
      decoration: const InputDecoration(
        labelText: "প্রকার",
        border: OutlineInputBorder(),
      ),
      value: _selectedCategory,
      items: const [
        DropdownMenuItem(value: "জিজ্ঞাসা", child: Text("জিজ্ঞাসা")),
        DropdownMenuItem(value: "মতামত", child: Text("মতামত")),
        DropdownMenuItem(value: "পরামর্শ", child: Text("পরামর্শ")),
        DropdownMenuItem(value: "অভিযোগ", child: Text("অভিযোগ")),
      ],
      onChanged: (value) {
        setState(() {
          _selectedCategory = value;
        });
      },
      validator: (value) {
        if (value == null) return 'একটি ক্যাটাগরি নির্বাচন করুন';
        return null;
      },
    );
  }
}
