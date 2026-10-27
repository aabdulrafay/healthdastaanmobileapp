/// Request payload for registering a new patient on POST /v1/auth/register/patient.
class RegisterPatientRequest {
  const RegisterPatientRequest({
    required this.password,
    required this.givenName,
    required this.familyName,
    this.email,
    this.phone,
    this.cnic,
    this.dob,
    this.gender,
  });

  final String password;
  final String givenName;
  final String familyName;
  final String? email;
  final String? phone;
  final String? cnic;
  final String? dob;
  final String? gender;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'password': password,
      'givenName': givenName.trim(),
      'familyName': familyName.trim(),
    };
    if (email != null && email!.trim().isNotEmpty) {
      map['email'] = email!.trim();
    }
    if (phone != null && phone!.trim().isNotEmpty) {
      map['phone'] = phone!.trim();
    }
    if (cnic != null && cnic!.trim().isNotEmpty) {
      map['cnic'] = cnic!.trim();
    }
    if (dob != null && dob!.trim().isNotEmpty) {
      map['dob'] = dob!.trim();
    }
    if (gender != null && gender!.trim().isNotEmpty) {
      map['gender'] = gender!.trim();
    }
    return map;
  }
}
