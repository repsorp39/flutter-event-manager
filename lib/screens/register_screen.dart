import 'package:event_manager/utils/auth.dart';
import 'package:flutter/material.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstnameController = TextEditingController();
  final _lastnameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  String _gender = 'Homme';

  @override
  void dispose() {
    _firstnameController.dispose();
    _lastnameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = await AuthUtils.register(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        firstname: _firstnameController.text.trim(),
        lastname: _lastnameController.text.trim(),
        gender: _gender,
      );

      if (!mounted) return;

      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Impossible de créer le compte."),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Compte créé avec succès."),
          backgroundColor: Color(0xFF5E8C6A),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur: $e"),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE8EEF3),
              Color(0xFFDDE5EC),
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Card(
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.event_available_rounded,
                              size: 40,
                              color: Color.fromARGB(255, 118, 55, 163),
                            ),
                            SizedBox(width: 10),
                            Text(
                              "Rejoignez nous sur EventManager",
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 118, 55, 163),
                              ),
                            ),
                          ],
                        ),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            'assets/images/event_manager_13.jpg',
                            height: 240,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                       
                        const SizedBox(height: 10),
                        const Text(
                          "Créer un compte",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF3B4A5A),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Inscrivez-vous pour rejoindre les événements.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color.fromARGB(255, 118, 55, 163),
                          ),
                        ),
                        const SizedBox(height: 26),
                        TextFormField(
                          controller: _lastnameController,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: "Nom",
                            prefixIcon: const Icon(Icons.person_outline),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(08),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF9FBFD),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return "Le Nom est obligatoire.";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _firstnameController,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: "Prénom",
                            prefixIcon: const Icon(Icons.badge_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(08),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF9FBFD),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return "Le prénom est obligatoire.";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          value: _gender,
                          decoration: InputDecoration(
                            labelText: "Genre",
                            prefixIcon: const Icon(Icons.wc_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(08),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF9FBFD),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'Homme', child: Text('Homme')),
                            DropdownMenuItem(value: 'Femme', child: Text('Femme')),
                          ],
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() {
                              _gender = value;
                            });
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: "Adresse e-mail",
                            prefixIcon: const Icon(Icons.email_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(08),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF9FBFD),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return "L'e-mail est obligatoire.";
                            }
                            final email = value.trim();
                            if (!email.contains('@') || !email.contains('.')) {
                              return "Veuillez entrer un e-mail valide.";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(
                            labelText: "Mot de passe",
                            prefixIcon: const Icon(Icons.lock_outline),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(08),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF9FBFD),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Le mot de passe est obligatoire.";
                            }
                            if (value.length < 6) {
                              return "Minimum 6 caractères.";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color.fromARGB(255, 118, 55, 163),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(08),
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.4,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    "Créer un compte",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Vous avez déjà un compte ?"),
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text(
                                "Connectez-vous",
                                style: TextStyle(
                                  color: Color.fromARGB(255, 118, 55, 163),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                  
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}