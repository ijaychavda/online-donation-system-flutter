import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../hub_scope.dart';
import '../../hub_theme.dart';
import '../../hub_utils.dart';
import '../../services/hub_image_service.dart';
import '../../widgets/hub_common.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _imageService = HubImageService();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _bio;
  String? _pendingAvatar;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = HubScope.read(context).currentUser!;
    _name = TextEditingController(text: user.fullName);
    _phone = TextEditingController(text: user.phone ?? '');
    _bio = TextEditingController(text: user.bio ?? '');
    _pendingAvatar = user.avatarPath;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        decoration: const BoxDecoration(
          color: HubColors.cardSoft,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Update profile image',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 15),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                tileColor: HubColors.cardRaised,
                leading: const Icon(Icons.photo_library_rounded,
                    color: HubColors.primary),
                title: const Text('Gallery'),
                onTap: () => Navigator.of(context).pop(ImageSource.gallery),
              ),
              const SizedBox(height: 9),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                tileColor: HubColors.cardRaised,
                leading: const Icon(Icons.photo_camera_rounded,
                    color: HubColors.primary),
                title: const Text('Camera'),
                onTap: () => Navigator.of(context).pop(ImageSource.camera),
              ),
            ],
          ),
        ),
      ),
    );
    if (source == null) return;
    try {
      final path = await _imageService.pickImage(source: source);
      if (path != null && mounted) {
        setState(() => _pendingAvatar = path);
      }
    } catch (error) {
      if (mounted) {
        showHubSnack(context, 'Could not select an image: $error', error: true);
      }
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final store = HubScope.read(context);
    final error = await store.updateProfile(
      fullName: _name.text,
      phone: _phone.text,
      bio: _bio.text,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() => _saving = false);
      showHubSnack(context, error, error: true);
      return;
    }
    if (_pendingAvatar != null && _pendingAvatar!.isNotEmpty) {
      final avatarError = await store.updateAvatar(_pendingAvatar!);
      if (avatarError != null && mounted) {
        showHubSnack(context, avatarError, error: true);
      }
    }
    if (!mounted) return;
    setState(() => _saving = false);
    showHubSnack(context, 'Profile updated');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final user = HubScope.of(context).currentUser!;
    return Scaffold(
      appBar: const HubPageAppBar(title: 'Edit profile', showMenu: false),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
          children: [
            Center(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  HubAvatar(
                    name: _name.text.isEmpty ? user.fullName : _name.text,
                    imagePath: _pendingAvatar,
                    size: 104,
                  ),
                  Positioned(
                    right: -3,
                    bottom: -3,
                    child: Material(
                      color: HubColors.primary,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: _pickImage,
                        customBorder: const CircleBorder(),
                        child: const Padding(
                          padding: EdgeInsets.all(10),
                          child: Icon(
                            Icons.photo_camera_rounded,
                            size: 18,
                            color: HubColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: _pickImage,
                child: const Text('Change profile image'),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Update profile',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            const Text(
              'Keep your identity and contact details up to date across the workspace.',
              style: TextStyle(
                color: HubColors.textSecondary,
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() {}),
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
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone number',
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
            TextFormField(
              controller: _bio,
              maxLines: 5,
              maxLength: 240,
              decoration: const InputDecoration(
                labelText: 'Bio',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 4),
            HubInfoBanner(
              title: 'Account email',
              message:
                  '${user.email} is connected to this local workspace. Contact an admin if the address needs to change.',
              icon: Icons.alternate_email_rounded,
              color: HubColors.primary,
            ),
            const SizedBox(height: 20),
            HubPrimaryButton(
              label: 'Save changes',
              icon: Icons.save_rounded,
              loading: _saving,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
