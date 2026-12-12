import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models.dart';
import 'hub_api_service.dart';
import 'hub_database.dart';

class HubStore extends ChangeNotifier {
  HubStore({
    HubDatabase? database,
    HubApiService? apiService,
  })  : _database = database ?? HubDatabase.instance,
        _apiService = apiService ?? HubApiService();

  static const _uuid = Uuid();
  static const _sessionKey = 'donation_hub_session_user';
  static const _notificationsKey = 'donation_hub_notifications';

  final HubDatabase _database;
  final HubApiService _apiService;
  SharedPreferences? _prefs;

  bool isReady = false;
  bool isRefreshing = false;
  bool isAuthenticating = false;
  String? startupError;

  HubUser? currentUser;
  List<HubUser> users = [];
  List<HubCampaign> campaigns = [];
  List<HubDonation> donations = [];
  List<HubPaymentMethod> paymentMethods = [];

  List<HubCommunityPost> communityPosts = [];
  bool communityLoading = false;
  bool communityLive = false;
  String? communityError;

  bool notificationsEnabled = true;

  Future<void> initialize() async {
    if (isReady) return;
    startupError = null;
    notifyListeners();
    try {
      await _database.init();
      _prefs = await SharedPreferences.getInstance();
      notificationsEnabled = _prefs?.getBool(_notificationsKey) ?? true;
      await _reloadData();
      final sessionId = _prefs?.getString(_sessionKey);
      if (sessionId != null) {
        currentUser = _userById(sessionId);
        if (currentUser == null) {
          await _prefs?.remove(_sessionKey);
        }
      }
      isReady = true;
      notifyListeners();
      unawaited(loadCommunityFeed());
    } catch (error) {
      startupError = error.toString();
      isReady = false;
      notifyListeners();
    }
  }

  Future<void> _reloadData() async {
    users = await _database.getUsers();
    campaigns = await _database.getCampaigns();
    donations = await _database.getDonations();
    paymentMethods = await _database.getPaymentMethods();
    if (currentUser != null) {
      currentUser = _userById(currentUser!.id);
      if (currentUser == null) {
        await _prefs?.remove(_sessionKey);
      }
    }
  }

  HubUser? _userById(String id) {
    for (final user in users) {
      if (user.id == id) return user;
    }
    return null;
  }

  List<HubUser> get adminUsers =>
      users.where((user) => user.role == HubRole.admin).toList();

  List<HubPaymentMethod> get activePaymentMethods =>
      paymentMethods.where((method) => method.enabled).toList();

  int get activePaymentMethodCount => activePaymentMethods.length;

  int get activeCampaignCount =>
      campaigns.where((campaign) => campaign.isActive).length;

  int get completedCampaignCount =>
      campaigns.where((campaign) => campaign.isCompleted).length;

  double get totalRaised =>
      campaigns.fold(0, (sum, campaign) => sum + campaign.raisedAmount);

  int get totalDonorCount =>
      campaigns.fold(0, (sum, campaign) => sum + campaign.donorCount);

  double get myDonationTotal => myDonations.fold(0, (sum, d) => sum + d.amount);

  List<HubDonation> get myDonations {
    final user = currentUser;
    if (user == null) return [];
    return donations.where((donation) => donation.userId == user.id).toList();
  }

  List<HubCampaign> get featuredCampaigns =>
      campaigns.where((campaign) => campaign.featured).toList();

  HubCampaign? campaignById(String id) {
    for (final campaign in campaigns) {
      if (campaign.id == id) return campaign;
    }
    return null;
  }

  int get activeUsers => users.length;

  Future<void> refreshWorkspace() async {
    if (isRefreshing) return;
    isRefreshing = true;
    notifyListeners();
    try {
      await _reloadData();
      await loadCommunityFeed(silent: true);
    } catch (error) {
      communityError = error.toString();
    } finally {
      isRefreshing = false;
      notifyListeners();
    }
  }

  Future<String?> login(String email, String password) async {
    if (email.trim().isEmpty || password.isEmpty) {
      return 'Enter your email and password.';
    }
    isAuthenticating = true;
    notifyListeners();
    try {
      final user = await _database.authenticate(email, password);
      if (user == null) {
        return 'Email or password is incorrect.';
      }
      currentUser = user;
      await _prefs?.setString(_sessionKey, user.id);
      await _reloadData();
      notifyListeners();
      return null;
    } catch (error) {
      return 'Could not sign in: $error';
    } finally {
      isAuthenticating = false;
      notifyListeners();
    }
  }

