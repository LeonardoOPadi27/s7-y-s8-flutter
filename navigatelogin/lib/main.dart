import 'package:flutter/material.dart';

// ══════════════════════════════════════════════════════════════════════════════
// ENTRY POINT
// ══════════════════════════════════════════════════════════════════════════════

void main() => runApp(const AppRoot());

// ══════════════════════════════════════════════════════════════════════════════
// MODELO
// ══════════════════════════════════════════════════════════════════════════════

class Person {
  final String name;
  final int age;
  final String username;
  final DateTime loginDate;
  late final String avatarInitials;

  Person({
    required this.name,
    required this.age,
    required this.username,
    required this.loginDate,
  }) {
    avatarInitials =
        name.trim().split(' ').take(2).map((w) => w[0]).join().toUpperCase();
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// ESTADO GLOBAL (singleton, sin paquetes externos)
// ══════════════════════════════════════════════════════════════════════════════

class AppState {
  AppState._();
  static final AppState instance = AppState._();

  final List<Person> people = [
    Person(name: 'Ana García',    age: 28, username: 'ana.garcia',  loginDate: DateTime(2024, 3, 15, 9,  30)),
    Person(name: 'Carlos López',  age: 34, username: 'clopez',       loginDate: DateTime(2024, 3, 14, 14, 45)),
    Person(name: 'María Torres',  age: 22, username: 'mariatorres',  loginDate: DateTime(2024, 3, 16, 8,  0)),
    Person(name: 'Diego Ramírez', age: 41, username: 'dramirez',     loginDate: DateTime(2024, 3, 13, 11, 15)),
    Person(name: 'Sofía Mendoza', age: 26, username: 'sofi.mendoza', loginDate: DateTime(2024, 3, 12, 17, 20)),
  ];

  String loggedUser = '';

  List<Person> get sorted {
    final copy = [...people];
    copy.sort((a, b) => a.name.compareTo(b.name));
    return copy;
  }

  void addPerson(Person p) => people.add(p);
}

// ══════════════════════════════════════════════════════════════════════════════
// TOKENS DE DISEÑO  (sin const Colors.white para evitar warning en Web)
// ══════════════════════════════════════════════════════════════════════════════

const Color kInk    = Color(0xFF0D0D14);
const Color kAccent = Color(0xFF4B52E8);
const Color kMuted  = Color(0xFF8A8AA8);
const Color kBg     = Color(0xFFF5F5FA);
const Color kCard   = Color(0xFFFFFFFF);   // blanco como Color literal (OK en web)
const Color kBorder = Color(0xFFE4E4EF);
const Color kGreen  = Color(0xFF0DA882);
const Color kRed    = Color(0xFFE84B4B);

TextStyle display(double sz, {Color color = kInk, FontWeight fw = FontWeight.w700}) =>
    TextStyle(fontSize: sz, fontWeight: fw, color: color, letterSpacing: -0.4);

TextStyle body(double sz, {Color color = kInk, FontWeight fw = FontWeight.w400}) =>
    TextStyle(fontSize: sz, fontWeight: fw, color: color);

// ══════════════════════════════════════════════════════════════════════════════
// ROOT + RUTAS
// ══════════════════════════════════════════════════════════════════════════════

class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'People App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: kBg,
        colorScheme: ColorScheme.fromSeed(seedColor: kAccent),
        appBarTheme: const AppBarTheme(
          backgroundColor: kCard,
          foregroundColor: kInk,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: kInk),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: kCard,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border:        OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kBorder)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kBorder)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kAccent, width: 1.5)),
          errorBorder:   OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kRed)),
          labelStyle: const TextStyle(color: kMuted, fontSize: 14),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kAccent,
            foregroundColor: kCard,
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      // ── RUTAS ──────────────────────────────────────────────────────────────
      initialRoute: '/login',
      routes: {
        '/login':    (_) => const LoginScreen(),
        '/menu':     (_) => const MenuScreen(),
        '/register': (_) => const RegisterScreen(),
        '/list':     (_) => const PeopleListScreen(),
      },
      // /profile necesita pasar un objeto Person como argumento
      onGenerateRoute: (settings) {
        if (settings.name == '/profile') {
          final person = settings.arguments as Person;
          return MaterialPageRoute(builder: (_) => ProfileScreen(person: person));
        }
        return null;
      },
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// SCREEN 1 · LOGIN
// navigate: pushReplacementNamed('/menu')  ← no puede volver con Back
// ══════════════════════════════════════════════════════════════════════════════

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userCtrl = TextEditingController(text: 'admin');
  final _passCtrl = TextEditingController(text: '1234');
  bool _obscure = true;
  String? _error;

  void _login() {
    final u = _userCtrl.text.trim();
    final p = _passCtrl.text.trim();
    if (u.isEmpty || p.isEmpty) {
      setState(() => _error = 'Completa usuario y contraseña');
      return;
    }
    AppState.instance.loggedUser = u;
    Navigator.pushReplacementNamed(context, '/menu');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Logo
                  Container(
                    width: 52, height: 52,
                    decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.people_rounded, color: kCard, size: 28),
                  ),
                  const SizedBox(height: 28),
                  Text('Bienvenido', style: display(30)),
                  const SizedBox(height: 6),
                  Text('Inicia sesión para continuar', style: body(15, color: kMuted)),
                  const SizedBox(height: 40),

                  // Campo usuario
                  TextField(
                    controller: _userCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Usuario',
                      prefixIcon: Icon(Icons.person_outline, size: 20, color: kMuted),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Campo contraseña
                  TextField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      prefixIcon: const Icon(Icons.lock_outline, size: 20, color: kMuted),
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),

                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(_error!, style: const TextStyle(color: kRed, fontSize: 13)),
                  ],
                  const SizedBox(height: 28),

                  ElevatedButton(onPressed: _login, child: const Text('Ingresar')),
                  const SizedBox(height: 14),
                  Center(
                    child: Text('Demo: cualquier usuario y contraseña', style: body(12, color: kMuted)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// SCREEN 2 · MENÚ
// navigate → pushNamed('/register') | pushNamed('/list') | pushReplacementNamed('/login')
// ══════════════════════════════════════════════════════════════════════════════

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AppState.instance.loggedUser;

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 32),

                  // Header
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Hola, $user 👋', style: display(22)),
                            const SizedBox(height: 4),
                            Text('¿Qué deseas hacer?', style: body(14, color: kMuted)),
                          ],
                        ),
                      ),
                      _Avatar(initials: user.isNotEmpty ? user[0].toUpperCase() : 'U'),
                    ],
                  ),
                  const SizedBox(height: 36),

                  Text('MENÚ', style: body(11, color: kMuted, fw: FontWeight.w700)),
                  const SizedBox(height: 12),

                  // Opción 1
                  _MenuCard(
                    icon: Icons.person_add_alt_1_rounded,
                    label: 'Registrar Persona',
                    subtitle: 'Agregar un nuevo registro',
                    color: kAccent,
                    onTap: () => Navigator.pushNamed(context, '/register'),
                  ),
                  const SizedBox(height: 12),

                  // Opción 2
                  _MenuCard(
                    icon: Icons.format_list_bulleted_rounded,
                    label: 'Lista de Personas',
                    subtitle: 'Ver todos los registros ordenados A–Z',
                    color: kGreen,
                    onTap: () => Navigator.pushNamed(context, '/list'),
                  ),

                  const Spacer(),

                  // Cerrar sesión
                  _LogoutButton(onTap: () {
                    AppState.instance.loggedUser = '';
                    Navigator.pushReplacementNamed(context, '/login');
                  }),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Widgets del Menú ──────────────────────────────────────────────────────────

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  const _MenuCard({required this.icon, required this.label, required this.subtitle, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 46, height: 46,
              decoration: BoxDecoration(
                color: color.withAlpha(26), // 0.10 opacity
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: body(15, fw: FontWeight.w600)),
                  const SizedBox(height: 3),
                  Text(subtitle, style: body(13, color: kMuted)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: kMuted, size: 22),
          ],
        ),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  final VoidCallback onTap;
  const _LogoutButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kRed.withAlpha(18),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kRed.withAlpha(40)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded, color: kRed, size: 20),
            SizedBox(width: 10),
            Text('Cerrar Sesión', style: TextStyle(color: kRed, fontWeight: FontWeight.w600, fontSize: 15)),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String initials;
  const _Avatar({required this.initials});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 22,
      backgroundColor: kAccent.withAlpha(30),
      child: Text(initials, style: const TextStyle(color: kAccent, fontWeight: FontWeight.w700, fontSize: 17)),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// SCREEN 3 · REGISTRAR PERSONA
