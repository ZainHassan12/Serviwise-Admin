import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:serviwise_admin_webapp/utils/constants/logger.dart';

class ServiceDetailController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Session ID passed from the previous screen
  late final String sessionId;

  // Observable data
  final RxBool isLoading = true.obs;
  final RxMap<String, dynamic> sessionData = <String, dynamic>{}.obs;
  final Rx<Map<String, dynamic>> userData = Rx<Map<String, dynamic>>({});
  final Rx<Map<String, dynamic>> providerData = Rx<Map<String, dynamic>>({});
  final RxMap<String, dynamic> userRating = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> providerRating = <String, dynamic>{}.obs;
  final RxList<Map<String, dynamic>> messages = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();

    // Get session ID from arguments
    if (Get.arguments != null && Get.arguments['sessionId'] != null) {
      sessionId = Get.arguments['sessionId'];
      loadServiceDetails();
    } else {
      Logger.error('No session ID provided to ServiceDetailController');
      Get.back();
    }
  }

  /// Main method to load all service details
  Future<void> loadServiceDetails() async {
    isLoading.value = true;

    try {
      Logger.info('Loading service details for session: $sessionId');

      // Load data concurrently
      await Future.wait([_loadSessionData(), _loadMessages()]);

      // Load user and provider data after session data is loaded
      if (sessionData.isNotEmpty) {
        await Future.wait([
          _loadUserData(),
          _loadProviderData(),
          _loadRatings(),
        ]);
      }

      Logger.success('Service details loaded successfully');
    } catch (e) {
      Logger.error('Error loading service details: $e');
      Get.snackbar(
        'Error',
        'Failed to load service details',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Load session data from Firestore
  Future<void> _loadSessionData() async {
    try {
      final sessionDoc =
          await _firestore.collection('sessions').doc(sessionId).get();

      if (sessionDoc.exists) {
        sessionData.assignAll(sessionDoc.data() ?? {});
        Logger.info('Session data loaded: ${sessionData.length} fields');
      } else {
        Logger.error('Session document not found: $sessionId');
      }
    } catch (e) {
      Logger.error('Error loading session data: $e');
      throw e;
    }
  }

  /// Load user data
  Future<void> _loadUserData() async {
    try {
      final userId = sessionData['userId'] as String?;
      if (userId == null || userId.isEmpty) {
        Logger.error('No userId found in session data');
        return;
      }

      final userDoc = await _firestore.collection('users').doc(userId).get();

      if (userDoc.exists) {
        final userDataMap = userDoc.data() ?? {};
        userDataMap['id'] = userId; // Add the document ID
        userData.value = userDataMap;
        Logger.info('User data loaded: ${userData.value['name'] ?? 'No name'}');
      } else {
        Logger.error('User document not found: $userId');
      }
    } catch (e) {
      Logger.error('Error loading user data: $e');
    }
  }

  /// Load provider data
  Future<void> _loadProviderData() async {
    try {
      final providerId = sessionData['providerId'] as String?;
      if (providerId == null || providerId.isEmpty) {
        Logger.error('No providerId found in session data');
        return;
      }

      final providerDoc =
          await _firestore.collection('users').doc(providerId).get();

      if (providerDoc.exists) {
        final providerDataMap = providerDoc.data() ?? {};
        providerDataMap['id'] = providerId; // Add the document ID
        providerData.value = providerDataMap;
        Logger.info(
          'Provider data loaded: ${providerData.value['name'] ?? 'No name'}',
        );
      } else {
        Logger.error('Provider document not found: $providerId');
      }
    } catch (e) {
      Logger.error('Error loading provider data: $e');
    }
  }

  /// Load ratings for both user and provider
  Future<void> _loadRatings() async {
    await Future.wait([_loadUserRating(), _loadProviderRating()]);
  }

  /// Load user rating from user_ratings collection
  Future<void> _loadUserRating() async {
    try {
      final userRatingQuery =
          await _firestore
              .collection('user_ratings')
              .where('sessionId', isEqualTo: sessionId)
              .limit(1)
              .get();

      if (userRatingQuery.docs.isNotEmpty) {
        final ratingDoc = userRatingQuery.docs.first;
        final ratingData = ratingDoc.data();
        ratingData['id'] = ratingDoc.id;
        userRating.assignAll(ratingData);
        Logger.info('User rating loaded: ${userRating['rating']}/5');
      } else {
        Logger.info('No user rating found for session: $sessionId');
      }
    } catch (e) {
      Logger.error('Error loading user rating: $e');
    }
  }

  /// Load provider rating from provider_ratings collection
  Future<void> _loadProviderRating() async {
    try {
      final providerRatingQuery =
          await _firestore
              .collection('provider_ratings')
              .where('sessionId', isEqualTo: sessionId)
              .limit(1)
              .get();

      if (providerRatingQuery.docs.isNotEmpty) {
        final ratingDoc = providerRatingQuery.docs.first;
        final ratingData = ratingDoc.data();
        ratingData['id'] = ratingDoc.id;
        providerRating.assignAll(ratingData);
        Logger.info('Provider rating loaded: ${providerRating['rating']}/5');
      } else {
        Logger.info('No provider rating found for session: $sessionId');
      }
    } catch (e) {
      Logger.error('Error loading provider rating: $e');
    }
  }

  /// Load messages from the session's messages subcollection
  Future<void> _loadMessages() async {
    try {
      final messagesQuery =
          await _firestore
              .collection('sessions')
              .doc(sessionId)
              .collection('messages')
              .orderBy('timestamp', descending: false)
              .get();

      final messagesList =
          messagesQuery.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          }).toList();

      messages.assignAll(messagesList);
      Logger.info('Loaded ${messages.length} messages');
    } catch (e) {
      Logger.error('Error loading messages: $e');
      // Don't throw error for messages as it's not critical
    }
  }

  /// Refresh all data
  Future<void> refreshData() async {
    await loadServiceDetails();
  }

  /// Get session duration if both createdAt and updatedAt exist
  String getSessionDuration() {
    final createdAt = sessionData['createdAt'];
    final updatedAt = sessionData['updatedAt'];

    if (createdAt != null && updatedAt != null) {
      final startTime = (createdAt as Timestamp).toDate();
      final endTime = (updatedAt as Timestamp).toDate();
      final duration = endTime.difference(startTime);

      if (duration.inHours > 0) {
        return '${duration.inHours}h ${duration.inMinutes % 60}m';
      } else {
        return '${duration.inMinutes}m';
      }
    }

    return 'Duration not available';
  }

  /// Get session status with proper formatting
  String getFormattedStatus() {
    final status = sessionData['status']?.toString() ?? 'unknown';
    return status.toLowerCase().replaceFirst(
      status[0],
      status[0].toUpperCase(),
    );
  }

  /// Check if session has ratings
  bool get hasRatings => userRating.isNotEmpty || providerRating.isNotEmpty;

  /// Check if session has messages
  bool get hasMessages => messages.isNotEmpty;

  /// Get average rating if both ratings exist
  double? getAverageRating() {
    if (userRating.isEmpty || providerRating.isEmpty) return null;

    final userRatingValue = userRating['rating']?.toDouble() ?? 0.0;
    final providerRatingValue = providerRating['rating']?.toDouble() ?? 0.0;

    return (userRatingValue + providerRatingValue) / 2;
  }

  /// Get session summary for admin
  Map<String, dynamic> getSessionSummary() {
    return {
      'sessionId': sessionId,
      'status': getFormattedStatus(),
      'duration': getSessionDuration(),
      'hasRatings': hasRatings,
      'hasMessages': hasMessages,
      'messageCount': messages.length,
      'userRating': userRating['rating']?.toDouble(),
      'providerRating': providerRating['rating']?.toDouble(),
      'averageRating': getAverageRating(),
      'participants': {
        'user': {
          'id': userData.value['id'],
          'name': userData.value['name'],
          'phone': userData.value['phoneNumber'],
        },
        'provider': {
          'id': providerData.value['id'],
          'name': providerData.value['name'],
          'phone': providerData.value['phoneNumber'],
        },
      },
    };
  }

  /// Export session data for reports (optional feature)
  Map<String, dynamic> exportSessionData() {
    return {
      'session': sessionData,
      'user': userData.value,
      'provider': providerData.value,
      'userRating': userRating,
      'providerRating': providerRating,
      'messages': messages,
      'summary': getSessionSummary(),
      'exportedAt': DateTime.now().toIso8601String(),
    };
  }

  @override
  void onClose() {
    // Clean up any resources if needed
    super.onClose();
  }
}
