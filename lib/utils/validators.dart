//Exposes the four required top-level validators using the exact empty-field error strings and enforcing 11 digits plus 
//phonePrefix from lib/variant.dart

//Separating the digit check from the startsWith(phonePrefix) check makes both user feedback and The Report Q2 snippet crystal clear   
import '../variant.dart';

final RegExp _elevenDigits = RegExp(r'^\d{11}$');

String? validatePatientName(String? v) {
  if (v == null || v.trim().isEmpty) {
    return 'Enter the patient name';
  }
  return null;
}

String? validatePhone(String? v) {
  if (v == null || v.trim().isEmpty) {
    return 'Enter a phone number';
  }
  final value = v.trim();
  if (!_elevenDigits.hasMatch(value)) {
    return 'Phone must be 11 digits';
  }
  if (!value.startsWith(phonePrefix)) {
    return 'Phone must start with $phonePrefix';
  }
  return null;
}

String? validateDate(String? v) {
  if (v == null || v.trim().isEmpty) {
    return 'Choose a date';
  }
  return null;
}

String? validateTime(String? v) {
  if (v == null || v.trim().isEmpty) {
    return 'Choose a time';
  }
  return null;
}