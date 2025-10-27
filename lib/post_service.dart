import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:path/path.dart' as p;
import 'data_models.dart';

class PostService with ChangeNotifier {
  List<Post> _posts = [];
  bool _isLoading = true;

  List<Post> get allPosts => List.from(_posts.reversed);
  bool get isLoading => _isLoading;

  PostService() {
    init();
  }

  Future<void> init() async {
    await _loadPosts();
    _isLoading = false;
    notifyListeners();
  }

  Future<File> get _postsFile async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/posts.json');
  }

  Future<void> _loadPosts() async {
    try {
      final file = await _postsFile;
      if (await file.exists()) {
        final contents = await file.readAsString();
        if (contents.isNotEmpty) {
          final List<dynamic> jsonList = json.decode(contents);
          _posts = jsonList.map((json) => Post.fromJson(json)).toList();
        } else {
          _posts = [];
        }
      } else {
        _posts = [];
      }
    } catch (e) {
      // ignore: avoid_print
      print("Error loading posts: $e");
      _posts = [];
    }
  }

  Future<void> _savePosts() async {
    try {
      final file = await _postsFile;
      final jsonList = _posts.map((post) => post.toJson()).toList();
      await file.writeAsString(json.encode(jsonList));
    } catch (e) {
      // ignore: avoid_print
      print("Error saving posts: $e");
    }
  }

  Future<void> addPost({
    required User user,
    required String description,
    File? imageFile,
  }) async {
    String imageUrl;

    if (imageFile != null) {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = '${const Uuid().v4()}${p.extension(imageFile.path)}';
      final savedImage = await imageFile.copy('${appDir.path}/$fileName');
      imageUrl = savedImage.path;
    } else {
      imageUrl = 'https://picsum.photos/seed/${const Uuid().v4()}/1080/1350';
    }

    final newPost = Post(
      id: const Uuid().v4(),
      user: user,
      description: description,
      imageUrl: imageUrl,
      createdAt: DateTime.now(),
    );

    _posts.add(newPost);
    await _savePosts();
    notifyListeners();
  }

  Post? getPostById(String postId) {
    try {
      return _posts.firstWhere((p) => p.id == postId);
    } catch (e) {
      return null;
    }
  }

  Future<void> adoptPost(Post post) async {
    if (!_posts.any((p) => p.id == post.id)) {
      _posts.add(post);
      await _savePosts();
      notifyListeners();
    }
  }

  Future<void> toggleLike(String postId) async {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final oldPost = _posts[index];
      final newPost = oldPost.copyWith(
        isLiked: !oldPost.isLiked,
        likeCount: oldPost.isLiked ? oldPost.likeCount - 1 : oldPost.likeCount + 1,
      );
      _posts[index] = newPost;
      await _savePosts();
      notifyListeners();
    }
  }

  Future<void> toggleBookmark(String postId) async {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final oldPost = _posts[index];
      final newPost = oldPost.copyWith(
        isBookmarked: !oldPost.isBookmarked,
      );
      _posts[index] = newPost;
      await _savePosts();
      notifyListeners();
    }
  }

  Future<void> addComment(String postId, String text, User currentUser) async {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final oldPost = _posts[index];
      final newComment = Comment(
        id: const Uuid().v4(),
        postId: postId,
        userId: currentUser.id,
        username: currentUser.username,
        avatarUrl: currentUser.avatarUrl,
        text: text,
        createdAt: DateTime.now(),
      );
      final updatedComments = List<Comment>.from(oldPost.comments)..add(newComment);
      final newPost = oldPost.copyWith(
        comments: updatedComments,
        commentCount: oldPost.commentCount + 1,
      );
      _posts[index] = newPost;
      await _savePosts();
      notifyListeners();
    }
  }

  List<Post> getPostsForUser(String userId) {
    return _posts.where((post) => post.user.id == userId).toList().reversed.toList();
  }
}