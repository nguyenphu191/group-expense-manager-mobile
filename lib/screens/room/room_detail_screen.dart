import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../../providers/room_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/auth_provider.dart';
import 'add_member_screen.dart';
import 'transaction_list_screen.dart';
import 'statistics_screen.dart';

class RoomDetailScreen extends StatefulWidget {
  final String roomId;

  const RoomDetailScreen({super.key, required this.roomId});

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<RoomProvider>(context, listen: false).loadRoom(widget.roomId);
      Provider.of<TransactionProvider>(context, listen: false)
          .loadTransactions(widget.roomId);
      
      // Connect to socket
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final socketService = authProvider.socketService;
      if (socketService.isConnected) {
        socketService.joinRoom(widget.roomId);
      }
    });
  }

  @override
  void dispose() {
    final socketService =
        Provider.of<AuthProvider>(context, listen: false).socketService;
    socketService.leaveRoom(widget.roomId);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<RoomProvider>(
        builder: (context, roomProvider, _) {
          final room = roomProvider.currentRoom;
          
          if (roomProvider.isLoading && room == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (room == null) {
            return const Center(child: Text('Không tìm thấy phòng'));
          }

          return DefaultTabController(
            length: 3,
            child: Column(
              children: [
                AppBar(
                  title: Text(room.name),
                  bottom: const TabBar(
                    tabs: [
                      Tab(text: 'Thu chi', icon: Icon(Icons.list)),
                      Tab(text: 'Thành viên', icon: Icon(Icons.people)),
                      Tab(text: 'Thống kê', icon: Icon(Icons.bar_chart)),
                    ],
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.person_add),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddMemberScreen(roomId: widget.roomId),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      TransactionListScreen(roomId: widget.roomId),
                      _buildMembersTab(context, room),
                      StatisticsScreen(roomId: widget.roomId),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMembersTab(BuildContext context, room) {
    return Consumer<RoomProvider>(
      builder: (context, roomProvider, _) {
        final currentUser = Provider.of<AuthProvider>(context).user;
        
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: room.members.length,
          itemBuilder: (context, index) {
            final member = room.members[index];
            final user = member.user;
            final isCurrentUser = currentUser?.id == member.userId;
            final isCreator = room.createdBy == member.userId;

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Color(int.parse(member.color.replaceFirst('#', '0xFF'))),
                  child: Text(
                    user?.username[0].toUpperCase() ?? '?',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(user?.username ?? 'Unknown'),
                subtitle: Text(user?.email ?? ''),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isCreator)
                      const Chip(
                        label: Text('Chủ phòng'),
                        labelStyle: TextStyle(fontSize: 10),
                      ),
                    if (isCurrentUser)
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          _showColorPicker(context, roomProvider, widget.roomId, member.userId, member.color);
                        },
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showColorPicker(BuildContext context, RoomProvider roomProvider, String roomId, String userId, String currentColor) {
    Color selectedColor = Color(int.parse(currentColor.replaceFirst('#', '0xFF')));
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Chọn màu mới'),
          content: SingleChildScrollView(
            child: BlockPicker(
              pickerColor: selectedColor,
              onColorChanged: (color) {
                setState(() {
                  selectedColor = color;
                });
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () async {
                final colorHex = '#${selectedColor.value.toRadixString(16).substring(2)}';
                final success = await roomProvider.updateMemberColor(roomId, userId, colorHex);
                if (mounted) {
                  Navigator.pop(context);
                  if (!success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(roomProvider.error ?? 'Cập nhật màu thất bại')),
                    );
                  }
                }
              },
              child: const Text('Cập nhật'),
            ),
          ],
        ),
      ),
    );
  }
}

