import 'package:flutter/material.dart';
import '../../core/models/conversation.dart';
import '../../core/services/api_service.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'chat_page.dart';

class ChatListPage extends StatefulWidget {
  const ChatListPage({super.key});

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  List<Conversation> _conversations = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    final auth = AuthService.instance;
    if (!auth.isLoggedIn) {
      setState(() {
        _error = 'লগইন করুন';
        _isLoading = false;
      });
      return;
    }

    try {
      final data = await ApiService.getUserConversations(auth.userId!);
      setState(() {
        _conversations = data.map((json) => Conversation.fromJson(json)).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'চ্যাট লোড করতে সমস্যা হয়েছে';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text('মেসেজ', style: AppTextStyles.appBarTitle),
        elevation: 0,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.textHint),
            const SizedBox(height: 16),
            Text(_error!, style: AppTextStyles.bodyMedium),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                  _error = null;
                });
                _loadConversations();
              },
              child: const Text('আবার চেষ্টা করুন'),
            ),
          ],
        ),
      );
    }

    if (_conversations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 80, color: AppColors.border),
            const SizedBox(height: 16),
            Text(
              'কোনো মেসেজ নেই',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            Text(
              'বিজ্ঞাপনে মেসেজ পাঠান',
              style: AppTextStyles.bodySmall,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadConversations,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _conversations.length,
        separatorBuilder: (_, __) => Divider(height: 1, color: AppColors.border),
        itemBuilder: (context, index) => _buildConversationTile(_conversations[index]),
      ),
    );
  }

  Widget _buildConversationTile(Conversation conversation) {
    final currentUserId = AuthService.instance.userId ?? '';
    final isOwner = conversation.ad?.userId == currentUserId;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 56,
          height: 56,
          child: conversation.ad?.firstImage.isNotEmpty == true
              ? Image.network(
                  conversation.ad!.firstImage,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.border,
                    child: Icon(Icons.home, color: AppColors.textHint),
                  ),
                )
              : Container(
                  color: AppColors.border,
                  child: Icon(Icons.home, color: AppColors.textHint),
                ),
        ),
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              conversation.ad?.title ?? 'বিজ্ঞাপন',
              style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            conversation.timeAgo,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textHint,
              fontSize: 11,
            ),
          ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          if (conversation.lastMessage != null)
            Text(
              conversation.lastMessage!.text,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: isOwner ? AppColors.primary.withValues(alpha: 0.1) : Colors.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              isOwner ? 'আপনার বিজ্ঞাপন' : 'আপনি আগ্রহী',
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: 10,
                color: isOwner ? AppColors.primary : Colors.green,
              ),
            ),
          ),
        ],
      ),
      onTap: () => _openChat(conversation),
    );
  }

  void _openChat(Conversation conversation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatPage(conversation: conversation),
      ),
    ).then((_) => _loadConversations());
  }
}
