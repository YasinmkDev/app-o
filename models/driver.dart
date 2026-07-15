class Driver {
  String? driverId;
  String? password; // license_driver / licenseDriver
  String? firstname; // firstname / firstName
  String? surname;
  String? id;
  String? contactMobilePhone;

  Driver({
    this.driverId,
    this.firstname,
    this.surname,
    this.password,
    this.id,
    this.contactMobilePhone,
  });

  Driver.fromMap(Map<String, dynamic> map) {
    driverId = (map['driver_id'] ?? map['driverId'])?.toString();
    firstname = (map['firstname'] ?? map['firstName'])?.toString();
    surname = (map['surname'] ?? map['surName'])?.toString();
    password =
        (map['license_driver'] ?? map['licenseDriver'] ?? map['password'])
            ?.toString();
    contactMobilePhone =
        (map['contact_mobilephone'] ?? map['contactMobilePhone'] ?? '')
            .toString();
    id = (map['id'] ?? '').toString();
  }

  /// Map shape the backend expects (swagger uses camelCase).
  Map<String, dynamic> toApiMap() {
    return <String, dynamic>{
      if (driverId != null && driverId!.isNotEmpty) 'driverId': driverId,
      'firstName': firstname,
      'surname': surname,
      'licenseDriver': password,
      'contactMobilePhone': contactMobilePhone,
      'id': id,
    };
  }

  /// Legacy/snake-case mapping (some endpoints still return these keys).
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'driver_id': driverId,
      'firstname': firstname,
      'surname': surname,
      'license_driver': password,
      'contact_mobilephone': contactMobilePhone,
      'id': id,
    };
  }
}

