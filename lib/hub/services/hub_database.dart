import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../hub_payment_config.dart';
import '../models.dart';

class HubDatabase {
  HubDatabase._();

  static final HubDatabase instance = HubDatabase._();
  static const _uuid = Uuid();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    await _open();
    return _database!;
  }

  Future<void> init() async {
    await database;
  }

  Future<void> _open() async {
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'donation_hub.db');
    _database = await openDatabase(
      path,
      version: 2,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.rawUpdate(
            "UPDATE payment_methods SET merchant_upi_id = ? "
            "WHERE id IN ('upi', 'scan') AND "
            "(merchant_upi_id IS NULL OR merchant_upi_id = ?)",
            [
              HubPaymentConfig.defaultMerchantUpi,
              'donationhub.collect@okaxis',
            ],
          );
          await db.update(
            'donations',
            {'merchant_upi': HubPaymentConfig.defaultMerchantUpi},
            where: 'merchant_upi = ?',
            whereArgs: ['donationhub.collect@okaxis'],
          );
        }
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id TEXT PRIMARY KEY,
            full_name TEXT NOT NULL,
            email TEXT NOT NULL COLLATE NOCASE UNIQUE,
            phone TEXT,
            password_hash TEXT NOT NULL,
            role TEXT NOT NULL,
            bio TEXT,
            avatar_path TEXT,
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE campaigns (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            short_description TEXT NOT NULL,
            full_description TEXT,
            category TEXT NOT NULL,
            status TEXT NOT NULL,
            image_url TEXT,
            target_amount REAL NOT NULL DEFAULT 0,
            raised_amount REAL NOT NULL DEFAULT 0,
            donor_count INTEGER NOT NULL DEFAULT 0,
            is_featured INTEGER NOT NULL DEFAULT 0,
            owner_id TEXT,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE donations (
            id TEXT PRIMARY KEY,
            campaign_id TEXT NOT NULL,
            campaign_title TEXT NOT NULL,
            user_id TEXT NOT NULL,
            donor_name TEXT NOT NULL,
            donor_email TEXT NOT NULL,
            amount REAL NOT NULL,
            method TEXT NOT NULL,
            status TEXT NOT NULL,
            reference TEXT NOT NULL,
            message TEXT,
            is_anonymous INTEGER NOT NULL DEFAULT 0,
            upi_id TEXT,
            merchant_upi TEXT,
            account_holder TEXT,
            bank_name TEXT,
            account_number TEXT,
            wallet_provider TEXT,
            qr_token TEXT,
            channel TEXT,
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE payment_methods (
            id TEXT PRIMARY KEY,
            label TEXT NOT NULL,
            enabled INTEGER NOT NULL DEFAULT 1,
            sort_order INTEGER NOT NULL DEFAULT 0,
            merchant_upi_id TEXT,
            account_holder TEXT,
            bank_name TEXT,
            account_number TEXT
          )
        ''');
        await _seed(db);
      },
    );
    await _ensureSeedData(_database!);
  }

  Future<void> _ensureSeedData(Database db) async {
    final campaigns = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM campaigns'),
    );
    if ((campaigns ?? 0) == 0) {
      await _seed(db);
    }
  }

  Future<void> _seed(Database db) async {
    final now = DateTime.now();
    final users = await db.query('users', limit: 1);
    if (users.isEmpty) {
      await db.insert('users', {
        'id': 'user-system-admin',
        'full_name': 'System Admin',
        'email': 'admin@donation.com',
        'phone': '9999999999',
        'password_hash': hashPassword('admin123'),
        'role': 'admin',
        'bio':
            'Maintains campaigns, users, and donor operations inside the app.',
        'avatar_path': null,
        'created_at': now.subtract(const Duration(days: 120)).toIso8601String(),
      });
      await db.insert('users', {
        'id': 'user-demo-donor',
        'full_name': 'Demo Donor',
        'email': 'demo@donation.com',
        'phone': '8888888888',
        'password_hash': hashPassword('demo123'),
        'role': 'donor',
        'bio': 'A demo donor account for exploring the app experience.',
        'avatar_path': null,
        'created_at': now.subtract(const Duration(days: 90)).toIso8601String(),
      });
      await db.insert('users', {
        'id': 'user-riddhi',
        'full_name': 'Riddhi',
        'email': 'riddhi123@gmail.com',
        'phone': '1234567890',
        'password_hash': hashPassword('riddhi123'),
        'role': 'donor',
        'bio': 'New donor profile. Add a short bio from the profile page.',
        'avatar_path': null,
        'created_at': now.subtract(const Duration(days: 35)).toIso8601String(),
      });
    }

    final campaigns = await db.query('campaigns', limit: 1);
    if (campaigns.isEmpty) {
      final seedCampaigns = <HubCampaign>[
        HubCampaign(
          id: 'campaign-rural-health',
          title: 'Rural Health Outreach',
          shortDescription:
              'Bring medicine, diagnostics, and checkups to underserved villages.',
          fullDescription:
              'Mobile health camps will cover basic screening, medicine kits, and follow-up care for families who live far from city hospitals.',
          category: 'Healthcare',
          status: 'active',
          imageUrl:
              'https://images.unsplash.com/photo-1584515933487-779824d29309?auto=format&fit=crop&w=1400&q=82',
          targetAmount: 180000,
          raisedAmount: 69000,
          donorCount: 85,
          featured: true,
          ownerId: 'user-system-admin',
          createdAt: now.subtract(const Duration(days: 32)),
          updatedAt: now.subtract(const Duration(days: 2)),
        ),
        HubCampaign(
          id: 'campaign-learning-spaces',
          title: 'Build Learning Spaces',
          shortDescription:
              'Support classroom upgrades for children in low-resource communities.',
          fullDescription:
              'Your support helps create bright, safe classrooms with desks, learning materials, and teacher training for children who need it most.',
          category: 'Education',
          status: 'active',
          imageUrl:
              'https://images.unsplash.com/photo-1509062522246-3755977927d7?auto=format&fit=crop&w=1400&q=82',
          targetAmount: 250000,
          raisedAmount: 94000,
          donorCount: 118,
          featured: true,
          ownerId: 'user-system-admin',
          createdAt: now.subtract(const Duration(days: 24)),
          updatedAt: now.subtract(const Duration(days: 1)),
        ),
        HubCampaign(
          id: 'campaign-community-meals',
          title: 'Community Meal Program',
          shortDescription: 'Help local kitchens serve hot meals every day.',
          fullDescription:
              'Your contribution supports groceries, packaging, and transportation for volunteers serving meals to families in need.',
          category: 'Food',
          status: 'active',
          imageUrl:
              'https://images.unsplash.com/photo-1482049016688-2d3e1b311543?auto=format&fit=crop&w=1400&q=82',
          targetAmount: 120000,
          raisedAmount: 36000,
          donorCount: 54,
          featured: false,
          ownerId: 'user-system-admin',
          createdAt: now.subtract(const Duration(days: 18)),
          updatedAt: now.subtract(const Duration(days: 2)),
        ),
      ];
      for (final campaign in seedCampaigns) {
        await db.insert('campaigns', campaign.toMap());
      }
    }

    final methods = await db.query('payment_methods', limit: 1);
    if (methods.isEmpty) {
      final seeds = <HubPaymentMethod>[
        const HubPaymentMethod(
          id: 'upi',
          label: 'UPI',
          enabled: true,
          sortOrder: 0,
          merchantUpiId: HubPaymentConfig.defaultMerchantUpi,
          accountHolder: 'Donation Hub',
          bankName: 'Axis Bank',
          accountNumber: '9182736450',
        ),
        const HubPaymentMethod(
          id: 'scan',
          label: 'Scan & Pay',
          enabled: true,
          sortOrder: 1,
          merchantUpiId: HubPaymentConfig.defaultMerchantUpi,
          accountHolder: 'Donation Hub',
          bankName: 'Axis Bank',
          accountNumber: '9182736450',
        ),
        const HubPaymentMethod(
          id: 'card',
          label: 'Card',
          enabled: true,
          sortOrder: 2,
          merchantUpiId: null,
          accountHolder: 'Donation Hub',
          bankName: 'Axis Bank',
          accountNumber: '9182736450',
        ),
        const HubPaymentMethod(
          id: 'netbanking',
          label: 'Net Banking',
          enabled: true,
          sortOrder: 3,
          merchantUpiId: null,
          accountHolder: 'Donation Hub',
          bankName: 'Axis Bank',
          accountNumber: '9182736450',
        ),
        const HubPaymentMethod(
          id: 'wallet',
          label: 'Wallet',
          enabled: true,
          sortOrder: 4,
          merchantUpiId: null,
          accountHolder: 'Donation Hub',
          bankName: 'Axis Bank',
          accountNumber: '9182736450',
        ),
      ];
      for (final method in seeds) {
        await db.insert('payment_methods', method.toMap());
      }
    }

    final donations = await db.query('donations', limit: 1);
    if (donations.isEmpty) {
      final records = <Map<String, Object?>>[
        {
          'id': 'donation-seed-one',
          'campaign_id': 'campaign-rural-health',
          'campaign_title': 'Rural Health Outreach',
          'user_id': 'user-demo-donor',
          'donor_name': 'Demo Donor',
          'donor_email': 'demo@donation.com',
          'amount': 500.0,
          'method': 'scan',
          'status': 'success',
          'reference': '51234UFT123242',
          'message': 'For the health camps.',
          'is_anonymous': 0,
          'upi_id': null,
          'merchant_upi': HubPaymentConfig.defaultMerchantUpi,
          'account_holder': 'Demo Donor',
          'bank_name': null,
          'account_number': null,
          'wallet_provider': null,
          'qr_token': 'DH-SCAN&PAY-SEED-1001',
          'channel': 'UPI QR',
          'created_at':
              now.subtract(const Duration(days: 3, hours: 2)).toIso8601String(),
        },
        {
          'id': 'donation-seed-two',
          'campaign_id': 'campaign-community-meals',
          'campaign_title': 'Community Meal Program',
          'user_id': 'user-demo-donor',
          'donor_name': 'Demo Donor',
          'donor_email': 'demo@donation.com',
          'amount': 750.0,
          'method': 'netbanking',
          'status': 'success',
          'reference': 'DH-NETBANKING-1002',
          'message': 'Keep the kitchens running.',
          'is_anonymous': 0,
          'upi_id': null,
          'merchant_upi': null,
          'account_holder': 'Demo Donor',
          'bank_name': 'HDFC Bank',
          'account_number': null,
          'wallet_provider': null,
          'qr_token': null,
          'channel': 'Net Banking',
          'created_at':
              now.subtract(const Duration(days: 2, hours: 5)).toIso8601String(),
        },
        {
          'id': 'donation-seed-three',
          'campaign_id': 'campaign-learning-spaces',
          'campaign_title': 'Build Learning Spaces',
          'user_id': 'user-riddhi',
          'donor_name': 'Riddhi',
          'donor_email': 'riddhi123@gmail.com',
          'amount': 750.0,
          'method': 'wallet',
          'status': 'success',
          'reference': 'DH-WALLET-1003',
          'message': null,
          'is_anonymous': 0,
          'upi_id': null,
          'merchant_upi': null,
          'account_holder': 'Riddhi',
          'bank_name': null,
          'account_number': null,
          'wallet_provider': 'Amazon Pay',
          'qr_token': null,
          'channel': 'Wallet',
          'created_at':
              now.subtract(const Duration(days: 1, hours: 4)).toIso8601String(),
        },
      ];
      for (final record in records) {
        await db.insert('donations', record);
      }
    }
  }

  static String hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  Future<List<HubUser>> getUsers() async {
    final db = await database;
    final rows =
        await db.query('users', orderBy: "role DESC, full_name COLLATE NOCASE");
    return rows.map(HubUser.fromMap).toList();
  }

  Future<HubUser?> findUserByEmail(String email) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return HubUser.fromMap(rows.first);
  }

  Future<HubUser?> authenticate(String email, String password) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'email = ? AND password_hash = ?',
      whereArgs: [email.trim(), hashPassword(password)],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return HubUser.fromMap(rows.first);
  }

  Future<void> insertUser(HubUser user, String password) async {
    final db = await database;
    await db.insert('users', {
      ...user.toMap(),
      'password_hash': hashPassword(password),
    });
  }

  Future<void> updateUser(
    HubUser user, {
    String? newPassword,
  }) async {
    final db = await database;
    final values = user.toMap();
    if (newPassword != null && newPassword.trim().isNotEmpty) {
      values['password_hash'] = hashPassword(newPassword.trim());
    }
    await db.update(
      'users',
      values,
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<void> deleteUser(
    String userId, {
    required String reassignOwnedCampaignsTo,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('donations', where: 'user_id = ?', whereArgs: [userId]);
      await txn.update(
        'campaigns',
        {'owner_id': reassignOwnedCampaignsTo},
        where: 'owner_id = ?',
        whereArgs: [userId],
      );
      await txn.delete('users', where: 'id = ?', whereArgs: [userId]);
    });
  }

  Future<int> countAdmins() async {
    final db = await database;
    return Sqflite.firstIntValue(
          await db.rawQuery(
            "SELECT COUNT(*) FROM users WHERE role = 'admin'",
          ),
        ) ??
        0;
  }

  Future<List<HubCampaign>> getCampaigns() async {
    final db = await database;
    final rows = await db.query(
      'campaigns',
      orderBy: 'is_featured DESC, created_at ASC',
    );
    return rows.map(HubCampaign.fromMap).toList();
  }

  Future<void> insertCampaign(HubCampaign campaign) async {
    final db = await database;
    await db.insert('campaigns', campaign.toMap());
  }

  Future<void> updateCampaign(HubCampaign campaign) async {
    final db = await database;
    await db.update(
      'campaigns',
      campaign.toMap(),
      where: 'id = ?',
      whereArgs: [campaign.id],
    );
  }

  Future<void> deleteCampaign(String campaignId) async {
    final db = await database;
    await db.delete('campaigns', where: 'id = ?', whereArgs: [campaignId]);
  }

  Future<List<HubDonation>> getDonations({String? userId}) async {
    final db = await database;
    final rows = await db.query(
      'donations',
      where: userId == null ? null : 'user_id = ?',
      whereArgs: userId == null ? null : [userId],
      orderBy: 'created_at DESC',
    );
    return rows.map(HubDonation.fromMap).toList();
  }

  Future<HubDonation> createDonation({
    required HubUser donor,
    required DonationDraft draft,
  }) async {
    final db = await database;
    final now = DateTime.now();
    final id = _uuid.v4();
    final reference = (draft.reference?.trim().isNotEmpty ?? false)
        ? draft.reference!.trim()
        : 'DH-${draft.method.toUpperCase()}-${now.millisecondsSinceEpoch}';

    await db.transaction((txn) async {
      final rows = await txn.query(
        'campaigns',
        where: 'id = ?',
        whereArgs: [draft.campaign.id],
        limit: 1,
      );
      if (rows.isEmpty) {
        throw StateError('That campaign is no longer available.');
      }
      final current = HubCampaign.fromMap(rows.first);
      if (!current.isActive) {
        throw StateError('This campaign is not accepting donations right now.');
      }

      await txn.insert('donations', {
        'id': id,
        'campaign_id': current.id,
        'campaign_title': current.title,
        'user_id': donor.id,
        'donor_name': donor.fullName,
        'donor_email': donor.email,
        'amount': draft.amount,
        'method': draft.method,
        'status': 'success',
        'reference': reference,
        'message': draft.message?.trim().isEmpty ?? true
            ? null
            : draft.message!.trim(),
        'is_anonymous': draft.isAnonymous ? 1 : 0,
        'upi_id': draft.upiId,
        'merchant_upi': draft.merchantUpi,
        'account_holder': donor.fullName,
        'bank_name': draft.bankName,
        'account_number': draft.accountNumber,
        'wallet_provider': draft.walletProvider,
        'qr_token': draft.qrToken,
        'channel': draft.channel,
        'created_at': now.toIso8601String(),
      });

      await txn.update(
        'campaigns',
        {
          'raised_amount': current.raisedAmount + draft.amount,
          'donor_count': current.donorCount + 1,
          'updated_at': now.toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [current.id],
      );
    });

    final rows = await db.query(
      'donations',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return HubDonation.fromMap(rows.first);
  }

  Future<List<HubPaymentMethod>> getPaymentMethods() async {
    final db = await database;
    final rows = await db.query('payment_methods', orderBy: 'sort_order ASC');
    return rows.map(HubPaymentMethod.fromMap).toList();
  }

  Future<void> updatePaymentMethod(HubPaymentMethod method) async {
    final db = await database;
    await db.update(
      'payment_methods',
      method.toMap(),
      where: 'id = ?',
      whereArgs: [method.id],
    );
  }
}
