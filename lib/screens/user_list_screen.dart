import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quick_meet/screens/video_call_screen.dart';
import '../providers/user_provider.dart';
import '../providers/auth_provider.dart';
import '../constants/strings.dart';
import '../constants/colors.dart';
import '../models/user_model.dart';
import '../widgets/user_avatar.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  _UserListScreenState createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(context, listen: false).loadUsers();
    });
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            AppStrings.logoutTitle,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontFamily: 'Inter',
            ),
          ),
          content: const Text(
            AppStrings.logoutMessage,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontFamily: 'Inter',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                AppStrings.cancel,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontFamily: 'Inter',
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                final authProvider = Provider.of<AuthProvider>(context, listen: false);
                await authProvider.logout();
                if (mounted) {
                  Navigator.pushReplacementNamed(context, '/login');
                }
              },
              child: const Text(
                AppStrings.confirm,
                style: TextStyle(
                  color: AppColors.error,
                  fontFamily: 'Inter',
                ),
              ),
            ),
          ],
        );
      },
    );
  }
  void _startVideoCall(User user) {
    // Generate a shared channel name (could be based on both user IDs)
    Navigator.pushNamed(
      context,
      VideoCallScreen.routeName,
      arguments: user, // Make sure both users use same logic for channel name
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.users),
        backgroundColor: AppColors.surface,
        actions: [
          if (userProvider.isOffline)
            const Icon(
              Icons.wifi_off,
              color: AppColors.warning,
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _showLogoutDialog,
          ),
        ],
      ),
      body: userProvider.isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      )
          : userProvider.users.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.people_outline,
              size: 80,
              color: AppColors.textDisabled,
            ),
            const SizedBox(height: 16),
            const Text(
              AppStrings.noUsers,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 16),
            if (userProvider.error.isNotEmpty)
              Text(
                userProvider.error,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.error,
                  fontFamily: 'Inter',
                ),
              ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: userProvider.loadUsers,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.black,
              ),
              child: const Text(AppStrings.tryAgain),
            ),
          ],
        ),
      )
          : Column(
        children: [
          if (userProvider.error.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.wifi_off,
                    color: AppColors.warning,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      userProvider.error,
                      style: const TextStyle(
                        color: AppColors.warning,
                        fontSize: 12,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    onPressed: userProvider.clearError,
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: userProvider.users.length,
              itemBuilder: (context, index) {
                final user = userProvider.users[index];
                return Card(
                  color: AppColors.card,
                  child: ListTile(
                    leading: UserAvatar(
                      imageUrl: user.avatar,
                      isOnline: user.isOnline,
                    ),
                    title: Text(
                      user.name,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Inter',
                      ),
                    ),
                    subtitle: Text(
                      user.isOnline
                          ? AppStrings.online
                          : '${AppStrings.offline} • Last seen ${_formatLastSeen(user.lastSeen)}',
                      style: TextStyle(
                        color: user.isOnline
                            ? AppColors.online
                            : AppColors.textSecondary,
                        fontFamily: 'Inter',
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.video_call,
                        color: AppColors.primary,
                      ),
                      onPressed: () => _startVideoCall(user),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _formatLastSeen(DateTime lastSeen) {
    final now = DateTime.now();
    final difference = now.difference(lastSeen);

    if (difference.inMinutes < 1) return 'just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    return '${difference.inDays}d ago';
  }
}