  Future<String?> signup({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final cleanName = fullName.trim();
    final cleanEmail = email.trim().toLowerCase();
    if (cleanName.isEmpty) return 'Enter your full name.';
    if (!_isEmail(cleanEmail)) return 'Enter a valid email address.';
    if (password.length < 6) {
      return 'Use a password with at least 6 characters.';
    }
    isAuthenticating = true;
    notifyListeners();
    try {
      if (await _database.findUserByEmail(cleanEmail) != null) {
        return 'An account with that email already exists.';
      }
      final user = HubUser(
        id: _uuid.v4(),
        fullName: cleanName,
        email: cleanEmail,
        phone: phone.trim().isEmpty ? null : phone.trim(),
        role: HubRole.donor,
        bio: 'New donor profile. Add a short bio from the profile page.',
        createdAt: DateTime.now(),
      );
      await _database.insertUser(user, password);
      currentUser = user;
      await _prefs?.setString(_sessionKey, user.id);
      await _reloadData();
      notifyListeners();
      return null;
    } catch (error) {
      return 'Could not create the account: $error';
    } finally {
      isAuthenticating = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    currentUser = null;
    await _prefs?.remove(_sessionKey);
    notifyListeners();
  }

  Future<String?> updateProfile({
    required String fullName,
    required String phone,
    required String bio,
  }) async {
    final user = currentUser;
    if (user == null) return 'Sign in to update your profile.';
    if (fullName.trim().isEmpty) return 'Enter your full name.';
    final updated = user.copyWith(
      fullName: fullName.trim(),
      phone: phone.trim().isEmpty ? null : phone.trim(),
      bio: bio.trim(),
    );
    try {
      await _database.updateUser(updated);
      currentUser = updated;
      await _reloadData();
      notifyListeners();
      return null;
    } catch (error) {
      return 'Could not save the profile: $error';
    }
  }

  Future<String?> updateAvatar(String path) async {
    final user = currentUser;
    if (user == null) return 'Sign in to update your profile.';
    final updated = user.copyWith(avatarPath: path);
    try {
      await _database.updateUser(updated);
      currentUser = updated;
      await _reloadData();
      notifyListeners();
      return null;
    } catch (error) {
      return 'Could not save the profile image: $error';
    }
  }

  Future<String?> saveManagedUser({
    HubUser? existing,
    required String fullName,
    required String email,
    required String phone,
    required HubRole role,
    required String bio,
    required String password,
  }) async {
    final admin = currentUser;
    if (admin == null || !admin.isAdmin) {
      return 'Only an admin can manage users.';
    }
    final cleanEmail = email.trim().toLowerCase();
    if (fullName.trim().isEmpty) return 'Full name is required.';
    if (!_isEmail(cleanEmail)) return 'Enter a valid email address.';
    if (existing == null && password.trim().length < 6) {
      return 'Use a password with at least 6 characters.';
    }
    if (existing != null &&
        password.trim().isNotEmpty &&
        password.trim().length < 6) {
      return 'Use a password with at least 6 characters.';
    }
    try {
      final duplicate = await _database.findUserByEmail(cleanEmail);
      if (duplicate != null && duplicate.id != existing?.id) {
        return 'Another account already uses that email.';
      }
      if (existing != null &&
          existing.role == HubRole.admin &&
          role == HubRole.donor &&
          await _database.countAdmins() <= 1) {
        return 'At least one admin account must remain.';
      }
      final now = DateTime.now();
      if (existing == null) {
        final user = HubUser(
          id: _uuid.v4(),
          fullName: fullName.trim(),
          email: cleanEmail,
          phone: phone.trim().isEmpty ? null : phone.trim(),
          role: role,
          bio: bio.trim(),
          createdAt: now,
        );
        await _database.insertUser(user, password.trim());
      } else {
        final user = existing.copyWith(
          fullName: fullName.trim(),
          email: cleanEmail,
          phone: phone.trim().isEmpty ? null : phone.trim(),
          role: role,
          bio: bio.trim(),
        );
        await _database.updateUser(
          user,
          newPassword: password.trim().isEmpty ? null : password.trim(),
        );
      }
      await _reloadData();
      notifyListeners();
      return null;
    } catch (error) {
      return 'Could not save this account: $error';
    }
  }

  Future<String?> deleteManagedUser(HubUser target) async {
    final admin = currentUser;
    if (admin == null || !admin.isAdmin) {
      return 'Only an admin can delete users.';
    }
    if (target.id == admin.id) {
      return 'You cannot delete the account that is currently signed in.';
    }
    if (target.role == HubRole.admin && await _database.countAdmins() <= 1) {
      return 'At least one admin account must remain.';
    }
    try {
      await _database.deleteUser(
        target.id,
        reassignOwnedCampaignsTo: admin.id,
      );
      await _reloadData();
      notifyListeners();
      return null;
    } catch (error) {
      return 'Could not delete this user: $error';
    }
  }

  Future<String?> saveCampaign({
    HubCampaign? existing,
    required String title,
    required String shortDescription,
    required String fullDescription,
    required String category,
    required String status,
    required String imageUrl,
    required double targetAmount,
    required bool featured,
  }) async {
    final admin = currentUser;
    if (admin == null || !admin.isAdmin) {
      return 'Only an admin can manage campaigns.';
    }
    if (title.trim().isEmpty) return 'Campaign name is required.';
    if (shortDescription.trim().isEmpty) return 'Add a short description.';
    if (targetAmount <= 0) return 'Enter a target amount greater than zero.';
    final now = DateTime.now();
    try {
      final campaign = HubCampaign(
        id: existing?.id ?? _uuid.v4(),
        title: title.trim(),
        shortDescription: shortDescription.trim(),
        fullDescription: fullDescription.trim().isEmpty
            ? shortDescription.trim()
            : fullDescription.trim(),
        category: category,
        status: status,
        imageUrl: imageUrl.trim(),
        targetAmount: targetAmount,
        raisedAmount: existing?.raisedAmount ?? 0,
        donorCount: existing?.donorCount ?? 0,
        featured: featured,
        ownerId: existing?.ownerId ?? admin.id,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      );
      if (existing == null) {
        await _database.insertCampaign(campaign);
      } else {
        await _database.updateCampaign(campaign);
      }
      await _reloadData();
      notifyListeners();
      return null;
    } catch (error) {
      return 'Could not save the campaign: $error';
    }
  }

  Future<String?> deleteCampaign(HubCampaign campaign) async {
    if (currentUser?.isAdmin != true) {
      return 'Only an admin can delete campaigns.';
    }
    try {
      await _database.deleteCampaign(campaign.id);
      await _reloadData();
      notifyListeners();
      return null;
    } catch (error) {
      return 'Could not delete the campaign: $error';
    }
  }

  Future<({HubDonation? donation, String? error})> makeDonation(
    DonationDraft draft,
  ) async {
    final user = currentUser;
    if (user == null) {
      return (donation: null, error: 'Sign in to make a donation.');
    }
    if (user.isAdmin) {
      return (
        donation: null,
        error: 'Admin accounts cannot make donations.',
      );
    }
    if (draft.amount <= 0) {
      return (donation: null, error: 'Enter a valid donation amount.');
    }
    final setting = paymentMethods.where((m) => m.id == draft.method).toList();
    if (setting.isEmpty || !setting.first.enabled) {
      return (
        donation: null,
        error: 'That payment method is currently unavailable.',
      );
    }
    try {
      final donation = await _database.createDonation(
        donor: user,
        draft: draft,
      );
      await _reloadData();
      notifyListeners();
      return (donation: donation, error: null);
    } catch (error) {
      return (
        donation: null,
        error: error.toString().replaceFirst('Bad state: ', ''),
      );
    }
  }

  Future<String?> savePaymentMethod(HubPaymentMethod method) async {
    if (currentUser?.isAdmin != true) {
      return 'Only an admin can manage payment methods.';
    }
    try {
      await _database.updatePaymentMethod(method);
      paymentMethods = await _database.getPaymentMethods();
      notifyListeners();
      return null;
    } catch (error) {
      return 'Could not update the payment method: $error';
    }
  }

  Future<void> setNotificationsEnabled(bool value) async {
    notificationsEnabled = value;
    await _prefs?.setBool(_notificationsKey, value);
    notifyListeners();
  }

  Future<void> loadCommunityFeed({bool silent = false}) async {
    if (communityLoading) return;
    communityLoading = true;
    if (!silent) notifyListeners();
    try {
      final posts = await _apiService.fetchCommunityFeed();
      if (posts.isEmpty) {
        throw Exception('The community feed is empty.');
      }
      communityPosts = posts;
      communityLive = true;
      communityError = null;
    } catch (error) {
      communityPosts = _apiService.fallbackPosts();
      communityLive = false;
      communityError = 'Showing offline community updates.';
    } finally {
      communityLoading = false;
      notifyListeners();
    }
  }

  bool _isEmail(String value) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
  }
}

final hubStore = HubStore();
