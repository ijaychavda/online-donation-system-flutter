import 'package:flutter/material.dart';

import '../../hub_scope.dart';
import '../../hub_theme.dart';
import '../../hub_utils.dart';
import '../../models.dart';
import '../../widgets/hub_common.dart';

class AdminUserFormScreen extends StatefulWidget {
  final HubUser? existing;

  const AdminUserFormScreen({super.key, this.existing});

  @override
  State<AdminUserFormScreen> createState() => _AdminUserFormScreenState();
}

class _AdminUserFormScreenState extends State<AdminUserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _bio;
  final _password = TextEditingController();
  late HubRole _role;
  bool _obscure = true;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final user = widget.existing;
    _name = TextEditingController(text: user?.fullName ?? '');
    _email = TextEditingController(text: user?.email ?? '');
    _phone = TextEditingController(text: user?.phone ?? '');
    _bio = TextEditingController(text: user?.bio ?? '');
    _role = user?.role ?? HubRole.donor;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _bio.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final error = await HubScope.read(context).saveManagedUser(
      existing: widget.existing,
      fullName: _name.text,
      email: _email.text,
      phone: _phone.text,
      role: _role,
      bio: _bio.text,
      password: _password.text,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) {
      showHubSnack(context, error, error: true);
      return;
    }
    showHubSnack(
      context,
      _isEditing ? 'User updated' : 'User account created',
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final store = HubScope.of(context);
    final current = store.currentUser;
    if (current?.isAdmin != true) {
      return Scaffold(
        appBar: const HubPageAppBar(title: 'User', showMenu: false),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: HubEmptyPanel(
            icon: Icons.lock_outline_rounded,
            title: 'Admin access required',
            message: 'Only an admin can create or edit user accounts.',
            action: TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('Go back'),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: HubPageAppBar(
        title: _isEditing ? 'Edit user' : 'Add user',
        showMenu: false,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
          children: [
            Text(
              _isEditing ? 'Update user account' : 'Create a user account',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 7),
            Text(
              _isEditing
                  ? 'Adjust the user role, contact details, bio, or password from this form.'
                  : 'Add a donor or admin profile so they can sign in to this workspace.',
              style: const TextStyle(
                color: HubColors.textSecondary,
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Full name',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Full name is required'
                  : null,
            ),
            const SizedBox(height: 13),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.alternate_email_rounded),
              ),
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isEmpty) return 'Email is required';
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                  return 'Enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 13),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Phone',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (value) {
                final phone = value?.trim() ?? '';
                if (phone.isEmpty) return null;
                if (!RegExp(r'^[0-9]{10}$').hasMatch(phone)) {
                  return 'Enter a valid 10-digit phone';
                }
                return null;
              },
            ),
            const SizedBox(height: 13),
            DropdownButtonFormField<HubRole>(
              initialValue: _role,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Role',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              dropdownColor: HubColors.cardRaised,
              items: const [
                DropdownMenuItem(
                  value: HubRole.donor,
                  child: Text('USER'),
                ),
                DropdownMenuItem(
                  value: HubRole.admin,
                  child: Text('ADMIN'),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _role = value);
              },
            ),
            const SizedBox(height: 13),
            TextFormField(
              controller: _password,
              obscureText: _obscure,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: _isEditing ? 'New password' : 'Password',
                prefixIcon: const Icon(Icons.lock_rounded),
                suffixIcon: IconButton(
                  tooltip: _obscure ? 'Show password' : 'Hide password',
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                  ),
                ),
              ),
              validator: (value) {
                final password = value?.trim() ?? '';
                if (!_isEditing && password.length < 6) {
                  return 'Use a password with at least 6 characters';
                }
                if (_isEditing && password.isNotEmpty && password.length < 6) {
                  return 'Use a password with at least 6 characters';
                }
                return null;
              },
            ),
            if (_isEditing) ...[
              const SizedBox(height: 7),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  'Leave blank to keep the current password.',
                  style: TextStyle(
                    color: HubColors.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 13),
            TextFormField(
              controller: _bio,
              maxLines: 5,
              maxLength: 240,
              decoration: const InputDecoration(
                labelText: 'Bio',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 8),
            HubPrimaryButton(
              label: _isEditing ? 'Save user changes' : 'Create user account',
              icon: _isEditing
                  ? Icons.save_rounded
                  : Icons.person_add_alt_1_rounded,
              loading: _saving,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
