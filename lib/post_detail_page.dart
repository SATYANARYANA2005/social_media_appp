import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../app_constant.dart';
import '../auth_service.dart';
import '../data_models.dart';
import '../post_service.dart';
import '../post_card.dart';
import 'user_profile_page.dart';

class PostDetailPage extends StatefulWidget {
  final String postId;
  final Post? initialPost;
  const PostDetailPage({super.key, required this.postId, this.initialPost});

  @override
  State<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends State<PostDetailPage> {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final postService = Provider.of<PostService>(context, listen: false);
      final post = postService.getPostById(widget.postId);
      if (post == null && widget.initialPost != null) {
        await postService.adoptPost(widget.initialPost!);
      }
    });
  }

  Future<void> _postComment() async {
    if (_commentController.text.trim().isEmpty) return;

    final postService = Provider.of<PostService>(context, listen: false);
    final authService = Provider.of<AuthService>(context, listen: false);
    final currentUser = authService.currentUser;
    
    if (currentUser == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("You need to be logged in to comment.")),
        );
      }
      return;
    }
    
    await postService.addComment(widget.postId, _commentController.text.trim(), currentUser);

    _commentController.clear();
    _commentFocusNode.unfocus();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }
  
  void _navigateToUserProfile(BuildContext context, String userId) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.getUserById(userId);
    if (user != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => UserProfilePage(user: user)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post'),
      ),
      body: Consumer<PostService>(
        builder: (context, postService, child) {
          final post = postService.getPostById(widget.postId);

          if (post == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(child: PostCard(post: post)),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(AppConstant.PADDING_MEDIUM),
                        child: Text(
                          'Comments (${post.comments.length})',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    if (post.comments.isEmpty)
                      const SliverFillRemaining(
                        child: Center(
                          child: Text(
                            'Be the first to comment!',
                            style: TextStyle(color: AppConstant.TEXT_SECONDARY),
                          ),
                        ),
                      )
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final comment = post.comments.reversed.toList()[index];
                            return ListTile(
                              leading: GestureDetector(
                                onTap: () => _navigateToUserProfile(context, comment.userId),
                                child: CircleAvatar(
                                  backgroundImage: NetworkImage(comment.avatarUrl),
                                ),
                              ),
                              title: RichText(
                                text: TextSpan(
                                  style: Theme.of(context).textTheme.bodyMedium,
                                  children: [
                                    TextSpan(
                                      text: '${comment.username} ',
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    TextSpan(text: comment.text),
                                  ],
                                ),
                              ),
                              subtitle: Text(
                                timeago.format(comment.createdAt),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            );
                          },
                          childCount: post.comments.length,
                        ),
                      ),
                  ],
                ),
              ),
              _buildCommentInput(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCommentInput() {
    return Container(
      padding: const EdgeInsets.all(AppConstant.PADDING_MEDIUM),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _commentController,
                focusNode: _commentFocusNode,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Add a comment...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_FULL),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.background,
                  contentPadding: const EdgeInsets.symmetric(horizontal: AppConstant.PADDING_MEDIUM),
                ),
              ),
            ),
            const SizedBox(width: AppConstant.PADDING_SMALL),
            IconButton(
              onPressed: _postComment,
              icon: const Icon(Icons.send_rounded, color: AppConstant.PRIMARY_COLOR),
            ),
          ],
        ),
      ),
    );
  }
}