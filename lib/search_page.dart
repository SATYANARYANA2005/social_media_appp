import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../app_constant.dart';
import '../auth_service.dart';
import '../data_models.dart';
import '../api_service.dart';
import '../post_service.dart';
import 'user_profile_page.dart';
import 'post_detail_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  final ApiService _apiService = ApiService();
  List<Post> _allPosts = [];
  List<Post> _filteredPosts = [];
  List<User> _allUsers = [];
  List<User> _filteredUsers = [];
  bool _isLoading = true;
  int _selectedTab = 0; // 0 for posts, 1 for users

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      // Load posts from API
      final posts = await _apiService.fetchPosts(limit: 30);
      
      // Load users from AuthService
      final authService = Provider.of<AuthService>(context, listen: false);
      final currentUser = authService.currentUser;
      final users = authService.allUsers.where((user) => user.id != currentUser?.id).toList();
      
      setState(() {
        _allPosts = posts;
        _filteredPosts = posts;
        _allUsers = users;
        _filteredUsers = users;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredPosts = _allPosts;
        _filteredUsers = _allUsers;
      } else {
        // Filter posts
        _filteredPosts = _allPosts.where((post) {
          return post.description.toLowerCase().contains(query) ||
                 post.user.username.toLowerCase().contains(query);
        }).toList();

        // Filter users
        _filteredUsers = _allUsers.where((user) {
          return user.username.toLowerCase().contains(query) ||
                 user.email.toLowerCase().contains(query) ||
                 user.bio.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _filteredPosts = _allPosts;
      _filteredUsers = _allUsers;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(AppConstant.PADDING_MEDIUM),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search posts or users...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
              ),
            ),
          ),

          // Tab Bar
          Container(
            margin: const EdgeInsets.symmetric(horizontal: AppConstant.PADDING_MEDIUM),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildTabButton(0, 'Posts', _filteredPosts.length),
                ),
                Expanded(
                  child: _buildTabButton(1, 'Users', _filteredUsers.length),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppConstant.PADDING_MEDIUM),

          // Content
          Expanded(
            child: _isLoading
                ? _buildLoadingGrid()
                : _selectedTab == 0
                    ? _buildPostsContent()
                    : _buildUsersContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(int tabIndex, String title, int count) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = tabIndex;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppConstant.PADDING_MEDIUM),
        decoration: BoxDecoration(
          color: _selectedTab == tabIndex
              ? AppConstant.PRIMARY_COLOR
              : Colors.transparent,
          borderRadius: tabIndex == 0
              ? const BorderRadius.horizontal(left: Radius.circular(AppConstant.BORDER_RADIUS))
              : const BorderRadius.horizontal(right: Radius.circular(AppConstant.BORDER_RADIUS)),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                color: _selectedTab == tabIndex ? Colors.white : AppConstant.TEXT_SECONDARY,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              count.toString(),
              style: TextStyle(
                color: _selectedTab == tabIndex ? Colors.white : AppConstant.TEXT_SECONDARY,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingGrid() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: GridView.builder(
        padding: const EdgeInsets.all(AppConstant.PADDING_MEDIUM),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: AppConstant.PADDING_SMALL,
          mainAxisSpacing: AppConstant.PADDING_SMALL,
        ),
        itemBuilder: (_, __) => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS),
          ),
        ),
        itemCount: 6,
      ),
    );
  }

  Widget _buildPostsContent() {
    if (_filteredPosts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _searchController.text.isNotEmpty ? Icons.search_off : Icons.photo_library_outlined,
              size: 80,
              color: AppConstant.TEXT_SECONDARY.withOpacity(0.5),
            ),
            const SizedBox(height: AppConstant.PADDING_MEDIUM),
            Text(
              _searchController.text.isNotEmpty ? 'No posts found' : 'No posts available',
              style: const TextStyle(color: AppConstant.TEXT_SECONDARY),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(AppConstant.PADDING_MEDIUM),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppConstant.PADDING_SMALL,
        mainAxisSpacing: AppConstant.PADDING_SMALL,
        childAspectRatio: 0.8,
      ),
      itemCount: _filteredPosts.length,
      itemBuilder: (context, index) {
        final post = _filteredPosts[index];
        return PostGridItem(post: post);
      },
    );
  }

  Widget _buildUsersContent() {
    if (_filteredUsers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _searchController.text.isNotEmpty ? Icons.search_off : Icons.people_outline,
              size: 80,
              color: AppConstant.TEXT_SECONDARY.withOpacity(0.5),
            ),
            const SizedBox(height: AppConstant.PADDING_MEDIUM),
            Text(
              _searchController.text.isNotEmpty ? 'No users found' : 'No users available',
              style: const TextStyle(color: AppConstant.TEXT_SECONDARY),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _filteredUsers.length,
      itemBuilder: (context, index) {
        final user = _filteredUsers[index];
        return UserSearchTile(user: user);
      },
    );
  }
}

