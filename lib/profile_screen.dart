import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_constant.dart';
import '../auth_service.dart';
import '../post_service.dart';
import '../data_models.dart';
import 'settings_page.dart';
import 'edit_profile_page.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthService, PostService>(
      builder: (context, authService, postService, child) {
        final User? user = authService.currentUser;

        if (user == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: AppBar(
              title: Text(user.username, style: const TextStyle(fontWeight: FontWeight.bold)),
              centerTitle: true,
              elevation: 0,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              actions: [
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const SettingsPage()),
                    );
                  },
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
            ),
            body: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(AppConstant.PADDING_MEDIUM),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundImage: user.avatarImage,
                          ),
                          const SizedBox(height: AppConstant.PADDING_MEDIUM),
                          Text('@${user.username}', style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: AppConstant.PADDING_SMALL),
                          Text(
                            user.bio,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppConstant.TEXT_SECONDARY),
                          ),
                          const SizedBox(height: AppConstant.PADDING_LARGE),
                          _buildProfileStats(context, user, postService),
                          const SizedBox(height: AppConstant.PADDING_LARGE),
                          _buildActionButtons(context, user),
                        ],
                      ),
                    ),
                  ),
                  SliverPersistentHeader(
                    delegate: _SliverAppBarDelegate(
                      TabBar(
                        indicatorColor: AppConstant.PRIMARY_COLOR,
                        labelColor: Theme.of(context).textTheme.bodyLarge?.color,
                        unselectedLabelColor: AppConstant.TEXT_SECONDARY,
                        tabs: const [
                          Tab(icon: Icon(Icons.grid_on_rounded)),
                          Tab(icon: Icon(Icons.bookmark_border_rounded)),
                        ],
                      ),
                    ),
                    pinned: true,
                  ),
                ];
              },
              body: TabBarView(
                children: [
                  _buildPostsGrid(context, postService: postService, userId: user.id),
                  _buildPostsGrid(context, postService: postService, userId: user.id, bookmarkedOnly: true),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPostsGrid(BuildContext context, {required PostService postService, required String userId, bool bookmarkedOnly = false}) {
    final posts = bookmarkedOnly
        ? postService.allPosts.where((p) => p.isBookmarked).toList()
        : postService.getPostsForUser(userId);

    if (posts.isEmpty) {
      return Center(
        child: Text(
          bookmarkedOnly ? 'No bookmarked posts yet.' : 'No posts yet. Create one!',
          style: const TextStyle(color: AppConstant.TEXT_SECONDARY),
        ),
      );
    }
    
    return GridView.builder(
      padding: const EdgeInsets.all(AppConstant.PADDING_SMALL),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: AppConstant.PADDING_SMALL,
        mainAxisSpacing: AppConstant.PADDING_SMALL,
      ),
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        return ClipRRect(
          borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_SMALL),
          child: post.isLocalImage
              ? Image.file(File(post.imageUrl), fit: BoxFit.cover)
              : Image.network(post.imageUrl, fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    return progress == null ? child : const Center(child: CircularProgressIndicator());
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.error);
                  },
                ),
        );
      },
    );
  }

  Row _buildActionButtons(BuildContext context, User user) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => EditProfilePage(user: user)));
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppConstant.PRIMARY_COLOR,
                foregroundColor: Colors.white),
            child: const Text('Edit Profile'),
          ),
        ),
        const SizedBox(width: AppConstant.PADDING_SMALL),
        Expanded(
          child: OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Theme.of(context).dividerColor),
            ),
            child: Text(
              'Share Profile',
              style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileStats(BuildContext context, User user, PostService postService) {
    final userPostsCount = postService.getPostsForUser(user.id).length;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _statItem('Posts', userPostsCount.toString()),
        _statItem('Followers', user.followerIds.length.toString()),
        _statItem('Following', user.followingIds.length.toString()),
      ],
    );
  }

  Column _statItem(String label, String count) {
    return Column(
      children: [
        Text(count, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: AppConstant.FONT_SUBTITLE)),
        Text(label, style: const TextStyle(color: AppConstant.TEXT_SECONDARY, fontSize: AppConstant.FONT_BODY)),
      ],
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);
  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}