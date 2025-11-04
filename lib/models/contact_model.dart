class ContactModel {
  final String name;
  final String phone;

  final String? mail;
  final String? gender;
  final String? tableID;
  final String? tableName;
  final String? seatID;
  final String? seatName;
  final int? isConfirm;
  final int? partnerCount;
  final String? message;
  final String? groupName;
  final int? groupParentID;
  final int? sort;
  final int? groupID;
  final String? projectID;
  final String? userID;
  final String? guestID;

  ContactModel({
    required this.name,
    required this.phone,
    this.mail,
    this.gender,
    this.tableID,
    this.tableName,
    this.seatID,
    this.seatName,
    this.isConfirm,
    this.partnerCount,
    this.message,
    this.groupName,
    this.groupParentID,
    this.sort,
    this.groupID,
    this.projectID,
    this.userID,
    this.guestID,
  });

  Map<String, dynamic> toJson() => {
        "name": name,
        "phone": phone,
        "mail": mail,
        "gender": gender,
        "tableID": tableID,
        "tableName": tableName,
        "seatID": seatID,
        "seatName": seatName,
        "isConfirm": isConfirm ?? 0,
        "partnerCount": partnerCount ?? 0,
        "message": message,
        "groupName": groupName,
        "groupParentID": groupParentID ?? 0,
        "sort": sort ?? 0,
        "groupID": groupID ?? 0,
        "projectID": projectID,
        "userID": userID,
        "guestID": guestID,
      };
}
