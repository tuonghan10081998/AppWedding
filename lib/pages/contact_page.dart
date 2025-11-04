import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_contacts/flutter_contacts.dart' as fc;
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'global.dart';
import '../models/contact_model.dart';

class SelectableContact {
  final fc.Contact contact;
  bool isSelected;

  SelectableContact({required this.contact, this.isSelected = true});
}

class ContactsPage extends StatefulWidget {
  @override
  _ContactsPageState createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  List<SelectableContact> _contacts = [];
  bool _loading = false;
  String _userID = globalUserId ?? '';
  // Dropdown
  String? _selectedProject;
  String? _selectedGender;
  dynamic _ListAllProject;
  dynamic _ListAllGender;
  List<String> _projectOptions = [];
  List<String> _genderOptions = [];
  bool _isSelectAll = true;
  // ✅ Toggle tất cả checkbox
  void _toggleSelectAll(bool? value) {
    setState(() {
      _isSelectAll = value ?? false;
      for (var c in _contacts) {
        c.isSelected = _isSelectAll;
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _loadContacts();
    _loadGuestGroup();
    _loadProjects(); // <-- gọi API khi mở trang
  }

  // Lấy danh sách dự án
  Future<void> _loadProjects() async {
    try {
      if (_userID.isEmpty) Navigator.pushReplacementNamed(context, '/');
      final response = await http.get(
        Uri.parse('https://api2.azworkbase.com/api/Project/user/$_userID'),
      );
      if (response.statusCode == 200) {
        _ListAllProject = json.decode(response.body) as List;
        setState(() {
          // Giả sử mỗi phần tử có thuộc tính "name"
          _projectOptions = List<String>.from(
            _ListAllProject.map((e) => e['projectName'].toString()).toList(),
          );
        });
      } else {
        debugPrint('Lỗi khi tải filter options: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Lỗi API: $e');
    }
  }
  // Lấy danh sách nhóm khách
  Future<void> _loadGuestGroup() async {
    try {
      final url = Uri.parse(
        'https://api2.azworkbase.com/api/GroupInfo/ParentGroup',
      );
      final res = await http.get(url);

      if (res.statusCode == 200) {
        _ListAllGender = jsonDecode(res.body);
        setState(() {
          // Lấy danh sách title làm ví dụ
          _genderOptions = List<String>.from(
            _ListAllGender.map((x) => x['parentName']),
          );
        });
      }
    } catch (e) {
      print("Lỗi load category: $e");
    }
  }
  // Lấy danh sách danh bạ
  Future<void> _loadContacts() async {
    setState(() => _loading = true);

    final status = await Permission.contacts.request();
    if (!status.isGranted) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cần quyền truy cập danh bạ')),
      );
      return;
    }

    try {
      if (await fc.FlutterContacts.requestPermission()) {
        final contacts = await fc.FlutterContacts.getContacts(
          withProperties: true,
          withPhoto: false,
        );
        setState(() {
          _contacts = contacts
              .map((c) => SelectableContact(contact: c))
              .toList();
         
        });
      }
    } catch (e) {
      print('Lỗi khi đọc danh bạ: $e');
    } finally {
      setState(() => _loading = false);
    }
  }
  // Gửi danh bạ đã chọn lên API
  Future<void> _sendContactsToApi() async {
    try {
      final found = _ListAllGender.firstWhere(
        (x) => x['parentName'] == _selectedGender,
        orElse: () => {},
      );

      int? _selectValueGender = found.isNotEmpty
          ? found['parentID'] as int?
          : null;

      final foundProject = _ListAllProject.firstWhere(
        (x) => x['projectName'] == _selectedProject,
        orElse: () => {},
      );
      String _selectValueProject = foundProject.isNotEmpty
          ? foundProject['projectID'] as String
          : '';

      if (_selectValueGender == null || _selectValueProject.isEmpty) {
        //   ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(
        //     content: const Text(
        //       'Vui lòng chọn Dự án và Khách trước khi đẩy dữ liệu!',
        //       style: TextStyle(color: Colors.white, fontSize: 16,fontWeight: FontWeight.bold),
        //     ),
        //     backgroundColor: Colors.red, // ✅ Màu nền
        //     //behavior: SnackBarBehavior.floating, // ✅ Cho nổi lên thay vì dính đáy
        //     //margin: const EdgeInsets.all(10), // ✅ Thêm khoảng cách viền
        //     shape: RoundedRectangleBorder(
        //       borderRadius: BorderRadius.circular(5), // ✅ Bo tròn góc
        //     ),
        //     duration: const Duration(seconds: 2), // ✅ Thời gian hiển thị
        //   ),
        // );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Vui lòng chọn Dự án và Khách trước khi đẩy dữ liệu!',
            ),
          ),
        );
        return;
      }

      List<ContactModel> mappedContacts = _contacts
          .where((c) => c.isSelected)
          .map((c) {
            // lấy tên
            String name = c.contact.displayName;
            // lấy số điện thoại đầu tiên (nếu có)
            String phone = c.contact.phones.isNotEmpty
                ? c.contact.phones.first.number
                : '';

            // tạo object ContactModel
            return ContactModel(
              name: name,
              phone: phone,
              mail: '',
              gender: '', // nếu bạn không có thông tin này trong danh bạ
              tableID: '',
              tableName: '',
              seatID: '',
              seatName: '',
              isConfirm: 0,
              partnerCount: 0,
              message: '',
              groupName: '1',
              groupParentID: _selectValueGender,
              sort: 0,
              groupID: 0,
              projectID: _selectValueProject,
              userID: _userID,
              guestID: _userID,
            );
          })
          .toList();

      if (mappedContacts.length == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Vui lòng chọn ít nhất một liên hệ để đẩy dữ liệu!'),
          ),
        );
        return;
      }
      final jsonBody = jsonEncode(
        mappedContacts.map((c) => c.toJson()).toList(),
      );
      print("Danh sách: $jsonBody");
      final url = Uri.parse(
        'https://api2.azworkbase.com/api/Guest/Phone',
      ); // API mẫu
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonBody,
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Đẩy dữ liệu thành công!')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Thất bại: ${response.statusCode}')),
        );
      }
    } catch (e) {
      print('Lỗi khi gửi API: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi khi gửi: $e')));
    }
  }
  
  Future<void> _confirmPushData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thông báo'),
        content: const Text('Xác nhận đẩy dữ liệu lên hệ thống!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white, // màu chữ
            ),
            child: const Text('Đồng ý'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      _sendContactsToApi();
    }
  }

  Future<void> _confirmLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white, // màu chữ
            ),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      // Xóa thông tin đăng nhập (nếu bạn có lưu trong SharedPreferences)
      // final prefs = await SharedPreferences.getInstance();
      // await prefs.clear();

      // Quay lại màn hình đăng nhập
      Navigator.pushReplacementNamed(context, '/');
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Danh bạ',
          style: TextStyle(
            fontSize: 18, // 👈 chỉnh kích thước chữ
            fontWeight: FontWeight.bold, // 👈 (tuỳ chọn) làm đậm
          ),
        ),
        actions: [
          // Nút đẩy danh bạ
          TextButton.icon(
            icon: const Icon(Icons.cloud_upload, color: Colors.blue),
            label: const Text(
              'Đẩy dữ liệu',
              style: TextStyle(color: Colors.black),
            ),
            onPressed: _confirmPushData,
          ),

          // Nút đăng xuất
          TextButton.icon(
            icon: const Icon(Icons.logout, color: Colors.red),
            label: const Text(
              'Đăng xuất',
              style: TextStyle(color: Colors.black),
            ),
            onPressed: _confirmLogout,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                // ComboBox 1
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Dự án',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 2,
                        horizontal: 6,
                      ), // 👈 giảm padding trong
                    ),
                    value: _selectedProject,
                    items: _projectOptions
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedProject = value;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 10),
                // ComboBox 2
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Khách',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 2,
                        horizontal: 6,
                      ),
                    ),
                    value: _selectedGender,
                    items: _genderOptions
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedGender = value;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
          // ✅ Hàng checkbox chọn tất cả
          Padding(
            padding: const EdgeInsets.all(0),
            child: CheckboxListTile(
              title: const Text("Chọn tất cả"),
              value: _isSelectAll,
              onChanged: _toggleSelectAll,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: Colors.blueAccent,
              visualDensity: const VisualDensity(vertical: -4),
            ),
          ),
          // 🔹 Line mờ ngăn cách
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            child: const Divider(
              color: Colors.grey, // màu line
              thickness: 0.8, // độ dày
              height: 1,
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _contacts.length,
                    itemBuilder: (_, i) {
                      final c = _contacts[i];
                      final name = c.contact.displayName;
                      final phone = c.contact.phones.isNotEmpty
                          ? c.contact.phones.first.number
                          : '';
                      return CheckboxListTile(
                        controlAffinity: ListTileControlAffinity
                            .leading, // ✅ checkbox bên trái
                        visualDensity: const VisualDensity(vertical: -4),
                        activeColor: Colors.blueAccent, // 🎨 màu khi check
                        title: Text(name.isNotEmpty ? name : '(No name)'),
                        subtitle: Text(phone),
                        value: c.isSelected,
                        onChanged: (value) {
                          setState(() {
                            c.isSelected = value ?? false;
                          });
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loadContacts,
        child: Icon(Icons.refresh),
      ),
    );
  }
}
