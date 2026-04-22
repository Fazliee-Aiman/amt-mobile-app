import 'package:flutter/material.dart';
import 'package:AMT_app/Components/app_header.dart';
import 'package:AMT_app/state/app_state.dart';
// import 'package:AMT_app/Admin/admin_portal.dart';
import 'package:AMT_app/Admin/admin_dashboard.dart';
import 'package:AMT_app/Dealer/dealer_dashboard.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final PageController _controller = PageController();
  bool _isAdmin = false;
  bool _redirected = false;

  final TextEditingController _adminEmail = TextEditingController(
    text: 'admin@myori.my',
  );
  final TextEditingController _adminPass = TextEditingController(
    text: 'abcd1234',
  );
  final TextEditingController _dealerEmail = TextEditingController(
    text: 'dealer@myori.my',
  );
  final TextEditingController _dealerPass = TextEditingController(
    text: 'abcd1234',
  );

  @override
  void dispose() {
    _controller.dispose();
    _adminEmail.dispose();
    _adminPass.dispose();
    _dealerEmail.dispose();
    _dealerPass.dispose();
    super.dispose();
  }

  String _displayNameFromEmail(String email) {
    final e = email.trim().toLowerCase();
    if (e == 'dealer@myori.my') return 'Dealer MyORI';
    final local = e.split('@').first;
    if (local.isEmpty) return 'Dealer MyORI';
    return local[0].toUpperCase() + local.substring(1);
  }

  void _toggle(bool admin) {
    setState(() => _isAdmin = admin);
    _controller.animateToPage(
      admin ? 1 : 0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    if (app.role == UserRole.dealer && !_redirected) {
      _redirected = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const DealerDashboardPage()),
        );
      });
    }
    return Scaffold(
      appBar: const AppHeader(title: 'Login'),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: _RoleSwitch(
                isAdmin: _isAdmin,
                onToggleLeft: () => _toggle(false),
                onToggleRight: () => _toggle(true),
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: PageView(
                controller: _controller,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _DealerForm(
                    emailCtrl: _dealerEmail,
                    passCtrl: _dealerPass,
                    onLogin: () {
                      if (_dealerEmail.text.trim() == 'dealer@myori.my' &&
                          _dealerPass.text == 'abcd1234') {
                        final app = AppStateScope.of(context);
                        app.loginDealer(
                          _displayNameFromEmail(_dealerEmail.text.trim()),
                        );
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => const DealerDashboardPage(),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Invalid dealer credentials'),
                          ),
                        );
                      }
                    },
                  ),
                  _AdminForm(
                    emailCtrl: _adminEmail,
                    passCtrl: _adminPass,
                    onLogin: () {
                      if (_adminEmail.text.trim() == 'admin@myori.my' &&
                          _adminPass.text == 'abcd1234') {
                        final app = AppStateScope.of(context);
                        app.loginAdmin();
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => const AdminDashboardPage(),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Invalid admin credentials'),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleSwitch extends StatelessWidget {
  final bool isAdmin;
  final VoidCallback onToggleLeft;
  final VoidCallback onToggleRight;
  const _RoleSwitch({
    required this.isAdmin,
    required this.onToggleLeft,
    required this.onToggleRight,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;
        final knobW = (w - 4) / 2;
        return Stack(
          children: [
            Container(
              width: w,
              height: h,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(h / 2),
                border: Border.all(color: Colors.black12),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              left: isAdmin ? w / 2 + 2 : 2,
              top: 2,
              width: knobW,
              height: h - 4,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular((h - 4) / 2),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 6),
                  ],
                ),
              ),
            ),
            Positioned.fill(
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: onToggleLeft,
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: isAdmin
                                ? Colors.black54
                                : const Color(0xFFE60012),
                          ),
                          child: const Text('Dealer'),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: onToggleRight,
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: isAdmin
                                ? const Color(0xFFE60012)
                                : Colors.black54,
                          ),
                          child: const Text('Admin'),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DealerForm extends StatelessWidget {
  final TextEditingController emailCtrl;
  final TextEditingController passCtrl;
  final VoidCallback onLogin;
  const _DealerForm({
    required this.emailCtrl,
    required this.passCtrl,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Dealer email',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: emailCtrl,
          decoration: const InputDecoration(
            hintText: 'dealer@myori.my',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 12),
        _PasswordField(controller: passCtrl, label: 'Password'),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE60012),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: onLogin,
            icon: const Icon(Icons.store),
            label: const Text('Login as Dealer'),
          ),
        ),
      ],
    );
  }
}

class _AdminForm extends StatelessWidget {
  final TextEditingController emailCtrl;
  final TextEditingController passCtrl;
  final VoidCallback onLogin;
  const _AdminForm({
    required this.emailCtrl,
    required this.passCtrl,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Admin email',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: emailCtrl,
          decoration: const InputDecoration(
            hintText: 'admin@myori.my',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 12),
        _PasswordField(controller: passCtrl, label: 'Password'),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE60012),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: onLogin,
            icon: const Icon(Icons.admin_panel_settings),
            label: const Text('Login as Admin'),
          ),
        ),
      ],
    );
  }
}

class _PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  const _PasswordField({required this.controller, required this.label});

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: _obscure,
      decoration: InputDecoration(
        labelText: widget.label,
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
    );
  }
}
