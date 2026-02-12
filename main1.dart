import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'IYAPP',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: const SplashScreen(),
      );
}

// ===================== AUTH =====================
class AuthService {
  static final Map<String, String> _users = {"test@gmail.com": "12345678"};
  
  static bool login(String e, String p) => _users[e] == p;
  
  static bool signup(String e, String p) {
    if (_users.containsKey(e)) return false;
    _users[e] = p;
    return true;
  }
}

// ===================== SPLASH =====================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _c;
  
  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _c.forward();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
      }
    });
  }
  
  @override
  void dispose() {
    _c.dispose();
    super.dispose(); // SA TE MANKE AN!
  }
  
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: FadeTransition(
            opacity: _c,
            child: ScaleTransition(
              scale: CurvedAnimation(parent: _c, curve: Curves.easeOutBack),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.phone_android, size: 100, color: Colors.blue),
                  SizedBox(height: 20),
                  Text("IYAPP", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blue)),
                  SizedBox(height: 10),
                  Text("Welcor", style: TextStyle(fontSize: 16, color: Colors.grey)),
                ],
              ),
            ),
          ),
        ),
      );
}

// ===================== KEYBOARD =====================
typedef OnKey = void Function(String);

class CustomKeyboard extends StatelessWidget {
  final bool upper, symbol, email;
  final OnKey onKey;
  final VoidCallback onBack, onShift, onSymbol;
  
  const CustomKeyboard({
    super.key,
    required this.upper,
    required this.symbol,
    required this.email,
    required this.onKey,
    required this.onBack,
    required this.onShift,
    required this.onSymbol,
  });

  @override
  Widget build(BuildContext context) => Container(
        color: Colors.grey.shade200,
        padding: const EdgeInsets.only(bottom: 16, top: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (symbol) ..._buildSymbols(),
            if (!symbol) ..._buildLetters(),
            const SizedBox(height: 10),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _btn(Icons.arrow_upward, onShift),
              const SizedBox(width: 5),
              _btnText('123', onSymbol),
              const SizedBox(width: 5),
              _btn(Icons.backspace, onBack),
              const SizedBox(width: 5),
              _btnText('Space', () => onKey(' ')),
              if (email) ...[
                const SizedBox(width: 5),
                _btnText('@', () => onKey('@')),
                const SizedBox(width: 5),
                _btnText('.com', () => onKey('.com')),
              ]
            ])
          ],
        ),
      );

  List<Widget> _buildLetters() {
    final List<List<String>> letters = const [
      ['q','w','e','r','t','y','u','i','o','p'],
      ['a','s','d','f','g','h','j','k','l'],
      ['z','x','c','v','b','n','m'],
    ];
    return letters.map((row) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: row.map((k) => _btnKey(upper ? k.toUpperCase() : k)).toList(),
    )).toList();
  }

  List<Widget> _buildSymbols() {
    final List<List<String>> symbols = const [
      ['1','2','3','4','5','6','7','8','9','0'],
      ['@', '.', '_', '-', '+', '/', '*', '#', '%'],
    ];
    return symbols.map((row) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: row.map((k) => _btnKey(k)).toList(),
    )).toList();
  }

  Widget _btnKey(String k) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        child: ElevatedButton(
          onPressed: () => onKey(k),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(40, 50),
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          ),
          child: Text(k, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      );

  Widget _btn(IconData i, VoidCallback on) => ElevatedButton(
        onPressed: on,
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(60, 50),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
        child: Icon(i),
      );

  Widget _btnText(String t, VoidCallback on) => ElevatedButton(
        onPressed: on,
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(60, 50),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.bold)),
      );
}

