// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Guardian';

  @override
  String get periodHour => 'Last hour';

  @override
  String get periodToday => 'Today';

  @override
  String get periodWeek => 'Last 7 days';

  @override
  String get periodAll => 'Everything kept';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get agoNever => 'never';

  @override
  String get agoJustNow => 'just now';

  @override
  String agoMinutes(int n) {
    return '$n min ago';
  }

  @override
  String agoHours(int n) {
    return '$n h ago';
  }

  @override
  String agoDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int n) {
    return '$n min';
  }

  @override
  String durationHours(int n) {
    return '$n h';
  }

  @override
  String durationDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n days', one: '1 day');
    return '$_temp0';
  }

  @override
  String get appNameEmpty => 'Type a program name, e.g. chrome.exe';

  @override
  String atLeastChars(int n) {
    return 'At least $n characters';
  }

  @override
  String atMostChars(int n) {
    return 'At most $n characters';
  }

  @override
  String get appNameChars => 'Only letters, digits, space, \".\", \"_\" and \"-\"';

  @override
  String get loginRules => '3–32 characters: lowercase letters, digits, \".\", \"_\", \"-\"';

  @override
  String get resultShuttingDown => 'Shutting down';

  @override
  String get resultSent => 'Sent…';

  @override
  String get resultOffline => 'Offline, skipped';

  @override
  String get resultTooOld => 'Agent too old: update it';

  @override
  String get resultFailed => 'Failed';

  @override
  String resultFailedWith(String detail) {
    return 'Failed: $detail';
  }

  @override
  String get resultUnknown => 'Unknown';

  @override
  String get resultUploaded => 'Uploaded';

  @override
  String get resultUploading => 'Uploading…';

  @override
  String get resultNobody => 'Nobody signed in';

  @override
  String get resultNothingNew => 'Nothing new to upload';

  @override
  String resultFilesUploaded(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n files uploaded',
      one: '1 file uploaded',
    );
    return '$_temp0';
  }

  @override
  String get resultOpened => 'Opened';

  @override
  String get resultOpening => 'Opening…';

  @override
  String get linkEmpty => 'Type a link';

  @override
  String get linkScheme => 'The link must start with http:// or https://';

  @override
  String get linkTooLong => 'The link is too long';

  @override
  String get linkInvalid => 'The link is not a valid web address';

  @override
  String get errPinMismatch =>
      'The server\'s certificate does not match the saved fingerprint. If the server was reinstalled, connect again to trust its new certificate.';

  @override
  String get errSessionEnded => 'Your session has ended. Sign in again.';

  @override
  String get errNotAllowed => 'You are not allowed to do that.';

  @override
  String get errRefused => 'The server refused the request.';

  @override
  String get errTooMany => 'Too many attempts. Wait a minute and try again.';

  @override
  String get errTimeout => 'The server took too long to answer.';

  @override
  String get errCertUntrusted => 'The server\'s certificate is not trusted.';

  @override
  String get errUnreachable =>
      'Cannot reach the server. Check the address and that the phone is on the school network.';

  @override
  String errCode(String code) {
    return 'Error $code';
  }

  @override
  String get errNotGuardian => 'The address answered, but not with Guardian\'s secure connection.';

  @override
  String get errClosed => 'The server closed the connection.';

  @override
  String get none => 'None';

  @override
  String get notInRoom => 'Not in a room';

  @override
  String profileNumber(String id) {
    return 'Profile #$id';
  }

  @override
  String roomNumber(String id) {
    return 'Room #$id';
  }

  @override
  String computerNumber(String id) {
    return 'Computer #$id';
  }

  @override
  String programCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n programs',
      one: '1 program',
    );
    return '$_temp0';
  }

  @override
  String get modeFree => 'Runs any program';

  @override
  String get modeBlacklist => 'Blocks listed programs';

  @override
  String get modeWhitelist => 'Allows only listed programs';

  @override
  String get modeBlacklistShort => 'Blocked list';

  @override
  String get modeWhitelistShort => 'Allowed list';

  @override
  String get online => 'Online';

  @override
  String get neverConnected => 'Never connected';

  @override
  String offlineSince(String ago) {
    return 'Offline · $ago';
  }

  @override
  String reconnecting(int n) {
    return 'Reconnecting… (attempt $n). Showing the last state.';
  }

  @override
  String connecting(int n) {
    return 'Connecting… (attempt $n)';
  }

  @override
  String get retry => 'Retry';

  @override
  String get no => 'No';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get copyServerAddress => 'Copy the server address';

  @override
  String get copyCertificate => 'Copy the certificate fingerprint';

  @override
  String get navRooms => 'Rooms';

  @override
  String get navStopped => 'Stopped';

  @override
  String get stoppedPrograms => 'Stopped programs';

  @override
  String get navComputers => 'Computers';

  @override
  String get navMore => 'More';

  @override
  String get connectTagline => 'Programs on the class computers, from your phone';

  @override
  String get connectHttpsOnly => 'Guardian always uses https://';

  @override
  String get connectAddressHint =>
      'Type the server address, e.g. 192.168.1.10 or https://server:8443';

  @override
  String get connectPinFormat => 'The fingerprint is 64 hex digits (SHA-256).';

  @override
  String connectOtherCert(String pin) {
    return 'The server answered with another certificate:\n$pin';
  }

  @override
  String get trustTitle => 'Trust this server?';

  @override
  String trustOwnCert(String url) {
    return '$url uses its own certificate. Its fingerprint is:';
  }

  @override
  String get trustCompare =>
      'Compare it with \"Certificate SHA-256\" in the Guardian console (Settings, or Connection info…). The phone remembers it and refuses any other certificate later.';

  @override
  String get trust => 'Trust';

  @override
  String get connectTitle => 'Connect to the school server';

  @override
  String get serverAddress => 'Server address';

  @override
  String get serverAddressExample => '192.168.1.10 or https://server:8443';

  @override
  String get serverPortDefault => 'Port 8443 when none is given';

  @override
  String get havePin => 'I have the certificate fingerprint';

  @override
  String get pinOptional => 'Certificate SHA-256 (optional)';

  @override
  String get pinOptionalHelp => 'Leave empty to see it and confirm it on connect';

  @override
  String get continueButton => 'Continue';

  @override
  String get typeLogin => 'Type your login.';

  @override
  String get typePassword => 'Type your password.';

  @override
  String get typeBootstrapCode => 'Type the code from the server log.';

  @override
  String get passwordsDiffer => 'The passwords are not the same.';

  @override
  String get bootstrapCodeWrong => 'The code is wrong or was already used.';

  @override
  String get wrongLogin => 'Wrong login or password.';

  @override
  String get certTrustedByPhone => 'Certificate trusted by the phone';

  @override
  String fingerprintShort(String start) {
    return 'Fingerprint $start…';
  }

  @override
  String get change => 'Change';

  @override
  String get createAdmin => 'Create the administrator';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAdminHelp => 'Only on a brand-new server: the one-time code is in its log.';

  @override
  String get bootstrapCode => 'Bootstrap code';

  @override
  String get login => 'Login';

  @override
  String get password => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get passwordAgain => 'Password again';

  @override
  String get createAndSignIn => 'Create and sign in';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get newServer => 'New server? Create the administrator';

  @override
  String get languageTitle => 'Language';

  @override
  String get languagePhone => 'Phone language';

  @override
  String get addComputers => 'Add computers';

  @override
  String get enrollIntro =>
      'Make a code, then run the command on each student computer: it downloads the agent from GitHub and installs it.';

  @override
  String get room => 'Room';

  @override
  String get noRoom => 'No room';

  @override
  String get wholeRoom => 'Whole room';

  @override
  String get oneComputer => 'One computer';

  @override
  String codeForRoom(int n, String duration) {
    return 'Up to $n computers, valid $duration.';
  }

  @override
  String codeForOne(String duration) {
    return 'One computer, valid $duration.';
  }

  @override
  String get createCode => 'Create code';

  @override
  String get createAnotherCode => 'Create another code';

  @override
  String get code => 'Code';

  @override
  String codeSummary(String room, int uses, String until) {
    String _temp0 = intl.Intl.pluralLogic(
      uses,
      locale: localeName,
      other: 'up to $uses computers',
      one: 'one computer',
    );
    return '$room · $_temp0 · until $until';
  }

  @override
  String get windowsFolder => 'Windows (folder agent-windows)';

  @override
  String get linuxFolder => 'Linux (folder agent-linux)';

  @override
  String get certSha256 => 'Certificate SHA-256';

  @override
  String get newRoom => 'New room';

  @override
  String get noRoomsYet => 'No rooms yet';

  @override
  String get noRoomsAdmin => 'Create a room, then add its computers with a room code.';

  @override
  String get noRoomsTeacher => 'Ask an administrator to give you a room.';

  @override
  String get keptOff => 'Kept off';

  @override
  String get noComputers => 'No computers';

  @override
  String onlineOf(int online, int total) {
    return '$online of $total online';
  }

  @override
  String get switchProfile => 'Switch';

  @override
  String get unassignedHelp => 'They follow the school default profile or their own exception.';

  @override
  String profileFor(String room) {
    return 'Profile for $room';
  }

  @override
  String get freeTitle => 'Let them run anything?';

  @override
  String freeMessage(int n, String room) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'All $n computers in $room will run any program. Continue?',
      one: 'The computer in $room will run any program. Continue?',
    );
    return '$_temp0';
  }

  @override
  String switchTo(String profile) {
    return 'Switch to $profile';
  }

  @override
  String get name => 'Name';

  @override
  String get create => 'Create';

  @override
  String roomCreated(String name) {
    return 'Room $name created';
  }

  @override
  String get typeName => 'Type a name';

  @override
  String get renameRoom => 'Rename room';

  @override
  String get renamed => 'Renamed';

  @override
  String deleteNamed(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteRoomMessage =>
      'Its computers keep running, without a room: they follow the school default profile until you put them in another room.';

  @override
  String get delete => 'Delete';

  @override
  String deletedNamed(String name) {
    return '$name deleted';
  }

  @override
  String get rename => 'Rename';

  @override
  String get deleteRoom => 'Delete room';

  @override
  String get roomGone => 'This room no longer exists';

  @override
  String get keptOffBanner =>
      'Kept off: a computer started here shuts down as soon as it reaches the server.';

  @override
  String get letThemStart => 'Let them start';

  @override
  String get activeProfile => 'Active profile';

  @override
  String get openLink => 'Open link';

  @override
  String get collectWorks => 'Collect works';

  @override
  String get shutDownAll => 'Shut down all';

  @override
  String get noComputersHere => 'No computers here yet';

  @override
  String get noComputersHereHelp => 'Computers join with a room code from \"Add computers\".';

  @override
  String profileException(String profile) {
    return '$profile (exception)';
  }

  @override
  String get allRooms => 'All rooms';

  @override
  String get computer => 'Computer';

  @override
  String get allComputers => 'All computers';

  @override
  String get period => 'Period';

  @override
  String get unknownUser => 'unknown user';

  @override
  String closedTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'closed $n times',
      one: 'closed once',
    );
    return '$_temp0';
  }

  @override
  String inWhitelistOf(String computer) {
    return 'In the whitelist of $computer';
  }

  @override
  String allowOn(String computer) {
    return 'Allow on $computer';
  }

  @override
  String get allowOnHelp =>
      'Adds it to this computer\'s local whitelist. Helps only while it runs a profile that allows listed programs.';

  @override
  String inProfile(String profile) {
    return 'In profile $profile';
  }

  @override
  String allowInProfile(String profile) {
    return 'Allow in profile $profile';
  }

  @override
  String get stoppedByBlacklist =>
      'It was stopped because it is on the blocked list. Remove it from the profile to allow it.';

  @override
  String get profileRunsAnything => 'This profile runs anything.';

  @override
  String onlyComputer(String computer) {
    return 'Only $computer';
  }

  @override
  String profileUse(String profile) {
    return 'Every computer using $profile gets it.';
  }

  @override
  String profileUseNow(String profile, String rooms) {
    return 'Every computer using $profile gets it (now: $rooms).';
  }

  @override
  String badWhitelistName(String program) {
    return '\"$program\" is not a name a whitelist can hold.';
  }

  @override
  String whitelistNotReported(String computer) {
    return '$computer has not reported its whitelist yet (agent too old or never connected), so it cannot be changed safely.';
  }

  @override
  String alreadyInWhitelist(String program, String computer) {
    return '$program is already in the whitelist of $computer';
  }

  @override
  String allowedOn(String program, String computer) {
    return '$program allowed on $computer';
  }

  @override
  String allowedOnLater(String program, String computer) {
    return '$program allowed on $computer; it applies when the computer connects';
  }

  @override
  String get profileGone => 'The profile no longer exists.';

  @override
  String badProfileName(String program) {
    return '\"$program\" is not a name a profile can hold.';
  }

  @override
  String profileNotWhitelist(String profile) {
    return '$profile no longer allows only listed programs.';
  }

  @override
  String alreadyInProfile(String program, String profile) {
    return '$program is already in $profile';
  }

  @override
  String allowedIn(String program, String profile) {
    return '$program allowed in $profile';
  }

  @override
  String stoppedOn(String computer) {
    return 'Stopped on $computer';
  }

  @override
  String stoppedIn(String room) {
    return 'Stopped · $room';
  }

  @override
  String get refresh => 'Refresh';

  @override
  String get loadFailed => 'Could not load the list';

  @override
  String get tryAgain => 'Try again';

  @override
  String get nothingStopped => 'Nothing was stopped';

  @override
  String nothingStoppedIn(String period) {
    return '$period: no program was closed here.';
  }

  @override
  String newestRowsOnly(int n) {
    return 'Only the newest $n rows are shown.';
  }

  @override
  String get allowedMark => 'allowed';

  @override
  String get startsClosedHelp => 'Starts closed (closes less than 3 s apart count once)';

  @override
  String get searchComputers => 'Search by name or address';

  @override
  String get clear => 'Clear';

  @override
  String onlineCount(int online, int total) {
    return 'Online ($online/$total)';
  }

  @override
  String get noComputersYet => 'No computers yet';

  @override
  String get noComputersYetHelp =>
      'Install the agent on a student computer with a code from \"Add computers\".';

  @override
  String get noComputerMatches => 'No computer matches';

  @override
  String get renameComputer => 'Rename computer';

  @override
  String roomOf(String computer) {
    return 'Room of $computer';
  }

  @override
  String movedTo(String room) {
    return 'Moved to $room';
  }

  @override
  String get exceptionProfile => 'Exception profile';

  @override
  String get exceptionHelp => 'This computer follows it whatever its room runs.';

  @override
  String get noException => 'No exception (follow the room)';

  @override
  String get exceptionRemoved => 'Exception removed';

  @override
  String exceptionSet(String profile) {
    return 'Exception: $profile';
  }

  @override
  String revokeTitle(String computer) {
    return 'Revoke $computer?';
  }

  @override
  String get revokeMessage =>
      'The server forgets this computer and refuses its key. To bring it back, enroll it again with a new code.';

  @override
  String get revoke => 'Revoke';

  @override
  String revoked(String computer) {
    return '$computer revoked';
  }

  @override
  String get computerGone => 'This computer is no longer here';

  @override
  String get revokeMenu => 'Revoke…';

  @override
  String get localWhitelist => 'Local whitelist';

  @override
  String get policy => 'Policy';

  @override
  String get noExceptionShort => 'None — follows the room';

  @override
  String get runsNow => 'Runs now';

  @override
  String get details => 'Details';

  @override
  String get hostname => 'Name on the computer';

  @override
  String get system => 'System';

  @override
  String get agentVersion => 'Agent version';

  @override
  String get addresses => 'Addresses';

  @override
  String get lastSeen => 'Last seen';

  @override
  String get now => 'Now';

  @override
  String get id => 'Id';

  @override
  String get schoolDefault => 'school default';

  @override
  String exceptionCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n exceptions',
      one: '1 exception',
    );
    return '$_temp0';
  }

  @override
  String get profiles => 'Profiles';

  @override
  String get newProfile => 'New profile';

  @override
  String get notUsed => 'Not used';

  @override
  String usedBy(String uses) {
    return 'Used by $uses';
  }

  @override
  String profileCreated(String name) {
    return 'Profile $name created';
  }

  @override
  String get profileSaved => 'Saved; computers using it get it now';

  @override
  String get deleteProfileMessage =>
      'A profile used by a room, a computer or as the school default cannot be deleted.';

  @override
  String get discardTitle => 'Discard changes?';

  @override
  String get discardProfile => 'The profile was not saved.';

  @override
  String get discard => 'Discard';

  @override
  String get whatItDoes => 'What it does';

  @override
  String get modeBlacklistHelp => 'Everything runs except the programs below.';

  @override
  String get modeWhitelistHelp => 'Only the programs below (and the system) run.';

  @override
  String get modeFreeHelp => 'Nothing is stopped.';

  @override
  String get programsTitle => 'Programs';

  @override
  String get emptyWhitelist => 'Empty: only system programs will run.';

  @override
  String get emptyBlacklist => 'Empty: nothing is blocked yet.';

  @override
  String keptWhileFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'The $n listed programs are kept but not used while the profile is free.',
      one: 'The listed program is kept but not used while the profile is free.',
    );
    return '$_temp0';
  }

  @override
  String get addPrograms => 'Add programs';

  @override
  String get addProgramsHelp => 'Executable names; several separated by commas';

  @override
  String get add => 'Add';

  @override
  String get searchList => 'Search the list';

  @override
  String get noProgramsYet => 'No programs yet.';

  @override
  String removeNamed(String name) {
    return 'Remove $name';
  }

  @override
  String get users => 'Users';

  @override
  String get newUser => 'New user';

  @override
  String get usersLoadFailed => 'Could not load the users';

  @override
  String you(String login) {
    return '$login (you)';
  }

  @override
  String get administrator => 'Administrator';

  @override
  String get teacher => 'Teacher';

  @override
  String get admin => 'Admin';

  @override
  String get disabledMark => 'disabled';

  @override
  String get noRoomsMark => 'no rooms';

  @override
  String userCreated(String login) {
    return 'User $login created';
  }

  @override
  String disableTitle(String login) {
    return 'Disable $login?';
  }

  @override
  String get disableMessage =>
      'They are signed out everywhere and cannot sign in until enabled again.';

  @override
  String get disable => 'Disable';

  @override
  String get disabled => 'Disabled';

  @override
  String get enabled => 'Enabled';

  @override
  String newPasswordFor(String login) {
    return 'New password for $login';
  }

  @override
  String get newPassword => 'New password';

  @override
  String get setPassword => 'Set password';

  @override
  String get passwordChanged => 'Password changed';

  @override
  String get role => 'Role';

  @override
  String get roleChanged => 'Role changed';

  @override
  String get adminHelp => 'Administrators see and change everything.';

  @override
  String get teacherHelp => 'Teachers see only their rooms and can switch their profile.';

  @override
  String get noRoomsYetDot => 'No rooms yet.';

  @override
  String get account => 'Account';

  @override
  String get canSignIn => 'Can sign in';

  @override
  String get active => 'Active';

  @override
  String get resetPassword => 'Reset password';

  @override
  String get resetPasswordSelf => 'Use \"Change password\" under More for your own';

  @override
  String get resetPasswordHelp => 'Signs them out everywhere';

  @override
  String get replaceUnseenTitle => 'Replace an unseen list?';

  @override
  String get replaceUnseenMessage =>
      'This computer has not reported its whitelist yet. Saving replaces whatever its whitelist.txt holds now.';

  @override
  String get replace => 'Replace';

  @override
  String get saved => 'Saved';

  @override
  String get discardWhitelist => 'The whitelist was not saved.';

  @override
  String whitelistOf(String computer) {
    return 'Whitelist · $computer';
  }

  @override
  String get undoChanges => 'Undo changes';

  @override
  String get whitelistLoadFailed => 'Could not load the whitelist';

  @override
  String get whitelistIntro =>
      'Programs allowed on this computer on top of its profile\'s list, while it runs a profile that allows only listed programs. A program on a blocked list is still stopped.';

  @override
  String get whitelistEmpty => 'The whitelist is empty.';

  @override
  String whitelistReported(int n, String ago) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'The computer reported $n programs $ago.',
      one: 'The computer reported 1 program $ago.',
    );
    return '$_temp0';
  }

  @override
  String get whitelistNotReportedYet => 'The computer has not reported its whitelist yet.';

  @override
  String get whitelistWaiting => 'Waiting for the computer to apply the change…';

  @override
  String get whitelistAgentOldLater =>
      'Its agent is too old to change the whitelist; it applies after an update.';

  @override
  String get whitelistOffline => 'The computer is offline; it applies the change when it connects.';

  @override
  String get whitelistAgentOld => 'Its agent is too old to change the whitelist from here.';

  @override
  String whitelistError(String error) {
    return 'The computer could not apply the last change: $error';
  }

  @override
  String get passwordChangedOthers => 'Password changed; your other sessions were signed out';

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String get signOutMessage => 'You will need your password to sign in again.';

  @override
  String get signOut => 'Sign out';

  @override
  String get changeServerTitle => 'Change server?';

  @override
  String get changeServerMessage => 'You are signed out of this server.';

  @override
  String get changeServer => 'Change server';

  @override
  String get administration => 'Administration';

  @override
  String get profilesHelp => 'What each profile blocks or allows';

  @override
  String get usersHelp => 'Teachers, administrators and their rooms';

  @override
  String get addComputersHelp => 'Enrollment codes and install commands';

  @override
  String get consoles => 'Consoles';

  @override
  String get consolesHelp => 'Consoles allowed to work without the server';

  @override
  String get serverSettings => 'Server settings';

  @override
  String get serverSettingsHelp => 'School default profile, history kept, agent updates';

  @override
  String get changePassword => 'Change password';

  @override
  String get app => 'App';

  @override
  String get connection => 'Connection';

  @override
  String get aboutApp => 'Guardian for Android';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get newPasswordsDiffer => 'The new passwords are not the same.';

  @override
  String get typeCurrentPassword => 'Type your current password.';

  @override
  String get currentPasswordWrong => 'The current password is wrong.';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPasswordAgain => 'New password again';

  @override
  String get daysRange => '1–3650 days';

  @override
  String get updatesStopped => 'Agents are no longer asked to update';

  @override
  String updatingTo(String version) {
    return 'Agents are updating to $version';
  }

  @override
  String get serverCard => 'Server';

  @override
  String serverVersion(String version) {
    return 'Version $version';
  }

  @override
  String serverAvailable(String version) {
    return 'Available: $version';
  }

  @override
  String get serverNewest => 'This is the newest version.';

  @override
  String get serverManual =>
      'This server cannot be updated from the app yet. Run this once on the server (Linux); from version 3.0.7 on, a button appears here.';

  @override
  String get serverCommand => 'Command for the server';

  @override
  String updateServerTo(String version) {
    return 'Update the server to $version';
  }

  @override
  String get updateServerMessage =>
      'The server restarts and cannot be reached for a moment; the computers keep their profile meanwhile. If the new version does not start, the old one comes back by itself.';

  @override
  String get updateAction => 'Update';

  @override
  String serverUpdateRequested(String version) {
    return 'Update to $version: asked for…';
  }

  @override
  String serverUpdateDownloading(String version) {
    return 'Update to $version: downloading…';
  }

  @override
  String serverUpdateStarting(String version) {
    return 'Update to $version: restarting the server…';
  }

  @override
  String serverUpdateDone(String version) {
    return 'Updated to $version.';
  }

  @override
  String serverUpdateFailed(String version, String error) {
    return 'The update to $version failed: $error';
  }

  @override
  String serverUpdateRolledBack(String version, String error) {
    return 'Version $version did not work, so the old one is back: $error';
  }

  @override
  String get agentUpdates => 'Agent updates';

  @override
  String agentsVersions(String versions) {
    return 'Agents: $versions';
  }

  @override
  String versionOn(String version, int n) {
    return '$version on $n';
  }

  @override
  String get newestReleaseNone => 'Newest release on GitHub: none with signed agent files yet';

  @override
  String newestRelease(String version) {
    return 'Newest release on GitHub: $version';
  }

  @override
  String agentsAskedToRun(String version) {
    return 'Agents are asked to run $version: online ones update now, the others when they connect.';
  }

  @override
  String updateAllTo(String version) {
    return 'Update all agents to $version';
  }

  @override
  String get checkNow => 'Check now';

  @override
  String get stopUpdating => 'Stop updating';

  @override
  String get settingsLoadFailed => 'Could not load the settings';

  @override
  String get schoolDefaultProfile => 'School default profile';

  @override
  String get schoolDefaultHelp => 'For computers without a room and rooms without a profile.';

  @override
  String get keepHistory => 'Keep history (days)';

  @override
  String get keepHistoryHelp =>
      'Stopped programs, commands and the audit log older than this are deleted';

  @override
  String get revokeConsoleMessage =>
      'This console can no longer switch rooms while the server is down.';

  @override
  String get consolesIntro =>
      'An enrolled Guardian console can still switch room profiles over the school network while the server is down (local fallback mode). Enroll one from the console\'s \"Local fallback…\" window with a console code.';

  @override
  String get createConsoleCode => 'Create console code';

  @override
  String consoleCodeUntil(String until) {
    return 'Console code · until $until';
  }

  @override
  String get enrolled => 'Enrolled';

  @override
  String get noConsoles => 'No console is enrolled.';

  @override
  String consoleNumber(String id) {
    return 'Console #$id';
  }

  @override
  String enrolledAgo(String ago) {
    return 'Enrolled $ago';
  }

  @override
  String openLinkOn(String room) {
    return 'Open a link on $room';
  }

  @override
  String get openLinkHelp =>
      'It opens in the default browser of every computer where someone is signed in.';

  @override
  String get link => 'Link';

  @override
  String get open => 'Open';

  @override
  String linkOn(String room) {
    return 'Link on $room';
  }

  @override
  String openedOnOf(int ok, int total) {
    return 'Opened on $ok of $total.';
  }

  @override
  String get close => 'Close';

  @override
  String canStart(String room) {
    return '$room: computers can start';
  }

  @override
  String shutDownTitle(String room) {
    return 'Shut down $room?';
  }

  @override
  String shutDownNow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n online computers will power off now. Unsaved work on them is lost.',
      one: '1 online computer will power off now. Unsaved work on it is lost.',
    );
    return '$_temp0';
  }

  @override
  String offlineSkipped(int n) {
    return '$n offline: skipped.';
  }

  @override
  String get keepOff => 'Keep them off';

  @override
  String get keepOffHelp =>
      'A computer started later shuts down again as soon as it reaches the server, until you let them start. Without internet it runs.';

  @override
  String get shutDown => 'Shut down';

  @override
  String shuttingDownRoom(String room) {
    return 'Shutting down $room';
  }

  @override
  String shuttingDownOf(int ok, int total) {
    return '$ok of $total shutting down.';
  }

  @override
  String worksOf(String room) {
    return 'Works of $room';
  }

  @override
  String uploadedOf(int ok, int total, int files) {
    String _temp0 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: '$files files',
      one: '1 file',
    );
    return '$ok of $total uploaded ($_temp0).';
  }

  @override
  String get windowsOnline => 'Windows: command prompt or PowerShell opened as administrator';

  @override
  String get linuxOnline => 'Linux: in a terminal';

  @override
  String get fromArchive => 'Without internet: from the unpacked release archive';
}
