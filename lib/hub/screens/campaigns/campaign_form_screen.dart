import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../hub_scope.dart';
import '../../hub_theme.dart';
import '../../hub_utils.dart';
import '../../models.dart';
import '../../services/hub_image_service.dart';
import '../../widgets/hub_common.dart';

class CampaignFormScreen extends StatefulWidget {
  final HubCampaign? existing;

  const CampaignFormScreen({super.key, this.existing});

  @override
  State<CampaignFormScreen> createState() => _CampaignFormScreenState();
}

class _CampaignFormScreenState extends State<CampaignFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _imageService = HubImageService();
  late final TextEditingController _title;
  late final TextEditingController _short;
  late final TextEditingController _full;
  late final TextEditingController _imageUrl;
  late final TextEditingController _target;
  late String _category;
  late String _status;
  late bool _featured;
  bool _submitting = false;

  static const _categories = [
    'Healthcare',
    'Education',
    'Food',
    'Community',
    'Animal Welfare',
    'Environment',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _title = TextEditingController(text: existing?.title ?? '');
    _short = TextEditingController(text: existing?.shortDescription ?? '');
    _full = TextEditingController(text: existing?.fullDescription ?? '');
    _imageUrl = TextEditingController(text: existing?.imageUrl ?? '');
    _target = TextEditingController(
      text: existing == null ? '' : existing.targetAmount.round().toString(),
    );
    _category = _categories.contains(existing?.category)
        ? existing!.category
        : 'Education';
    _status = existing?.status ?? 'active';
    _featured = existing?.featured ?? false;
  }

  @override
  void dispose() {
    _title.dispose();
    _short.dispose();
    _full.dispose();
    _imageUrl.dispose();
    _target.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final store = HubScope.read(context);
    final error = await store.saveCampaign(
      existing: widget.existing,
      title: _title.text,
      shortDescription: _short.text,
      fullDescription: _full.text,
      category: _category,
      status: _status,
      imageUrl: _imageUrl.text,
      targetAmount: double.tryParse(_target.text.trim()) ?? 0,
      featured: _featured,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (error != null) {
      showHubSnack(context, error, error: true);
      return;
    }
    showHubSnack(
      context,
      widget.existing == null ? 'Campaign created' : 'Campaign updated',
    );
    Navigator.of(context).pop();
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
                'Choose campaign image',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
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
        setState(() => _imageUrl.text = path);
      }
    } catch (error) {
      if (mounted) {
        showHubSnack(context, 'Could not select an image: $error', error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = HubScope.of(context);
    if (store.currentUser?.isAdmin != true) {
      return Scaffold(
        appBar: const HubPageAppBar(
          title: 'Campaign',
          showMenu: false,
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: HubEmptyPanel(
            icon: Icons.lock_outline_rounded,
            title: 'Admin access required',
            message: 'Only an admin can create or edit campaigns.',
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
        title: widget.existing == null ? 'Create campaign' : 'Edit campaign',
        showMenu: false,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
          children: [
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Title',
                prefixIcon: Icon(Icons.title_rounded),
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Campaign name is required'
                  : null,
            ),
            const SizedBox(height: 13),
            TextFormField(
              controller: _short,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Short description',
                alignLabelWithHint: true,
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Add a short description'
                  : null,
            ),
            const SizedBox(height: 13),
            TextFormField(
              controller: _full,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Full description',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 13),
            DropdownButtonFormField<String>(
              initialValue: _category,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              dropdownColor: HubColors.cardRaised,
              items: _categories
                  .map(
                    (category) => DropdownMenuItem<String>(
                      value: category,
                      child: Text(category),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 13),
            DropdownButtonFormField<String>(
              initialValue: _status,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Status',
                prefixIcon: Icon(Icons.toggle_on_outlined),
              ),
              dropdownColor: HubColors.cardRaised,
              items: const [
                DropdownMenuItem(value: 'active', child: Text('ACTIVE')),
                DropdownMenuItem(value: 'completed', child: Text('COMPLETED')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _status = value);
              },
            ),
            const SizedBox(height: 13),
            TextFormField(
              controller: _imageUrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Image URL',
                prefixIcon: const Icon(Icons.image_outlined),
                suffixIcon: IconButton(
                  tooltip: 'Choose image',
                  onPressed: _pickImage,
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                ),
              ),
            ),
            if (_imageUrl.text.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              HubNetworkImage(
                url: _imageUrl.text.trim(),
                label: _category,
                height: 170,
                borderRadius: BorderRadius.circular(20),
              ),
            ],
            const SizedBox(height: 13),
            TextFormField(
              controller: _target,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              decoration: const InputDecoration(
                labelText: 'Target amount (INR)',
                prefixIcon: Icon(Icons.currency_rupee_rounded),
              ),
              validator: (value) {
                final amount = double.tryParse(value?.trim() ?? '');
                if (amount == null || amount <= 0) {
                  return 'Enter a target amount';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
              decoration: BoxDecoration(
                color: HubColors.cardSoft,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: HubColors.border),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Feature this campaign on the dashboard',
                      style: TextStyle(
                        color: HubColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Switch(
                    value: _featured,
                    onChanged: (value) => setState(() => _featured = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            HubPrimaryButton(
              label:
                  widget.existing == null ? 'Create campaign' : 'Save campaign',
              icon: widget.existing == null
                  ? Icons.add_rounded
                  : Icons.save_rounded,
              loading: _submitting,
              onPressed: _submitting ? null : _save,
            ),
            if (widget.existing != null) ...[
              const SizedBox(height: 10),
              Text(
                'Raised total and donor count are preserved from live donations.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
