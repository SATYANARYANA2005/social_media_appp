import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../dummy_data.dart';
import '../app_constant.dart';

class StoryBar extends StatelessWidget {
  const StoryBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppConstant.PADDING_MEDIUM),
        itemCount: DummyData.stories.length,
        itemBuilder: (context, index) {
          final story = DummyData.stories[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppConstant.PADDING_SMALL / 2),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: story.isViewed ? null : AppConstant.HERO_GRADIENT,
                    border: story.isViewed ? Border.all(color: Colors.grey.shade300, width: 2) : null,
                  ),
                  child: CircleAvatar(
                    radius: 32,
                    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                    child: CircleAvatar(
                      radius: 29,
                      backgroundImage: story.user.avatarImage,
                    ),
                  ),
                ),
                const SizedBox(height: AppConstant.PADDING_SMALL),
                SizedBox(
                  width: 70,
                  child: Text(
                    story.user.username,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(fontSize: AppConstant.FONT_CAPTION),
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}