class PostGridItem extends StatelessWidget {
  final Post post;

  const PostGridItem({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final currentUser = authService.currentUser;
    final isCurrentUserPost = currentUser?.id == post.user.id;
    final isFollowing = authService.isFollowing(post.user.id);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PostDetailPage(postId: post.id, initialPost: post),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS),
        child: Stack(
          children: [
            // Post Image
            CachedNetworkImage(
              imageUrl: post.imageUrl,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              placeholder: (context, url) => Container(
                color: Colors.grey[300],
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (context, url, error) => Container(
                color: Colors.grey[300],
                child: const Icon(Icons.error, color: Colors.red),
              ),
            ),

            // Gradient Overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.7),
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black.withOpacity(0.3),
                  ],
                ),
              ),
            ),

            // Follow Button (Top Right) - Only show if not current user's post
            if (!isCurrentUserPost)
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () {
                    authService.toggleFollow(post.user.id);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isFollowing ? Colors.white : AppConstant.PRIMARY_COLOR,
                      borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_FULL),
                      border: isFollowing ? Border.all(color: AppConstant.PRIMARY_COLOR) : null,
                    ),
                    child: Text(
                      isFollowing ? 'Following' : 'Follow',
                      style: TextStyle(
                        color: isFollowing ? AppConstant.PRIMARY_COLOR : Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),

            // Like Count (Top Left)
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.favorite, color: Colors.white, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      '${post.likeCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // User Info (Bottom)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.8),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Username
                    GestureDetector(
                      onTap: () {
                        final authService = Provider.of<AuthService>(context, listen: false);
                        final currentUserId = authService.currentUser?.id;
                        if (post.user.id == currentUserId) {
                          // Navigate to own profile
                          // You might want to add navigation to own profile here
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => UserProfilePage(user: post.user),
                            ),
                          );
                        }
                      },
                      child: Text(
                        post.user.username,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: AppConstant.FONT_CAPTION,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Post Description
                    if (post.description.isNotEmpty)
                      Text(
                        post.description,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class UserSearchTile extends StatelessWidget {
  const UserSearchTile({
    super.key,
    required this.user,
  });

  final User user;

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final isFollowing = authService.isFollowing(user.id);

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstant.PADDING_MEDIUM,
        vertical: AppConstant.PADDING_SMALL,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: user.avatarImage,
          radius: 25,
        ),
        title: Text(user.username, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.bio, 
              maxLines: 1, 
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppConstant.TEXT_SECONDARY),
            ),
            Text('${user.followerIds.length} followers', 
              style: const TextStyle(fontSize: 12, color: AppConstant.TEXT_SECONDARY),
            ),
          ],
        ),
        trailing: SizedBox(
          width: 100,
          child: ElevatedButton(
            onPressed: () {
              authService.toggleFollow(user.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isFollowing
                  ? Colors.grey.shade300
                  : AppConstant.PRIMARY_COLOR,
              foregroundColor: isFollowing ? Colors.black : Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS),
              ),
            ),
            child: Text(
              isFollowing ? 'Following' : 'Follow',
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => UserProfilePage(user: user),
            ),
          );
        },
      ),
    );
  }
}