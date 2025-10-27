import 'dart:io';
import 'package:flutter/material.dart';

class User {
  final String id;
  final String username;
  final String email;
  final String? password; 
  final String avatarUrl;
  final String bio;
  final List<String> followingIds;
  final List<String> followerIds;

  User({
    required this.id,
    required this.username,
    required this.email,
    this.password,
    required this.avatarUrl,
    this.bio = 'A passionate user of Studify!',
    required this.followingIds,
    required this.followerIds,
  });

  bool get isLocalAvatar => !avatarUrl.startsWith('http');
  ImageProvider get avatarImage {
    if (isLocalAvatar) {
      final file = File(avatarUrl);
      if (file.existsSync()) {
        return FileImage(file);
      }
    }
    return NetworkImage(avatarUrl.startsWith('http') ? avatarUrl : 'https://i.pravatar.cc/150');
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'email': email,
        'password': password,
        'avatarUrl': avatarUrl,
        'bio': bio,
        'followingIds': followingIds,
        'followerIds': followerIds,
      };

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'],
        username: json['username'],
        email: json['email'],
        password: json['password'],
        avatarUrl: json['avatarUrl'],
        bio: json['bio'] ?? 'A passionate user of Studify!',
        followingIds: List<String>.from(json['followingIds'] ?? []),
        followerIds: List<String>.from(json['followerIds'] ?? []),
      );
  
  User copyWith({
    String? id,
    String? username,
    String? email,
    String? password,
    String? avatarUrl,
    String? bio,
    List<String>? followingIds,
    List<String>? followerIds,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      password: password ?? this.password,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      followingIds: followingIds ?? this.followingIds,
      followerIds: followerIds ?? this.followerIds,
    );
  }
}

class Story {
  final String id;
  final User user;
  final String imageUrl;
  final bool isViewed;

  Story({required this.id, required this.user, required this.imageUrl, this.isViewed = false});
}

class Comment {
  final String id;
  final String postId;
  final String userId;
  final String username;
  final String avatarUrl;
  final String text;
  final DateTime createdAt;

  Comment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.username,
    required this.avatarUrl,
    required this.text,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'postId': postId,
        'userId': userId,
        'username': username,
        'avatarUrl': avatarUrl,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Comment.fromJson(Map<String, dynamic> json) => Comment(
        id: json['id'],
        postId: json['postId'],
        userId: json['userId'],
        username: json['username'],
        avatarUrl: json['avatarUrl'],
        text: json['text'],
        createdAt: DateTime.parse(json['createdAt']),
      );
}

class Post {
  final String id;
  final User user;
  final String imageUrl;
  final String description;
  int likeCount;
  int commentCount;
  bool isLiked;
  bool isBookmarked;
  final DateTime createdAt;
  final List<Comment> comments;

  Post({
    required this.id,
    required this.user,
    required this.imageUrl,
    required this.description,
    this.likeCount = 0,
    this.commentCount = 0,
    this.isLiked = false,
    this.isBookmarked = false,
    required this.createdAt,
    this.comments = const [],
  });

  bool get isLocalImage => !imageUrl.startsWith('http');

  Post copyWith({
    int? likeCount,
    int? commentCount,
    bool? isLiked,
    bool? isBookmarked,
    List<Comment>? comments,
  }) {
    return Post(
      id: id,
      user: user,
      imageUrl: imageUrl,
      description: description,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      isLiked: isLiked ?? this.isLiked,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      createdAt: createdAt,
      comments: comments ?? this.comments,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user': user.toJson(),
        'imageUrl': imageUrl,
        'description': description,
        'likeCount': likeCount,
        'commentCount': commentCount,
        'isLiked': isLiked,
        'isBookmarked': isBookmarked,
        'createdAt': createdAt.toIso8601String(),
        'comments': comments.map((c) => c.toJson()).toList(),
      };

  factory Post.fromJson(Map<String, dynamic> json) {
    List<Comment> comments = [];
    if (json['comments'] != null) {
      comments = (json['comments'] as List).map((c) => Comment.fromJson(c)).toList();
    }

    return Post(
      id: json['id'],
      user: User.fromJson(json['user']),
      imageUrl: json['imageUrl'],
      description: json['description'],
      likeCount: json['likeCount'] ?? 0,
      commentCount: json['commentCount'] ?? 0,
      isLiked: json['isLiked'] ?? false,
      isBookmarked: json['isBookmarked'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      comments: comments,
    );
  }
}

class ChatMessage {
  final String id;
  final String text;
  final String senderId;
  final DateTime createdAt;
  final bool isSentByMe;

  ChatMessage({
    required this.id,
    required this.text,
    required this.senderId,
    required this.createdAt,
    required this.isSentByMe,
  });
}