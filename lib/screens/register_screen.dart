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

  double _responsiveFontSize(
    double screenWidth, {
    required double mobile,
    required double tablet,
    required double desktop,
  }) {
    if (screenWidth < 360) return mobile;
    if (screenWidth < 600) return tablet;
    return desktop;
  }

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
    final screenWidth = MediaQuery.of(context).size.width;
    final headerFontSize = _responsiveFontSize(
      screenWidth,
      mobile: 20,
      tablet: 24,
      desktop: 26,
    );
    final titleFontSize = _responsiveFontSize(
      screenWidth,
      mobile: 18,
      tablet: 24,
      desktop: 26,
    );
    final bodyFontSize = _responsiveFontSize(
      screenWidth,
      mobile: 14,
      tablet: 16,
      desktop: 16,
    );
    final footerFontSize = _responsiveFontSize(
      screenWidth,
      mobile: 13,
      tablet: 15,
      desktop: 15,
    );

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE8EEF3), Color(0xFFDDE5EC)],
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
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.event_available_rounded,
                                size: 40,
                                color: Color.fromARGB(255, 118, 55, 163),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                "Rejoignez nous sur EventManager",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: headerFontSize,
                                  fontWeight: FontWeight.bold,
                                  color: const Color.fromARGB(
                                    255,
                                    118,
                                    55,
                                    163,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Créer un compte",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: titleFontSize,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF3B4A5A),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Inscrivez-vous pour rejoindre les événements.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: bodyFontSize,
                            color: const Color.fromARGB(255, 118, 55, 163),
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
                            DropdownMenuItem(
                              value: 'Homme',
                              child: Text('Homme'),
                            ),
                            DropdownMenuItem(
                              value: 'Femme',
                              child: Text('Femme'),
                            ),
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
                              backgroundColor: const Color.fromARGB(
                                255,
                                118,
                                55,
                                163,
                              ),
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
                                : Text(
                                    "Créer un compte",
                                    style: TextStyle(
                                      fontSize: bodyFontSize,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 4,
                          runSpacing: 0,
                          children: [
                            Text(
                              "Vous avez déjà un compte ?",
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: footerFontSize),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text(
                                "Connectez-vous",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: footerFontSize,
                                  color: const Color.fromARGB(
                                    255,
                                    118,
                                    55,
                                    163,
                                  ),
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
