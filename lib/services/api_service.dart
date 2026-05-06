import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

/// نتيجة عملية API
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? error;
  final int? statusCode;

  ApiResponse({
    required this.success,
    this.data,
    this.error,
    this.statusCode,
  });

  factory ApiResponse.success(T data, {int? statusCode}) {
    return ApiResponse(success: true, data: data, statusCode: statusCode);
  }

  factory ApiResponse.failure(String error, {int? statusCode}) {
    return ApiResponse(success: false, error: error, statusCode: statusCode);
  }
}

/// خدمة API الرئيسية لمنصة وصال
class ApiService {
  static const String _baseUrl = 'https://wesal-omega.vercel.app';
  static const String _tokenKey = 'wesal_auth_token';
  static const String _userKey = 'wesal_user_data';

  late final Dio _dio;

  /// Singleton instance for static access
  static ApiService? _instance;
  static ApiService get instance {
    _instance ??= ApiService();
    return _instance!;
  }

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        validateStatus: (status) => status != null && status < 500,
      ),
    );

    _dio.interceptors.add(_AuthInterceptor(this));

    _dio.interceptors.add(InterceptorsWrapper(
      onError: (error, handler) {
        handler.next(error);
      },
    ));
  }

  /// Restore token from storage and set headers
  Future<void> _restoreAuth() async {
    final token = await _getStoredToken();
    if (token != null) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
      _dio.options.headers['Cookie'] = 'wesal-session=$token';
    }
  }

  /// استعادة الرمز المحفوظ
  Future<String?> _getStoredToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// حفظ الرمز
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  /// حذف الرمز
  Future<void> _removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  /// حفظ بيانات المستخدم
  Future<void> _saveUserData(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(userData));
  }

  /// استعادة بيانات المستخدم المحفوظة
  Future<Map<String, dynamic>?> _getStoredUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_userKey);
    if (data != null) {
      return jsonDecode(data) as Map<String, dynamic>;
    }
    return null;
  }

  /// تعيين رمز المصادقة في الرأس (public)
  Future<void> setAuthToken(String token) async {
    _dio.options.headers['Authorization'] = 'Bearer $token';
    _dio.options.headers['Cookie'] = 'token=$token';
    await _saveToken(token);
  }

  /// Clear auth token (public)
  Future<void> clearAuthToken() async {
    _dio.options.headers.remove('Authorization');
    _dio.options.headers.remove('Cookie');
    await _removeToken();
  }

  /// Fetch user profile (public alias for getProfile)
  Future<Map<String, dynamic>?> fetchProfile() async {
    final result = await getProfile();
    if (result.success && result.data != null) {
      return result.data!.toJson();
    }
    return null;
  }

  /// Fetch posts - alias with simpler name
  Future<List<Post>> fetchPosts({String? section}) async {
    final result = await getPosts(section: section);
    if (result.success && result.data != null) {
      return result.data!;
    }
    return [];
  }

  /// Fetch doctors - alias with simpler name
  Future<List<Doctor>> fetchDoctors() async {
    final result = await getDoctors();
    if (result.success && result.data != null) {
      return result.data!;
    }
    return [];
  }

  /// Toggle like - alias for toggleReaction
  Future<void> toggleLike(String postId) async {
    await toggleReaction(postId: postId, type: 'like');
  }

  /// Verify OTP
  Future<ApiResponse<void>> verifyOtp({required String email, required String otp}) async {
    try {
      await _restoreAuth();
      final response = await _dio.post(
        '/api/auth/verify-otp',
        data: {'email': email, 'otp': otp},
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return ApiResponse.success(null, statusCode: response.statusCode);
      }
      return ApiResponse.failure('الرمز غير صحيح', statusCode: response.statusCode);
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ أثناء التحقق');
    }
  }

  /// Resend OTP
  Future<ApiResponse<void>> resendOtp(String email) async {
    try {
      final response = await _dio.post(
        '/api/auth/resend-otp',
        data: {'email': email},
      );
      return ApiResponse.success(null, statusCode: response.statusCode);
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ أثناء إعادة إرسال الرمز');
    }
  }

  // ==================== المصادقة ====================

  /// تسجيل الدخول
  Future<ApiResponse<User>> login({
    required String email,
    required String password,
  }) async {
    try {
      await _restoreAuth();
      final response = await _dio.post(
        '/api/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      // استخراج الرمز من Set-Cookie (wesal-session) أو من الاستجابة
      String? token;
      final setCookie = response.headers.value('set-cookie');
      if (setCookie != null) {
        // يبحث عن wesal-session أولاً (المستخدم في API الحقيقي)
        var match = RegExp(r'wesal-session=([^;]+)').firstMatch(setCookie);
        token = match?.group(1);
        // إذا لم يجدها، يبحث عن token=
        token ??= RegExp(r'token=([^;]+)').firstMatch(setCookie)?.group(1);
      }

      // إذا لم نجد الرمز في الكوكيز، نبحث في الجسم
      final body = response.data;
      if (body is Map<String, dynamic>) {
        token ??= body['token'] ?? body['accessToken'] ?? body['access_token'];

        final userData = body['user'] ?? body;
        final user = User.fromJson(userData);

        if (token != null) {
          await _saveToken(token);
          await setAuthToken(token);
        }
        await _saveUserData(userData);

        return ApiResponse.success(user, statusCode: response.statusCode);
      }

      return ApiResponse.failure('استجابة غير صالحة من الخادم');
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ غير متوقع');
    }
  }

  /// إنشاء حساب جديد
  Future<ApiResponse<User>> register({
    required String email,
    required String password,
    required String name,
    String? phone,
    String role = 'user',
  }) async {
    try {
      await _restoreAuth();
      final response = await _dio.post(
        '/api/auth/register',
        data: {
          'email': email,
          'password': password,
          'realName': name,
          'phone': phone,
          'role': role,
        },
      );

      final body = response.data;
      if (body is Map<String, dynamic>) {
        final user = User.fromJson(body['user'] ?? body);

        final token = body['token'] ?? body['accessToken'];
        if (token != null) {
          await _saveToken(token);
          await setAuthToken(token);
        }

        await _saveUserData(body['user'] ?? body);
        return ApiResponse.success(user, statusCode: response.statusCode);
      }

      return ApiResponse.failure('استجابة غير صالحة من الخادم');
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ غير متوقع');
    }
  }

  /// تسجيل الخروج
  Future<ApiResponse<void>> logout() async {
    try {
      await _dio.post('/api/auth/logout');
      await clearAuthToken();
      return ApiResponse.success(null);
    } on DioException catch (e) {
      // حتى لو فشل، نزيل البيانات المحلية
      await clearAuthToken();
      return ApiResponse.success(null);
    } catch (e) {
      await clearAuthToken();
      return ApiResponse.success(null);
    }
  }

  /// التحقق من الجلسة
  Future<ApiResponse<User>> getSession() async {
    try {
      await _restoreAuth();

      final response = await _dio.get('/api/auth/session');
      final body = response.data;

      if (body is Map<String, dynamic>) {
        final user = body['user'] != null
            ? User.fromJson(body['user'] as Map<String, dynamic>)
            : null;

        if (user != null) {
          await _saveUserData(body['user'] as Map<String, dynamic>);
          return ApiResponse.success(user);
        }

        // إذا لم يكن هناك مستخدم، نحاول قراءة البيانات المحفوظة
        final stored = await _getStoredUserData();
        if (stored != null) {
          return ApiResponse.success(User.fromJson(stored));
        }

        return ApiResponse.failure('لم يتم العثور على جلسة صالحة');
      }

      return ApiResponse.failure('استجابة غير صالحة');
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _removeToken();
        return ApiResponse.failure('الجلسة منتهية الصلاحية');
      }
      // في حالة عدم الاتصال، نحاول البيانات المحلية
      final stored = await _getStoredUserData();
      if (stored != null) {
        return ApiResponse.success(User.fromJson(stored));
      }
      return _handleDioError(e);
    } catch (e) {
      final stored = await _getStoredUserData();
      if (stored != null) {
        return ApiResponse.success(User.fromJson(stored));
      }
      return ApiResponse.failure('حدث خطأ غير متوقع');
    }
  }

  // ==================== المنشورات ====================

  /// جلب قائمة المنشورات
  Future<ApiResponse<List<Post>>> getPosts({
    String? section,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      await _restoreAuth();
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      if (section != null && section.isNotEmpty) {
        queryParams['section'] = section;
      }

      final response = await _dio.get(
        '/api/posts',
        queryParameters: queryParams,
      );

      final body = response.data;
      List<Post> posts = [];

      if (body is Map<String, dynamic>) {
        final postsData = body['posts'] ?? body['data'] ?? body;
        if (postsData is List) {
          posts = postsData.map((e) => Post.fromJson(e as Map<String, dynamic>)).toList();
        }
      } else if (body is List) {
        posts = body.map((e) => Post.fromJson(e as Map<String, dynamic>)).toList();
      }

      return ApiResponse.success(posts, statusCode: response.statusCode);
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ أثناء جلب المنشورات');
    }
  }

  /// إنشاء منشور جديد
  Future<ApiResponse<Post>> createPost({
    required String content,
    List<String>? moods,
    String? section,
    String? title,
    bool isAnonymous = false,
  }) async {
    try {
      await _restoreAuth();
      final data = <String, dynamic>{
        'content': content,
        'isAnonymous': isAnonymous,
      };
      if (moods != null && moods.isNotEmpty) data['moods'] = moods;
      if (section != null) data['section'] = section;
      if (title != null && title.isNotEmpty) data['title'] = title;

      final response = await _dio.post('/api/posts', data: data);
      final body = response.data;

      if (body is Map<String, dynamic>) {
        final post = Post.fromJson(body['post'] ?? body);
        return ApiResponse.success(post);
      }

      return ApiResponse.failure('استجابة غير صالحة');
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ أثناء إنشاء المنشور');
    }
  }

  /// جلب منشور واحد
  Future<ApiResponse<Post>> getPost(String id) async {
    try {
      await _restoreAuth();
      final response = await _dio.get('/api/posts/$id');
      final body = response.data;

      if (body is Map<String, dynamic>) {
        final post = Post.fromJson(body['post'] ?? body);
        return ApiResponse.success(post);
      }

      return ApiResponse.failure('استجابة غير صالحة');
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ أثناء جلب المنشور');
    }
  }

  // ==================== التعليقات ====================

  /// جلب تعليقات منشور
  Future<ApiResponse<List<Comment>>> getComments(String postId) async {
    try {
      await _restoreAuth();
      final response = await _dio.get('/api/posts/$postId/comments');
      final body = response.data;
      List<Comment> comments = [];

      if (body is Map<String, dynamic>) {
        final commentsData = body['comments'] ?? body['data'] ?? body;
        if (commentsData is List) {
          comments = commentsData
              .map((e) => Comment.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      } else if (body is List) {
        comments = body.map((e) => Comment.fromJson(e as Map<String, dynamic>)).toList();
      }

      return ApiResponse.success(comments);
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ أثناء جلب التعليقات');
    }
  }

  /// إضافة تعليق
  Future<ApiResponse<Comment>> createComment({
    required String postId,
    required String content,
    String? parentId,
  }) async {
    try {
      await _restoreAuth();
      final data = <String, dynamic>{'content': content};
      if (parentId != null) data['parentId'] = parentId;

      final response = await _dio.post('/api/posts/$postId/comments', data: data);
      final body = response.data;

      if (body is Map<String, dynamic>) {
        final comment = Comment.fromJson(body['comment'] ?? body);
        return ApiResponse.success(comment);
      }

      return ApiResponse.failure('استجابة غير صالحة');
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ أثناء إضافة التعليق');
    }
  }

  // ==================== التفاعلات ====================

  /// تبديل تفاعل على منشور
  Future<ApiResponse<Map<String, dynamic>>> toggleReaction({
    required String postId,
    required String type,
  }) async {
    try {
      await _restoreAuth();
      final response = await _dio.post(
        '/api/posts/$postId/reactions',
        data: {'type': type},
      );
      final body = response.data;

      if (body is Map<String, dynamic>) {
        return ApiResponse.success(body);
      }

      return ApiResponse.failure('استجابة غير صالحة');
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ أثناء التفاعل');
    }
  }

  // ==================== الأطباء ====================

  /// جلب قائمة الأطباء
  Future<ApiResponse<List<Doctor>>> getDoctors() async {
    try {
      await _restoreAuth();
      final response = await _dio.get('/api/doctors');
      final body = response.data;
      List<Doctor> doctors = [];

      if (body is Map<String, dynamic>) {
        final doctorsData = body['doctors'] ?? body['data'] ?? body;
        if (doctorsData is List) {
          doctors = doctorsData
              .map((e) => Doctor.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      } else if (body is List) {
        doctors = body.map((e) => Doctor.fromJson(e as Map<String, dynamic>)).toList();
      }

      return ApiResponse.success(doctors);
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ أثناء جلب الأطباء');
    }
  }

  // ==================== المواعيد ====================

  /// جلب المواعيد
  Future<ApiResponse<List<Appointment>>> getAppointments() async {
    try {
      await _restoreAuth();
      final response = await _dio.get('/api/appointments');
      final body = response.data;
      List<Appointment> appointments = [];

      if (body is Map<String, dynamic>) {
        final data = body['appointments'] ?? body['data'] ?? body;
        if (data is List) {
          appointments = data
              .map((e) => Appointment.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      } else if (body is List) {
        appointments = body
            .map((e) => Appointment.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      return ApiResponse.success(appointments);
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ أثناء جلب المواعيد');
    }
  }

  /// إنشاء موعد جديد
  Future<ApiResponse<Appointment>> createAppointment({
    required String doctorId,
    required DateTime date,
    required String reason,
  }) async {
    try {
      await _restoreAuth();
      final response = await _dio.post(
        '/api/appointments',
        data: {
          'doctorId': doctorId,
          'appointmentDate': date.toIso8601String(),
          'reason': reason,
        },
      );
      final body = response.data;

      if (body is Map<String, dynamic>) {
        final appointment = Appointment.fromJson(body['appointment'] ?? body);
        return ApiResponse.success(appointment);
      }

      return ApiResponse.failure('استجابة غير صالحة');
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ أثناء حجز الموعد');
    }
  }

  // ==================== الدردشة ====================

  /// جلب رسائل غرفة الدردشة
  Future<ApiResponse<List<ChatMessage>>> getChatMessages(String roomId) async {
    try {
      await _restoreAuth();
      final response = await _dio.get('/api/chat/$roomId/messages');
      final body = response.data;
      List<ChatMessage> messages = [];

      if (body is Map<String, dynamic>) {
        final data = body['messages'] ?? body['data'] ?? body;
        if (data is List) {
          messages = data
              .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      } else if (body is List) {
        messages = body
            .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      return ApiResponse.success(messages);
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ أثناء جلب الرسائل');
    }
  }

  /// إرسال رسالة
  Future<ApiResponse<ChatMessage>> sendMessage({
    required String roomId,
    required String content,
  }) async {
    try {
      await _restoreAuth();
      final response = await _dio.post(
        '/api/chat/$roomId/messages',
        data: {'content': content},
      );
      final body = response.data;

      if (body is Map<String, dynamic>) {
        final message = ChatMessage.fromJson(body['message'] ?? body);
        return ApiResponse.success(message);
      }

      return ApiResponse.failure('استجابة غير صالحة');
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ أثناء إرسال الرسالة');
    }
  }

  // ==================== المفضلة ====================

  /// جلب المفضلة
  Future<ApiResponse<List<Bookmark>>> getBookmarks() async {
    try {
      await _restoreAuth();
      final response = await _dio.get('/api/bookmarks');
      final body = response.data;
      List<Bookmark> bookmarks = [];

      if (body is Map<String, dynamic>) {
        final data = body['bookmarks'] ?? body['data'] ?? body;
        if (data is List) {
          bookmarks = data
              .map((e) => Bookmark.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      } else if (body is List) {
        bookmarks = body
            .map((e) => Bookmark.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      return ApiResponse.success(bookmarks);
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ أثناء جلب المفضلة');
    }
  }

  /// تبديل مفضلة
  Future<ApiResponse<Map<String, dynamic>>> toggleBookmark(String postId) async {
    try {
      await _restoreAuth();
      final response = await _dio.post('/api/bookmarks', data: {
        'postId': postId,
      });
      final body = response.data;

      if (body is Map<String, dynamic>) {
        return ApiResponse.success(body);
      }

      return ApiResponse.failure('استجابة غير صالحة');
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ أثناء تحديث المفضلة');
    }
  }

  // ==================== الإشعارات ====================

  /// جلب الإشعارات
  Future<ApiResponse<List<NotificationModel>>> getNotifications() async {
    try {
      await _restoreAuth();
      final response = await _dio.get('/api/notifications');
      final body = response.data;
      List<NotificationModel> notifications = [];

      if (body is Map<String, dynamic>) {
        final data = body['notifications'] ?? body['data'] ?? body;
        if (data is List) {
          notifications = data
              .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      } else if (body is List) {
        notifications = body
            .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      return ApiResponse.success(notifications);
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ أثناء جلب الإشعارات');
    }
  }

  /// تعليم جميع الإشعارات كمقروءة
  Future<ApiResponse<void>> markNotificationsRead() async {
    try {
      await _restoreAuth();
      await _dio.put('/api/notifications');
      return ApiResponse.success(null);
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ أثناء تحديث الإشعارات');
    }
  }

  // ==================== الملف الشخصي ====================

  /// جلب الملف الشخصي
  Future<ApiResponse<Profile>> getProfile() async {
    try {
      await _restoreAuth();
      final response = await _dio.get('/api/profiles/me');
      final body = response.data;

      if (body is Map<String, dynamic>) {
        final profile = Profile.fromJson(body['profile'] ?? body);
        return ApiResponse.success(profile);
      }

      return ApiResponse.failure('استجابة غير صالحة');
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ أثناء جلب الملف الشخصي');
    }
  }

  /// تحديث الملف الشخصي
  Future<ApiResponse<Profile>> updateProfile({
    String? bio,
    String? location,
    String? avatarUrl,
  }) async {
    try {
      await _restoreAuth();
      final data = <String, dynamic>{};
      if (bio != null) data['bio'] = bio;
      if (location != null) data['location'] = location;
      if (avatarUrl != null) data['avatarUrl'] = avatarUrl;

      final response = await _dio.patch('/api/profiles/me', data: data);
      final body = response.data;

      if (body is Map<String, dynamic>) {
        final profile = Profile.fromJson(body['profile'] ?? body);
        return ApiResponse.success(profile);
      }

      return ApiResponse.failure('استجابة غير صالحة');
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ أثناء تحديث الملف الشخصي');
    }
  }

  // ==================== السمعة ====================

  /// جلب سجل السمعة
  Future<ApiResponse<Map<String, dynamic>>> getReputation(String userId) async {
    try {
      await _restoreAuth();
      final response = await _dio.get('/api/reputation/$userId');
      final body = response.data;

      if (body is Map<String, dynamic>) {
        return ApiResponse.success(body);
      }

      return ApiResponse.failure('استجابة غير صالحة');
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.failure('حدث خطأ أثناء جلب السمعة');
    }
  }

  // ==================== المساعدات ====================

  /// معالجة أخطاء Dio
  ApiResponse<T> _handleDioError<T>(DioException e) {
    String message;
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        message = 'انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى.';
        break;
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final body = e.response?.data;

        if (body is Map<String, dynamic>) {
          message = body['error'] ?? body['message'] ?? body['msg'] ?? 'حدث خطأ في الخادم';
        } else if (body is String && body.isNotEmpty) {
          try {
            final parsed = jsonDecode(body);
            if (parsed is Map<String, dynamic>) {
              message = parsed['error'] ?? parsed['message'] ?? 'حدث خطأ في الخادم';
            } else {
              message = 'حدث خطأ في الخادم';
            }
          } catch (_) {
            message = 'حدث خطأ في الخادم';
          }
        } else {
          switch (statusCode) {
            case 400:
              message = 'طلب غير صالح. يرجى التحقق من البيانات المدخلة.';
              break;
            case 401:
              message = 'يرجى تسجيل الدخول أولاً.';
              break;
            case 403:
              message = 'ليس لديك صلاحية للقيام بهذا الإجراء.';
              break;
            case 404:
              message = 'المورد المطلوب غير موجود.';
              break;
            case 409:
              message = 'هذا البريد الإلكتروني مسجل مسبقاً.';
              break;
            case 422:
              message = 'البيانات المدخلة غير صحيحة.';
              break;
            case 429:
              message = 'تم تجاوز عدد المحاولات. يرجى المحاولة لاحقاً.';
              break;
            default:
              message = 'حدث خطأ في الخادم ($statusCode).';
          }
        }
        return ApiResponse.failure(message, statusCode: statusCode);
      case DioExceptionType.cancel:
        message = 'تم إلغاء الطلب.';
        break;
      case DioExceptionType.connectionError:
        message = 'لا يمكن الاتصال بالخادم. تحقق من اتصالك بالإنترنت.';
        break;
      case DioExceptionType.unknown:
      default:
        message = 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';
        break;
    }

    return ApiResponse.failure(message);
  }

  /// التحقق مما إذا كان المستخدم مسجلاً الدخول
  Future<bool> isLoggedIn() async {
    final token = await _getStoredToken();
    if (token != null) {
      await setAuthToken(token);
      return true;
    }
    return false;
  }

  /// الحصول على بيانات المستخدم المخزنة محلياً
  Future<User?> getCachedUser() async {
    final data = await _getStoredUserData();
    if (data != null) {
      return User.fromJson(data);
    }
    return null;
  }
}

/// معترض المصادقة التلقائي
class _AuthInterceptor extends Interceptor {
  final ApiService _apiService;

  _AuthInterceptor(this._apiService);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // التأكد من وجود الرمز في الرأس
    final token = await _apiService._getStoredToken();
    if (token != null && !options.headers.containsKey('Authorization')) {
      options.headers['Authorization'] = 'Bearer $token';
      options.headers['Cookie'] = 'wesal-session=$token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // محاولة إعادة المحاولة في حالة انتهاء صلاحية الرمز
    if (err.response?.statusCode == 401) {
      // لا يمكن تجديد الرمز، نحذف البيانات المحلية
      await _apiService._removeToken();
    }
    handler.next(err);
  }
}
