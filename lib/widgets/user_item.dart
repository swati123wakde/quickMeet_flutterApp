import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:quick_meet/providers/user_provider.dart';

import '../models/user_model.dart';

class UserItem extends StatelessWidget {
  final User user;

  UserItem({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: CachedNetworkImageProvider(user.avatar),
      ),
      title: Text(
        user.name,
        style: TextStyle(color: Colors.white),
      ),
      subtitle: Text(
        user.email,
        style: TextStyle(color: Colors.grey),
      ),
      onTap: () {
        // Navigate to Video Call Screen with the user
        Navigator.pushNamed(context, '/video_call', arguments: user);
      },
    );
  }
}