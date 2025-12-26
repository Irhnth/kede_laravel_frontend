// lib/widgets/auth_sheets.dart
import 'package:flutter/material.dart';
import '../main.dart'; 
import '../screens/main_app_screen.dart'; 
import '../services/api_service.dart'; // Import Service

// --- HELPER FUNCTIONS ---
void showAuthSheet(BuildContext context, Widget child) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
            ),
            child: SingleChildScrollView(
              controller: scrollController,
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24, // Handle keyboard
                top: 24, left: 24, right: 24
              ),
              child: child,
            ),
          );
        },
      );
    },
  );
}

// --- HEADER & CUSTOM FIELD ---
class AuthSheetHeader extends StatelessWidget {
  final String title;
  const AuthSheetHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close, color: kTextColor, size: 28),
        ),
      ],
    );
  }
}

class CustomAuthField extends StatelessWidget {
  final String hintText;
  final bool isPassword;
  final TextEditingController? controller; // Tambahkan controller

  const CustomAuthField({
    super.key,
    required this.hintText,
    this.isPassword = false,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: kTextLightColor),
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      ),
    );
  }
}

// --- 1. SIGN IN SHEET (STATEFUL) ---
class SignInSheetContent extends StatefulWidget {
  const SignInSheetContent({super.key});

  @override
  State<SignInSheetContent> createState() => _SignInSheetContentState();
}

class _SignInSheetContentState extends State<SignInSheetContent> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final ApiService _apiService = ApiService();
  bool _isLoading = false;

  void _handleLogin() async {
    setState(() => _isLoading = true);
    
    final success = await _apiService.login(
      _emailController.text, 
      _passwordController.text
    );

    setState(() => _isLoading = false);

    if (success) {
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const MainAppScreen()),
        (Route<dynamic> route) => false,
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login Gagal. Cek email dan password.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AuthSheetHeader(title: 'Sign In'),
        const SizedBox(height: 24),
        CustomAuthField(
          hintText: 'Email', 
          controller: _emailController
        ),
        const SizedBox(height: 16),
        CustomAuthField(
          hintText: 'Password', 
          isPassword: true, 
          controller: _passwordController
        ),
        const SizedBox(height: 16),
        
        // ... (Bagian Forgot Password biarkan sama) ...
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {},
            child: const Text('Forgot Password?', style: TextStyle(color: kPrimaryColor)),
          ),
        ),
        const SizedBox(height: 24),
        
        ElevatedButton(
          onPressed: _isLoading ? null : _handleLogin, // Disable jika loading
          child: _isLoading 
            ? const SizedBox(
                height: 20, width: 20, 
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
              )
            : const Text('SIGN IN'),
        ),
        const SizedBox(height: 16),
        
        OutlinedButton(
          onPressed: () {
            Navigator.pop(context);
            showAuthSheet(context, const SignUpSheetContent());
          },
          child: const Text('CREATE AN ACCOUNT'),
        ),
      ],
    );
  }
}

// --- 2. SIGN UP SHEET (STATEFUL) ---
class SignUpSheetContent extends StatefulWidget {
  const SignUpSheetContent({super.key});

  @override
  State<SignUpSheetContent> createState() => _SignUpSheetContentState();
}

class _SignUpSheetContentState extends State<SignUpSheetContent> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final ApiService _apiService = ApiService();
  bool _isLoading = false;

  void _handleRegister() async {
    setState(() => _isLoading = true);

    final success = await _apiService.register(
      _nameController.text,
      _emailController.text,
      _passwordController.text,
    );

    setState(() => _isLoading = false);

    if (success) {
      if (!mounted) return;
      // Langsung masuk ke aplikasi setelah register berhasil
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const MainAppScreen()),
        (Route<dynamic> route) => false,
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registrasi Gagal. Email mungkin sudah dipakai.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AuthSheetHeader(title: 'Create account'),
        const SizedBox(height: 24),
        
        CustomAuthField(hintText: 'Full Name', controller: _nameController),
        const SizedBox(height: 16),
        CustomAuthField(hintText: 'Email', controller: _emailController),
        const SizedBox(height: 16),
        CustomAuthField(hintText: 'Password', isPassword: true, controller: _passwordController),
        const SizedBox(height: 24),
        
        ElevatedButton(
          onPressed: _isLoading ? null : _handleRegister,
          child: _isLoading 
            ? const SizedBox(
                height: 20, width: 20, 
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
              )
            : const Text('SIGN UP'),
        ),
        const SizedBox(height: 16),
        
        OutlinedButton(
          onPressed: () {
            Navigator.pop(context);
            showAuthSheet(context, const SignInSheetContent());
          },
          child: const Text('ALREADY HAVE AN ACCOUNT'),
        ),
      ],
    );
  }
}

// ... (ForgotPassSheetContent bisa dibiarkan stateless untuk saat ini) ...