// navigate: pop() → vuelve al caller (/menu o /list)
// ══════════════════════════════════════════════════════════════════════════════

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _nameCtrl  = TextEditingController();
  final _ageCtrl   = TextEditingController();
  final _userCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    AppState.instance.addPerson(Person(
      name:      _nameCtrl.text.trim(),
      age:       int.tryParse(_ageCtrl.text.trim()) ?? 0,
      username:  _userCtrl.text.trim(),
      loginDate: DateTime.now(),
    ));

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('${_nameCtrl.text.trim()} registrado ✓'),
      backgroundColor: kGreen,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));

    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) Navigator.pop(context); // ← vuelve al caller
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBar('Registrar Persona', context),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info banner
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: kAccent.withAlpha(18),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(children: [
                      Icon(Icons.info_outline_rounded, color: kAccent, size: 16),
                      SizedBox(width: 8),
                      Text('Completa los 5 campos obligatorios',
                          style: TextStyle(color: kAccent, fontSize: 13, fontWeight: FontWeight.w500)),
                    ]),
                  ),
                  const SizedBox(height: 24),

                  // 5 campos
                  _Field(label: 'Nombre completo',    ctrl: _nameCtrl,  icon: Icons.badge_outlined,           type: TextInputType.name,         hint: 'Ej: Ana García'),
                  _Field(label: 'Edad',               ctrl: _ageCtrl,   icon: Icons.cake_outlined,             type: TextInputType.number,       hint: 'Ej: 28', isNumeric: true),
                  _Field(label: 'Nombre de usuario',  ctrl: _userCtrl,  icon: Icons.alternate_email,           type: TextInputType.text,         hint: 'Ej: ana.garcia'),
                  _Field(label: 'Correo electrónico', ctrl: _emailCtrl, icon: Icons.mail_outline_rounded,      type: TextInputType.emailAddress, hint: 'Ej: ana@email.com'),
                  _Field(label: 'Teléfono',           ctrl: _phoneCtrl, icon: Icons.phone_outlined,            type: TextInputType.phone,        hint: 'Ej: +51 999 999 999'),

                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.check_rounded, size: 20),
                    label: const Text('Guardar Persona'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final IconData icon;
  final TextInputType type;
  final String hint;
  final bool isNumeric;
  const _Field({required this.label, required this.ctrl, required this.icon, required this.type, this.hint = '', this.isNumeric = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: ctrl,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          hintStyle: const TextStyle(color: kMuted, fontSize: 13),
          prefixIcon: Icon(icon, size: 20, color: kMuted),
        ),
        validator: (v) {
          if (v == null || v.trim().isEmpty) return 'Campo requerido';
          if (isNumeric && int.tryParse(v.trim()) == null) return 'Debe ser un número';
          return null;
        },
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// SCREEN 4 · LISTA DE PERSONAS
// navigate: pushNamed('/profile', arguments: person) | await pushNamed('/register')
// ══════════════════════════════════════════════════════════════════════════════

class PeopleListScreen extends StatefulWidget {
  const PeopleListScreen({super.key});
  @override
  State<PeopleListScreen> createState() => _PeopleListScreenState();
}

class _PeopleListScreenState extends State<PeopleListScreen> {
  String _query = '';

  List<Person> get _filtered {
    final all = AppState.instance.sorted;
    if (_query.isEmpty) return all;
    final q = _query.toLowerCase();
    return all.where((p) => p.name.toLowerCase().contains(q) || p.username.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;

    return Scaffold(
      appBar: _appBar('Lista de Personas', context),
      body: Column(
        children: [
          // Buscador
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Buscar por nombre o usuario...',
                prefixIcon: Icon(Icons.search_rounded, size: 20, color: kMuted),
              ),
            ),
          ),

          // Contador + badge orden
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
            child: Row(
              children: [
                Text('${list.length} persona${list.length != 1 ? 's' : ''}', style: body(13, color: kMuted)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: kBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: kBorder),
                  ),
                  child: const Row(children: [
                    Icon(Icons.sort_by_alpha_rounded, size: 13, color: kMuted),
                    SizedBox(width: 4),
                    Text('A–Z', style: TextStyle(fontSize: 11, color: kMuted)),
                  ]),
                ),
              ],
            ),
          ),

          // ListView
          Expanded(
            child: list.isEmpty
                ? Center(child: Text('Sin resultados', style: body(15, color: kMuted)))
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (ctx, i) => _PersonTile(person: list[i]),
                  ),
          ),
        ],
      ),

      // FAB → /register; al volver, setState refresca la lista
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kAccent,
        foregroundColor: kCard,
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('Nuevo'),
        onPressed: () async {
          await Navigator.pushNamed(context, '/register');
          setState(() {}); // refresca con el nuevo registro
        },
      ),
    );
  }
}