// ===================== LOGIN =====================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final eCtrl = TextEditingController();
  final pCtrl = TextEditingController();
  
  bool _visible = false;
  bool showKeyboard = false;
  bool upper = false;
  bool symbol = false;
  String active = '';

  @override
  void dispose() {
    eCtrl.dispose();
    pCtrl.dispose();
    super.dispose();
  }

  void login() {
    if (_form.currentState!.validate()) {
      if (AuthService.login(eCtrl.text, pCtrl.text)) {
        Navigator.pushAndRemoveUntil(
          context, 
          MaterialPageRoute(builder: (_) => HomeScreen(email: eCtrl.text)), 
          (r) => false
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Imèl oswa modpas pa kòrèk, ou fe ere ladan l !"), backgroundColor: Colors.red)
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        body: GestureDetector(
          onTap: () => setState(() => showKeyboard = false),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                const Icon(Icons.phone_android, size: 80, color: Colors.blue),
                const Text("IYAPP", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.blue)),
                const Text("Welcor", style: TextStyle(fontSize: 18, color: Colors.grey)),
                const SizedBox(height: 40),
                Expanded(
                  child: Form(
                    key: _form,
                    child: Column(children: [
                      _field(eCtrl, "Email", Icons.email, (v) {
                        if (v == null || v.isEmpty) return "Tanpri mete imèl ou";
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}').hasMatch(v)) return "Imèl ou pa kòrèk";
                        return null;
                      }, () {
                        setState(() {
                          showKeyboard = true;
                          active = 'email';
                          symbol = false;
                        });
                      }),
                      const SizedBox(height: 16),
                      _passField(pCtrl, _visible, (v) {
                        if (v == null || v.isEmpty) return "Tanpri mete modpas ou";
                        return null;
                      }, () => setState(() => _visible = !_visible), () {
                        setState(() {
                          showKeyboard = true;
                          active = 'password';
                          symbol = false;
                        });
                      }),
                      const SizedBox(height: 24),
                      _btnLogin('Log In', login),
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Text("ou poko gen kont, kreye youn? ", style: TextStyle(color: Colors.grey)),
                        TextButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupScreen())),
                          child: const Text("Sign Up", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold))
                        )
                      ])
                    ]),
                  ),
                ),
                if (showKeyboard)
                  CustomKeyboard(
                    upper: upper,
                    symbol: symbol,
                    email: active == 'email',
                    onKey: _onKey,
                    onBack: _onBack,
                    onShift: () => setState(() => upper = !upper),
                    onSymbol: () => setState(() => symbol = !symbol),
                  )
              ]),
            ),
          ),
        ),
      );

  void _onKey(String k) {
    setState(() {
      if (active == 'email') eCtrl.text += k;
      if (active == 'password') pCtrl.text += k;
    });
  }

  void _onBack() {
    setState(() {
      if (active == 'email' && eCtrl.text.isNotEmpty) {
        eCtrl.text = eCtrl.text.substring(0, eCtrl.text.length - 1);
      }
      if (active == 'password' && pCtrl.text.isNotEmpty) {
        pCtrl.text = pCtrl.text.substring(0, pCtrl.text.length - 1);
      }
    });
  }
}

