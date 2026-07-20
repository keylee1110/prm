import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/registration_actions.dart';
import '../../../../core/validation/form_validators.dart';

enum RegistrationRole { student, lecturer }

class RegistrationScreen extends ConsumerStatefulWidget {
  const RegistrationScreen({super.key});

  @override
  ConsumerState<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends ConsumerState<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _studentCodeController = TextEditingController();
  final _githubController = TextEditingController();
  final _jiraController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  RegistrationRole _role = RegistrationRole.student;
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _studentCodeController.dispose();
    _githubController.dispose();
    _jiraController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final actions = ref.read(registrationActionsProvider.notifier);
    final success = _role == RegistrationRole.student
        ? await actions.registerStudent(
            email: _emailController.text.trim(),
            password: _passwordController.text,
            fullName: _fullNameController.text.trim(),
            phone: FormValidators.normalizePhone(_phoneController.text),
            studentCode: _studentCodeController.text,
            githubUsername: _githubController.text,
            jiraAccountId: _jiraController.text,
          )
        : await actions.registerLecturer(
            email: _emailController.text.trim(),
            password: _passwordController.text,
            fullName: _fullNameController.text.trim(),
            phone: FormValidators.normalizePhone(_phoneController.text),
          );
    if (!mounted) return;
    if (success) {
      Navigator.pop(context, true);
      return;
    }

    final error = ref.read(registrationActionsProvider).error;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error?.toString() ?? 'Không thể đăng ký tài khoản.'),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final actionState = ref.watch(registrationActionsProvider);
    final isLoading = actionState.isLoading;
    final isStudent = _role == RegistrationRole.student;

    return Scaffold(
      appBar: AppBar(title: const Text('Đăng ký tài khoản')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Icon(
                Icons.person_add_alt_1,
                size: 64,
                color: Colors.indigo,
              ),
              const SizedBox(height: 16),
              Text(
                'Tạo tài khoản JGMS',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              SegmentedButton<RegistrationRole>(
                segments: const [
                  ButtonSegment(
                    value: RegistrationRole.student,
                    icon: Icon(Icons.school_outlined),
                    label: Text('Student'),
                  ),
                  ButtonSegment(
                    value: RegistrationRole.lecturer,
                    icon: Icon(Icons.co_present_outlined),
                    label: Text('Lecturer'),
                  ),
                ],
                selected: {_role},
                onSelectionChanged: isLoading
                    ? null
                    : (selection) => setState(() => _role = selection.single),
              ),
              const SizedBox(height: 24),
              TextFormField(
                key: const Key('registration_full_name'),
                controller: _fullNameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Họ và tên',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: _required,
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('registration_email'),
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: _emailValidator,
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('registration_phone'),
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Số điện thoại',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: FormValidators.vietnamPhone,
              ),
              if (isStudent) ...[
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('registration_student_code'),
                  controller: _studentCodeController,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Mã sinh viên (không bắt buộc)',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: _studentCodeValidator,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('registration_github'),
                  controller: _githubController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'GitHub username (không bắt buộc)',
                    prefixIcon: Icon(Icons.code),
                  ),
                  validator: _githubValidator,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('registration_jira'),
                  controller: _jiraController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Jira account ID (không bắt buộc)',
                    prefixIcon: Icon(Icons.integration_instructions_outlined),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('registration_password'),
                controller: _passwordController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Mật khẩu',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    onPressed: () => setState(
                      () => _obscurePassword = !_obscurePassword,
                    ),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                ),
                validator: _passwordValidator,
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('registration_confirm_password'),
                controller: _confirmPasswordController,
                obscureText: _obscureConfirmation,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: isLoading ? null : (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'Xác nhận mật khẩu',
                  prefixIcon: const Icon(Icons.lock_reset_outlined),
                  suffixIcon: IconButton(
                    onPressed: () => setState(
                      () => _obscureConfirmation = !_obscureConfirmation,
                    ),
                    icon: Icon(
                      _obscureConfirmation
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                ),
                validator: (value) => value != _passwordController.text
                    ? 'Mật khẩu xác nhận không khớp'
                    : null,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: isLoading ? null : _submit,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
                child: isLoading
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Đăng ký'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String? _required(String? value) =>
    value == null || value.trim().isEmpty ? 'Trường này là bắt buộc' : null;

String? _emailValidator(String? value) {
  final requiredError = _required(value);
  if (requiredError != null) return requiredError;
  return FormValidators.email(value);
}

String? _passwordValidator(String? value) {
  if (value == null || value.length < 8) {
    return 'Mật khẩu phải có ít nhất 8 ký tự';
  }
  return null;
}

String? _studentCodeValidator(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return null;
  return RegExp(r'^SE\d{6}$').hasMatch(text)
      ? null
      : 'Mã sinh viên phải có dạng SE123456';
}

String? _githubValidator(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return null;
  return RegExp(
    r'^[a-zA-Z0-9]([a-zA-Z0-9-]{0,37}[a-zA-Z0-9]|[a-zA-Z0-9])?$',
  ).hasMatch(text)
      ? null
      : 'GitHub username không hợp lệ';
}