class _PersonTile extends StatelessWidget {
  final Person person;
  const _PersonTile({required this.person});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => Navigator.pushNamed(context, '/profile', arguments: person),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: kBorder),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: kAccent.withAlpha(30),
              child: Text(person.avatarInitials,
                  style: const TextStyle(color: kAccent, fontWeight: FontWeight.w700, fontSize: 13)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(person.name, style: body(15, fw: FontWeight.w600)),
                  const SizedBox(height: 3),
                  Text('@${person.username}', style: body(13, color: kMuted)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: kBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: kBorder),
              ),
              child: Text('${person.age} años', style: body(12, color: kMuted)),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded, color: kMuted, size: 20),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// SCREEN 5 · PERFIL
// navigate: recibe Person via arguments → pop() → vuelve a /list
// ══════════════════════════════════════════════════════════════════════════════

class ProfileScreen extends StatelessWidget {
  final Person person;
  const ProfileScreen({super.key, required this.person});

  String _fmt(DateTime d) {
    const m = ['ene','feb','mar','abr','may','jun','jul','ago','sep','oct','nov','dic'];
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '${d.day} ${m[d.month - 1]} ${d.year}  $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: CustomScrollView(
        slivers: [
          // SliverAppBar expandible con avatar
          SliverAppBar(
            expandedHeight: 230,
            pinned: true,
            backgroundColor: kCard,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: kCard,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 56),
                    // Icono de imagen (avatar con iniciales)
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: kAccent.withAlpha(30),
                      child: Text(
                        person.avatarInitials,
                        style: const TextStyle(color: kAccent, fontSize: 32, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(person.name, style: display(20)),
                    const SizedBox(height: 4),
                    Text('@${person.username}', style: body(14, color: kMuted)),
                  ],
                ),
              ),
            ),
          ),

          // Cuerpo del perfil
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('INFORMACIÓN', style: body(11, color: kMuted, fw: FontWeight.w700)),
                      const SizedBox(height: 12),

                      // Tarjeta con los 4 campos del perfil
                      Container(
                        decoration: BoxDecoration(
                          color: kCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: kBorder),
                        ),
                        child: Column(
                          children: [
                            _InfoRow(icon: Icons.badge_outlined,          label: 'Nombre completo', value: person.name),
                            _divider(),
                            _InfoRow(icon: Icons.cake_outlined,           label: 'Edad',            value: '${person.age} años'),
                            _divider(),
                            _InfoRow(icon: Icons.alternate_email_rounded, label: 'Usuario',          value: '@${person.username}'),
                            _divider(),
                            _InfoRow(icon: Icons.access_time_rounded,     label: 'Fecha de login',  value: _fmt(person.loginDate)),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(50),
                          side: const BorderSide(color: kBorder),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          foregroundColor: kInk,
                        ),
                        icon: const Icon(Icons.arrow_back_rounded, size: 18),
                        label: const Text('Volver a la lista'),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => const Divider(height: 1, color: kBorder, indent: 16, endIndent: 16);
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: kMuted),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: body(12, color: kMuted)),
                const SizedBox(height: 3),
                Text(value, style: body(15, fw: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// HELPER: AppBar reutilizable con línea inferior
// ══════════════════════════════════════════════════════════════════════════════

PreferredSizeWidget _appBar(String title, BuildContext context) {
  return AppBar(
    title: Text(title),
    leading: const BackButton(),
    bottom: const PreferredSize(
      preferredSize: Size.fromHeight(1),
      child: Divider(height: 1, color: kBorder),
    ),
  );
}