// ===================== SIGNUP =====================
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _form = GlobalKey<FormState>();
  final eCtrl = TextEditingController();
  final pCtrl = TextEditingController();
  final cCtrl = TextEditingController();
  
  bool _visible = false;
  bool _cVisible = false;
  bool showKeyboard = false;
  bool upper = false;
  bool symbol = false;
  String active = '';

  @override
  void dispose() {
    eCtrl.dispose();
    pCtrl.dispose();
    cCtrl.dispose();
    super.dispose();
  }

  void signup() {
    if (_form.currentState!.validate()) {
      if (AuthService.signup(eCtrl.text, pCtrl.text)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Enskripsyon reyisi ak sikse!"), backgroundColor: Colors.green)
        );
        Future.delayed(const Duration(seconds: 2), () => Navigator.pop(context));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Imèl sa deja egziste!"), backgroundColor: Colors.red)
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text("Kreye Kont Ou, stp"),
          centerTitle: true,
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
        body: GestureDetector(
          onTap: () => setState(() => showKeyboard = false),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                const Icon(Icons.person_add, size: 80, color: Colors.blue),
                const Text("Ou ka kreye Nouvo Kont sou App la", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue)),
                const SizedBox(height: 30),
                Expanded(
                  child: Form(
                    key: _form,
                    child: Column(children: [
                      _field(eCtrl, "Email", Icons.email, (v) {
                        if (v == null || v.isEmpty) return "Tanpri mete imèl ou";
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}').hasMatch(v)) return "Imèl la pa kòrèk !";
                        return null;
                      }, () => setState(() {
                        showKeyboard = true;
                        active = 'email';
                        symbol = false;
                      })),
                      const SizedBox(height: 16),
                      _passField(pCtrl, _visible, (v) {
                        if (v == null || v.isEmpty) return "Tanpri antre modpas ou";
                        if (v.length < 8) return "Modpas la dwe gen 8 karaktè pou pipiti";
                        return null;
                      }, () => setState(() => _visible = !_visible), () => setState(() {
                        showKeyboard = true;
                        active = 'password';
                        symbol = false;
                      })),
                      const SizedBox(height: 16),
                      _passField(cCtrl, _cVisible, (v) {
                        if (v != pCtrl.text) return "Modpas yo pa menmjan, ou fe yon ere pandan w ap antre Modpas la";
                        return null;
                      }, () => setState(() => _cVisible = !_cVisible), () => setState(() {
                        showKeyboard = true;
                        active = 'confirm';
                        symbol = false;
                      }), label: "Confirm Password", icon: Icons.lock_outline),
                      const SizedBox(height: 24),
                      _btnLogin('Sign Up', signup),
                    ]),
                  ),
                ),
                if (showKeyboard)
                  CustomKeyboard(
                    upper: upper,
                    symbol: symbol,
                    email: active == 'email',
                    onKey: _onKey,
                    onBack: _onBack,
                    onShift: () => setState(() => upper = !upper),
                    onSymbol: () => setState(() => symbol = !symbol),
                  )
              ]),
            ),
          ),
        ),
      );

  void _onKey(String k) {
    setState(() {
      if (active == 'email') eCtrl.text += k;
      if (active == 'password') pCtrl.text += k;
      if (active == 'confirm') cCtrl.text += k;
    });
  }

  void _onBack() {
    setState(() {
      if (active == 'email' && eCtrl.text.isNotEmpty) {
        eCtrl.text = eCtrl.text.substring(0, eCtrl.text.length - 1);
      }
      if (active == 'password' && pCtrl.text.isNotEmpty) {
        pCtrl.text = pCtrl.text.substring(0, pCtrl.text.length - 1);
      }
      if (active == 'confirm' && cCtrl.text.isNotEmpty) {
        cCtrl.text = cCtrl.text.substring(0, cCtrl.text.length - 1);
      }
    });
  }
}

// ===================== HOME =====================
class HomeScreen extends StatelessWidget {
  final String email;
  const HomeScreen({super.key, required this.email});
  
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text("Byenveni sou App mwen kreye a"),
          centerTitle: true,
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          automaticallyImplyLeading: false,
        ),
        body: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.check_circle, size: 100, color: Colors.green),
            const SizedBox(height: 20),
            const Text("Byenveni sou App mwen kreye a !", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.blue)),
            const SizedBox(height: 10),
            Text(email, style: const TextStyle(fontSize: 18, color: Colors.grey)),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () => Navigator.pushAndRemoveUntil(
                context, 
                MaterialPageRoute(builder: (_) => const LoginScreen()), 
                (r) => false
              ),
              icon: const Icon(Icons.logout),
              label: const Text("Dekonekte_sou_App_La"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            )
          ]),
        ),
      );
}

// ===================== WIDGETS =====================
Widget _field(TextEditingController c, String l, IconData i, String? Function(String?)? v, VoidCallback onTap) => TextFormField(
      controller: c,
      readOnly: true,
      decoration: InputDecoration(
        labelText: l,
        prefixIcon: Icon(i, color: Colors.blue),
        suffixIcon: c.text.isNotEmpty 
          ? IconButton(icon: const Icon(Icons.clear, color: Colors.grey), onPressed: () => c.clear()) 
          : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey.shade100,
      ),
      validator: v,
      onTap: onTap,
    );

Widget _passField(
  TextEditingController c, 
  bool visible, 
  String? Function(String?)? v, 
  VoidCallback toggle, 
  VoidCallback onTap, {
  String label = "Password", 
  IconData icon = Icons.lock
}) => TextFormField(
      controller: c,
      readOnly: true,
      obscureText: !visible,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blue),
        suffixIcon: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(
            icon: Icon(visible ? Icons.visibility : Icons.visibility_off, color: Colors.grey),
            onPressed: toggle,
          ),
          if (c.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear, color: Colors.grey),
              onPressed: () => c.clear(),
            ),
        ]),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey.shade100,
      ),
      validator: v,
      onTap: onTap,
    );

Widget _btnLogin(String t, VoidCallback on) => ElevatedButton(
      onPressed: on,
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 50),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(t, style: const TextStyle(fontSize: 18)),
    );