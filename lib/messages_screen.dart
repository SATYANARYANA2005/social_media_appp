import 'package:flutter/material.dart';
import '../app_constant.dart';
import '../data_models.dart';
import '../dummy_data.dart';
import 'chat_screen.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.add_comment_outlined, color: Theme.of(context).iconTheme.color),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Start a new chat! (Feature coming soon)')),
              );
            },
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: DummyData.users.length,
        itemBuilder: (context, index) {
          final User user = DummyData.users[index];
          if (user.id == DummyData.currentUser.id) return const SizedBox.shrink(); 
          return ListTile(
            leading: CircleAvatar(
              backgroundImage: user.avatarImage,
              radius: 28,
            ),
            title: Text(user.username, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(index % 2 == 0 ? 'Hey, how are you?' : 'See you later!', maxLines: 1),
            trailing: index % 3 != 0
                ? null
                : Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: AppConstant.PRIMARY_COLOR,
                      shape: BoxShape.circle,
                    ),
                    child: const Text('2', style: TextStyle(color: Colors.white, fontSize: 12)),
                  ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatScreen(chatPartner: user),
                ),
              );
            },
          );
        },
      ),
    );
  }
}