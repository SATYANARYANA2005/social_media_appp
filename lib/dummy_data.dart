import 'data_models.dart';

class DummyData {
  // Free avatar images from Picsum (no API key required)
  static final List<String> avatarUrls = [
    'https://picsum.photos/150/150?random=1',
    'https://picsum.photos/150/150?random=2',
    'https://picsum.photos/150/150?random=3',
    'https://picsum.photos/150/150?random=4',
    'https://picsum.photos/150/150?random=5',
    'https://picsum.photos/150/150?random=6',
    'https://picsum.photos/150/150?random=7',
    'https://picsum.photos/150/150?random=8',
    'https://picsum.photos/150/150?random=9',
    'https://picsum.photos/150/150?random=10',
  ];

  // Free story images from Picsum
  static final List<String> storyImageUrls = [
    'https://picsum.photos/400/700?random=11',
    'https://picsum.photos/400/700?random=12',
    'https://picsum.photos/400/700?random=13',
    'https://picsum.photos/400/700?random=14',
    'https://picsum.photos/400/700?random=15',
    'https://picsum.photos/400/700?random=16',
    'https://picsum.photos/400/700?random=17',
    'https://picsum.photos/400/700?random=18',
    'https://picsum.photos/400/700?random=19',
    'https://picsum.photos/400/700?random=20',
  ];

  // Free post images from Picsum
  static final List<String> postImageUrls = [
    'https://picsum.photos/600/600?random=21',
    'https://picsum.photos/600/600?random=22',
    'https://picsum.photos/600/600?random=23',
    'https://picsum.photos/600/600?random=24',
    'https://picsum.photos/600/600?random=25',
    'https://picsum.photos/600/600?random=26',
    'https://picsum.photos/600/600?random=27',
    'https://picsum.photos/600/600?random=28',
    'https://picsum.photos/600/600?random=29',
    'https://picsum.photos/600/600?random=30',
    'https://picsum.photos/600/600?random=31',
    'https://picsum.photos/600/600?random=32',
    'https://picsum.photos/600/600?random=33',
    'https://picsum.photos/600/600?random=34',
    'https://picsum.photos/600/600?random=35',
  ];

  static final List<User> users = List.generate(
    20,
    (index) => User(
      id: 'user_$index',
      username: _usernames[index % _usernames.length],
      email: 'user${index + 1}@example.com',
      avatarUrl: avatarUrls[index % avatarUrls.length],
      bio: _bios[index % _bios.length],
      followerIds: _generateFollowerIds(index),
      followingIds: _generateFollowingIds(index),
    ),
  );

  static final User currentUser = users[0];

  static final List<Story> stories = List.generate(
    10,
    (index) => Story(
      id: 'story_$index',
      user: users[index],
      imageUrl: storyImageUrls[index % storyImageUrls.length],
      isViewed: index > 2,
    ),
  );

  static final List<Post> posts = List.generate(
    15,
    (index) => Post(
      id: 'post_$index',
      user: users[index % users.length],
      imageUrl: postImageUrls[index % postImageUrls.length],
      description: _postDescriptions[index % _postDescriptions.length],
      likeCount: 50 + (index * 15),
      commentCount: 5 + index,
      isLiked: index % 3 == 0,
      isBookmarked: index % 4 == 0,
      createdAt: DateTime.now().subtract(Duration(hours: index * 2)),
    ),
  );

  // Helper methods
  static List<String> _generateFollowerIds(int index) {
    return List.generate((index % 5) + 1, (i) => 'user_${(i + index + 1) % 20}');
  }

  static List<String> _generateFollowingIds(int index) {
    return List.generate((index % 3) + 1, (i) => 'user_${(i + index + 2) % 20}');
  }

  // Realistic usernames
  static final List<String> _usernames = [
    'alex_johnson',
    'sarah_m',
    'mike_tech',
    'emma_writer',
    'david_design',
    'lisa_photo',
    'ryan_sports',
    'mia_music',
    'chris_travel',
    'jessica_art',
    'kevin_code',
    'olivia_books',
    'daniel_food',
    'sophia_fashion',
    'james_gaming',
    'isabella_nature',
    'robert_tech',
    'ava_creative',
    'thomas_business',
    'chloe_fitness',
  ];

  // Realistic bios
  static final List<String> _bios = [
    'Digital creator 🎨 | Love coding and design',
    'Photography enthusiast 📸 | Travel lover',
    'Software developer 💻 | Coffee addict',
    'Book worm 📚 | Dreamer and doer',
    'Fitness fanatic 💪 | Healthy lifestyle',
    'Music producer 🎵 | Sound designer',
    'Food blogger 🍕 | Recipe creator',
    'Adventure seeker 🌍 | Mountain climber',
    'Art director 🎭 | Creative mind',
    'Nature lover 🌿 | Environmentalist',
    'Tech geek 🤖 | Gadget collector',
    'Fashion influencer 👗 | Style curator',
    'Gaming streamer 🎮 | Esports enthusiast',
    'Yoga instructor 🧘 | Mindfulness coach',
    'Startup founder 🚀 | Business strategist',
    'Student 📖 | Learning every day',
    'Digital nomad 💼 | Remote worker',
    'Animal lover 🐾 | Pet parent',
    'Film maker 🎬 | Story teller',
    'Fitness coach 🏋️ | Personal trainer',
  ];

  // Realistic post descriptions
  static final List<String> _postDescriptions = [
    'Beautiful day for coding! 💻 #programming #developer',
    'Just launched my new project! So excited to share it with everyone 🚀',
    'Morning coffee and code ☕️ Perfect combination!',
    'Exploring new technologies today. Learning never stops!',
    'Team collaboration at its best! Great work everyone 👏',
    'Sunset views and productive coding sessions 🌅',
    'Just completed a challenging feature! Feeling accomplished 💪',
    'Working on some exciting new updates. Stay tuned!',
    'Code review session with the team. Always learning something new!',
    'Weekend project coming along nicely. Passion drives progress!',
    'Debugging like a pro 🐛 Fixed that tricky issue!',
    'New design system implemented. Love how clean it looks!',
    'Pair programming session today. Two minds are better than one!',
    'Refactoring old code. Making things better one line at a time!',
    'Deployed to production! Always a nerve-wracking moment ⚡️',
  ];
}