import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AccountPage extends StatefulWidget {
  final bool register;
  const AccountPage({super.key, this.register = false});
  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final form = GlobalKey<FormState>();
  String email = '',
      password = '',
      name = '',
      language = 'Dart',
      format = 'Очно';
  final topics = <String>{'Flutter'};
  bool adult = false, reminder = false, busy = false;
  double years = 0;
  String? error;

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final auth = FirebaseAuth.instance;
      if (!widget.register) {
        await auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        return;
      }
      await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Регистрация завершена'),
          content: SingleChildScrollView(
            child: Text(
              [
                'Имя: ${name.trim()}',
                'Email: ${email.trim()}',
                'Есть 18 лет: ${adult ? "да" : "нет"}',
                'Язык: $language',
                'Формат: $format',
                'Опыт в годах: ${years.round()}',
                'Напоминание: ${reminder ? "да" : "нет"}',
                'Темы: ${topics.isEmpty ? "не выбраны" : topics.join(", ")}',
              ].join('\n\n'),
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialog),
              child: const Text('На главный экран'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(
          () => error = switch (e.code) {
            'email-already-in-use' => 'Этот email уже зарегистрирован.',
            'weak-password' => 'Введите более сложный пароль.',
            'network-request-failed' => 'Проверьте подключение к интернету.',
            'invalid-email' => 'Проверьте адрес электронной почты.',
            'invalid-credential' ||
            'wrong-password' ||
            'user-not-found' => 'Проверьте email и пароль.',
            _ => 'Ошибка Firebase (${e.code}).',
          },
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget label(String text) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 6),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: Scaffold(
      appBar: AppBar(
        title: Text(
          widget.register ? 'Регистрация на IT-встречу' : 'Вход на IT-встречу',
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: form,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  TextFormField(
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                    onChanged: (v) => email = v,
                    validator: (v) =>
                        (v ?? '').trim().contains('@') ? null : 'Введите email',
                  ),
                  TextFormField(
                    obscureText: true,
                    enableSuggestions: false,
                    autocorrect: false,
                    decoration: const InputDecoration(labelText: 'Пароль'),
                    onChanged: (v) => password = v,
                    validator: (v) =>
                        (v ?? '').length < (widget.register ? 6 : 1)
                        ? 'Проверьте пароль'
                        : null,
                  ),
                  if (widget.register) ...[
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Как вас зовут?',
                      ),
                      onChanged: (v) => name = v,
                      validator: (v) =>
                          (v ?? '').trim().isEmpty ? 'Введите имя' : null,
                    ),
                    CheckboxListTile(
                      title: const Text('Мне есть 18 лет'),
                      value: adult,
                      onChanged: (v) => setState(() => adult = v ?? false),
                    ),
                    label('Какой язык вам интересен?'),
                    DropdownButton<String>(
                      value: language,
                      isExpanded: true,
                      items: ['Dart', 'Java', 'Python', 'Kotlin']
                          .map(
                            (v) => DropdownMenuItem(value: v, child: Text(v)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => language = v!),
                    ),
                    label('Как будете участвовать?'),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'Очно', label: Text('Очно')),
                        ButtonSegment(value: 'Онлайн', label: Text('Онлайн')),
                      ],
                      selected: {format},
                      onSelectionChanged: (v) =>
                          setState(() => format = v.first),
                    ),
                    label('Опыт программирования в годах: ${years.round()}'),
                    Slider(
                      value: years,
                      max: 20,
                      divisions: 20,
                      onChanged: (v) => setState(() => years = v),
                    ),
                    SwitchListTile(
                      title: const Text('Хотите напоминание?'),
                      value: reminder,
                      onChanged: (v) => setState(() => reminder = v),
                    ),
                    label('Какие темы вам интересны?'),
                    Wrap(
                      spacing: 8,
                      children: ['Flutter', 'Дизайн', 'AI']
                          .map(
                            (v) => FilterChip(
                              label: Text(v),
                              selected: topics.contains(v),
                              onSelected: (selected) => setState(() {
                                if (selected) {
                                  topics.add(v);
                                } else {
                                  topics.remove(v);
                                }
                              }),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  if (error != null)
                    Text(
                      error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: busy ? null : submit,
                    child: Text(
                      busy
                          ? 'Подождите…'
                          : widget.register
                          ? 'Отправить'
                          : 'Войти',
                    ),
                  ),
                  if (!widget.register)
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const AccountPage(register: true),
                              ),
                            ),
                      child: const Text('Зарегистрироваться'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
