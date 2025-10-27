import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../data_models.dart';
import '../app_constant.dart';
import '../post_service.dart';
import '../post_detail_page.dart';
import '../profile_screen.dart';
import '../user_profile_page.dart';
import '../auth_service.dart';

class PostCard extends StatelessWidget {
  final Post post;
  const PostCard({super.key, required this.post});
  
  void _navigateToUserProfile(BuildContext context, User user) {
    final currentUserId = Provider.of<AuthService>(context, listen: false).currentUser?.id;
    if (user.id == currentUserId) {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
    } else {
        Navigator.push(context, MaterialPageRoute(builder: (_) => UserProfilePage(user: user)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        vertical: AppConstant.PADDING_SMALL,
        horizontal: AppConstant.PADDING_MEDIUM,
      ),
      elevation: AppConstant.ELEVATION,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          _buildImage(context),
          _buildActionButtons(context),
          _buildInfoSection(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final authService = context.watch<AuthService>();
    final bool isCurrentUserPost = authService.currentUser?.id == post.user.id;
    final bool isFollowing = authService.isFollowing(post.user.id);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstant.PADDING_MEDIUM, vertical: AppConstant.PADDING_SMALL),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _navigateToUserProfile(context, post.user),
            child: CircleAvatar(
              radius: 20,
              backgroundImage: post.user.avatarImage,
            ),
          ),
          const SizedBox(width: AppConstant.PADDING_MEDIUM),
          Expanded(
            child: GestureDetector(
              onTap: () => _navigateToUserProfile(context, post.user),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.user.username,
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    timeago.format(post.createdAt),
                    style: const TextStyle(color: AppConstant.TEXT_SECONDARY, fontSize: AppConstant.FONT_CAPTION),
                  ),
                ],
              ),
            ),
          ),
          if (!isCurrentUserPost)
            TextButton(
              onPressed: () {
                authService.toggleFollow(post.user.id);
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                visualDensity: VisualDensity.compact,
              ),
              child: Text(
                isFollowing ? 'Following' : 'Follow',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isFollowing ? AppConstant.TEXT_SECONDARY : AppConstant.PRIMARY_COLOR,
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.more_horiz),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    final postService = Provider.of<PostService>(context, listen: false);
    return GestureDetector(
      onDoubleTap: () async {
        if (post.id.startsWith('api_')) {
          await postService.adoptPost(post);
        }
        await postService.toggleLike(post.id);
      },
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(0), bottom: Radius.circular(0)),
        child: AspectRatio(
          aspectRatio: 4 / 5,
          child: post.isLocalImage
              ? Image.file(
                  File(post.imageUrl),
                  fit: BoxFit.cover,
                )
              : CachedNetworkImage(
                  imageUrl: post.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Shimmer.fromColors(
                    baseColor: Colors.grey[300]!,
                    highlightColor: Colors.grey[100]!,
                    child: const ColoredBox(color: Colors.white),
                  ),
                  errorWidget: (context, url, error) => const Icon(Icons.error, color: AppConstant.ERROR_COLOR),
                ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final postService = Provider.of<PostService>(context, listen: false);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstant.PADDING_SMALL),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                icon: Icon(
                  post.isLiked ? Icons.favorite : Icons.favorite_border,
                  color: post.isLiked ? AppConstant.PRIMARY_COLOR : AppConstant.TEXT_SECONDARY,
                ),
                onPressed: () async {
                  if (post.id.startsWith('api_')) {
                    await postService.adoptPost(post);
                  }
                  await postService.toggleLike(post.id);
                },
              ),
              IconButton(
                icon: const Icon(Icons.mode_comment_outlined, color: AppConstant.TEXT_SECONDARY),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => PostDetailPage(postId: post.id, initialPost: post)),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.send_outlined, color: AppConstant.TEXT_SECONDARY),
                onPressed: () {},
              ),
            ],
          ),
          IconButton(
            icon: Icon(
              post.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: post.isBookmarked ? AppConstant.PRIMARY_COLOR : AppConstant.TEXT_SECONDARY,
            ),
            onPressed: () async {
              if (post.id.startsWith('api_')) {
                await postService.adoptPost(post);
              }
              await postService.toggleBookmark(post.id);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppConstant.PADDING_MEDIUM, 0, AppConstant.PADDING_MEDIUM, AppConstant.PADDING_MEDIUM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${post.likeCount} likes', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: AppConstant.PADDING_SMALL / 2),
          RichText(
            text: TextSpan(
              style: DefaultTextStyle.of(context).style,
              children: [
                TextSpan(
                  text: '${post.user.username} ',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: post.description),
              ],
            ),
          ),
          const SizedBox(height: AppConstant.PADDING_SMALL / 2),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PostDetailPage(postId: post.id, initialPost: post)),
              );
            },
            child: Text(
              'View all ${post.commentCount} comments',
              style: const TextStyle(color: AppConstant.TEXT_SECONDARY),
            ),
          ),
        ],
      ),
    );
  }
}