import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../api_service.dart';
import '../auth_service.dart';
import '../post_service.dart';
import '../data_models.dart';
import '../post_card.dart';
import '../story_bar.dart';
import '../app_constant.dart';
import 'messages_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final List<Post> _feedPosts = [];
  final ScrollController _scrollController = ScrollController();
  final ApiService _apiService = ApiService();
  bool _isLoadingMore = false;
  int _currentPage = 1;
  bool _initialLoad = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchInitialPosts());
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchInitialPosts() async {
    if (!mounted) return;
    setState(() => _initialLoad = true);
    final postService = Provider.of<PostService>(context, listen: false);
    await postService.init();
    final apiPosts = await _apiService.fetchPosts(page: _currentPage);
    
    if (!mounted) return;
    setState(() {
      _feedPosts.clear();
      final localPosts = postService.allPosts;
      _feedPosts.addAll(localPosts);
      _feedPosts.addAll(apiPosts);

      final uniquePosts = <String, Post>{};
      for (var post in _feedPosts) {
        uniquePosts[post.id] = post;
      }
      _feedPosts.clear();
      _feedPosts.addAll(uniquePosts.values);
      
      _feedPosts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _initialLoad = false;
    });
  }

  Future<void> _fetchMorePosts() async {
    if (_isLoadingMore) return;
    if (!mounted) return;
    setState(() => _isLoadingMore = true);
    
    _currentPage++;
    final newPosts = await _apiService.fetchPosts(page: _currentPage);
    
    if (!mounted) return;
    setState(() {
      _feedPosts.addAll(newPosts);
      _isLoadingMore = false;
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent * 0.95 && !_isLoadingMore) {
      _fetchMorePosts();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundImage: user != null ? user.avatarImage : null,
            child: user == null ? const Icon(Icons.person) : null,
          ),
        ),
        title: Text(
          AppConstant.APP_NAME,
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: AppConstant.FONT_TITLE, color: Theme.of(context).textTheme.titleLarge?.color),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.message_outlined, color: Theme.of(context).iconTheme.color),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MessagesScreen()),
              );
            },
          ),
        ],
      ),
      body: _initialLoad
          ? const Center(child: CircularProgressIndicator())
          : Consumer<PostService>(
              builder: (context, postService, child) {
                final allLocalPosts = postService.allPosts;
                final currentFeedIds = _feedPosts.map((p) => p.id).toSet();
                final newLocalPosts = allLocalPosts.where((p) => !currentFeedIds.contains(p.id)).toList();
                
                if (newLocalPosts.isNotEmpty) {
                    _feedPosts.insertAll(0, newLocalPosts);
                }

                return ListView.builder(
                  controller: _scrollController,
                  itemCount: _feedPosts.length + 2,
                  itemBuilder: (context, index) {
                    if (index == 0) return const StoryBar();

                    if (index == _feedPosts.length + 1) {
                      return _isLoadingMore
                          ? const Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          : const SizedBox.shrink();
                    }

                    final postIndex = index - 1;
                    final postFromFeed = _feedPosts[postIndex];
                    
                    final postFromService = postService.getPostById(postFromFeed.id);
                    final finalPost = postFromService ?? postFromFeed;

                    return PostCard(post: finalPost)
                        .animate()
                        .fadeIn(duration: 500.ms, delay: (100 * (postIndex % 10)).ms)
                        .slideY(begin: 0.2, curve: Curves.easeOut);
                  },
                );
              },
            ),
    );
  }
}