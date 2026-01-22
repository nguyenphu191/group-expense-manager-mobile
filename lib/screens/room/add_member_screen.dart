import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:provider/provider.dart';
import '../../providers/room_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../utils/validators.dart';
import '../../utils/constants.dart';

class AddMemberScreen extends StatefulWidget {
  final String roomId;

  const AddMemberScreen({super.key, required this.roomId});

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _emailController = TextEditingController();
  int _searchType = 0; // 0: code, 1: email
  Color? _selectedColor;
  dynamic _foundUser;

  @override
  void dispose() {
    _codeController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _searchUser() async {
    if (_formKey.currentState!.validate()) {
      try {
        final user = _searchType == 0
            ? await ApiService.getUserByCode(_codeController.text.trim())
            : await ApiService.getUserByEmail(_emailController.text.trim());

        setState(() {
          _foundUser = user;
          _selectedColor = null;
        });

        // Get available colors
        final roomProvider = Provider.of<RoomProvider>(context, listen: false);
        await roomProvider.loadRoom(widget.roomId);
        final room = roomProvider.currentRoom;
        if (room != null) {
          final usedColors = room.members.map((m) => m.color).toList();
          final availableColors = AppConstants.defaultColors
              .where((color) => !usedColors.contains(color))
              .toList();
          if (availableColors.isNotEmpty) {
            setState(() {
              _selectedColor = Color(
                  int.parse(availableColors[0].replaceFirst('#', '0xFF')));
            });
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Không tìm thấy người dùng: $e')),
          );
        }
      }
    }
  }

  Future<void> _addMember() async {
    if (_selectedColor == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn màu')),
      );
      return;
    }

    final roomProvider = Provider.of<RoomProvider>(context, listen: false);
    final colorHex = '#${_selectedColor!.value.toRadixString(16).substring(2)}';
    
    final success = await roomProvider.addMember(
      widget.roomId,
      _foundUser.id,
      colorHex,
    );

    if (success && mounted) {
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(roomProvider.error ?? 'Thêm thành viên thất bại')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomProvider = Provider.of<RoomProvider>(context);
    final room = roomProvider.currentRoom;
    final usedColors = room?.members.map((m) => m.color).toList() ?? [];
    final availableColors = AppConstants.defaultColors
        .where((color) => !usedColors.contains(color))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Thêm thành viên')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('Mã người dùng')),
                  ButtonSegment(value: 1, label: Text('Email')),
                ],
                selected: {_searchType},
                onSelectionChanged: (Set<int> newSelection) {
                  setState(() {
                    _searchType = newSelection.first;
                    _foundUser = null;
                    _selectedColor = null;
                  });
                },
              ),
              const SizedBox(height: 24),
              if (_searchType == 0)
                TextFormField(
                  controller: _codeController,
                  decoration: const InputDecoration(
                    labelText: 'Mã người dùng',
                    prefixIcon: Icon(Icons.qr_code),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) =>
                      Validators.validateRequired(value, 'mã người dùng'),
                )
              else
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                  validator: Validators.validateEmail,
                ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _searchUser,
                child: const Text('Tìm kiếm'),
              ),
              if (_foundUser != null) ...[
                const SizedBox(height: 32),
                Card(
                  child: ListTile(
                    title: Text(_foundUser.username),
                    subtitle: Text(_foundUser.email),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Chọn màu cho thành viên:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: availableColors.map((colorHex) {
                    final color = Color(int.parse(colorHex.replaceFirst('#', '0xFF')));
                    final isSelected = _selectedColor == color;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedColor = color;
                        });
                      },
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? Colors.black : Colors.grey,
                            width: isSelected ? 3 : 1,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(Icons.check, color: Colors.white)
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _addMember,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Thêm thành viên'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
