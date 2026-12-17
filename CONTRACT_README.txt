MediBook take-home - contract files
====================================
Copy the folders lib/, test/ and tools/ into the ROOT of your own Flutter project
(the folder that contains pubspec.yaml). Accept merging the lib/ folder.

  lib/contract/keys.dart           widget keys the automatic tests look for   - do not edit
  lib/contract/services.dart       AuthService, DoctorApi, AppointmentStore   - do not edit
  lib/contract/service_scope.dart  gives every screen the services            - do not edit
  lib/app.dart                     MediBookApp (replace the app.dart / root    - do not edit
                                   widget that flutter create made)
  test/public/                     sample tests:  flutter test test/public
  tools/                           work journal:  start_worklog.bat / worklog.sh

Your project name in pubspec.yaml must be:  name: medibook

The sample tests need one extra package for testing only. Run this once in
your project folder before "flutter test test/public":
    flutter pub add dev:sqflite_common_ffi
(On Linux you may also need the SQLite library:  sudo apt install libsqlite3-dev)

The exam paper (section 5) lists every file and class you must create yourself.
