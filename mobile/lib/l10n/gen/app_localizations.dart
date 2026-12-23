import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_ro.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('ro'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Guardian'**
  String get appTitle;

  /// No description provided for @periodHour.
  ///
  /// In en, this message translates to:
  /// **'Last hour'**
  String get periodHour;

  /// No description provided for @periodToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get periodToday;

  /// No description provided for @periodWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get periodWeek;

  /// No description provided for @periodAll.
  ///
  /// In en, this message translates to:
  /// **'Everything kept'**
  String get periodAll;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @agoNever.
  ///
  /// In en, this message translates to:
  /// **'never'**
  String get agoNever;

  /// No description provided for @agoJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get agoJustNow;

  /// No description provided for @agoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min ago'**
  String agoMinutes(int n);

  /// No description provided for @agoHours.
  ///
  /// In en, this message translates to:
  /// **'{n} h ago'**
  String agoHours(int n);

  /// No description provided for @agoDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day ago} other{{n} days ago}}'**
  String agoDays(int n);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String durationMinutes(int n);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{n} h'**
  String durationHours(int n);

  /// No description provided for @durationDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String durationDays(int n);

  /// No description provided for @appNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Type a program name, e.g. chrome.exe'**
  String get appNameEmpty;

  /// No description provided for @atLeastChars.
  ///
  /// In en, this message translates to:
  /// **'At least {n} characters'**
  String atLeastChars(int n);

  /// No description provided for @atMostChars.
  ///
  /// In en, this message translates to:
  /// **'At most {n} characters'**
  String atMostChars(int n);

  /// No description provided for @appNameChars.
  ///
  /// In en, this message translates to:
  /// **'Only letters, digits, space, \".\", \"_\" and \"-\"'**
  String get appNameChars;

  /// No description provided for @loginRules.
  ///
  /// In en, this message translates to:
  /// **'3–32 characters: lowercase letters, digits, \".\", \"_\", \"-\"'**
  String get loginRules;

  /// No description provided for @resultShuttingDown.
  ///
  /// In en, this message translates to:
  /// **'Shutting down'**
  String get resultShuttingDown;

  /// No description provided for @resultSent.
  ///
  /// In en, this message translates to:
  /// **'Sent…'**
  String get resultSent;

  /// No description provided for @resultOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline, skipped'**
  String get resultOffline;

  /// No description provided for @resultTooOld.
  ///
  /// In en, this message translates to:
  /// **'Agent too old: update it'**
  String get resultTooOld;

  /// No description provided for @resultFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get resultFailed;

  /// No description provided for @resultFailedWith.
  ///
  /// In en, this message translates to:
  /// **'Failed: {detail}'**
  String resultFailedWith(String detail);

  /// No description provided for @resultUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get resultUnknown;

  /// No description provided for @resultUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get resultUploaded;

  /// No description provided for @resultUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get resultUploading;

  /// No description provided for @resultNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody signed in'**
  String get resultNobody;

  /// No description provided for @resultNothingNew.
  ///
  /// In en, this message translates to:
  /// **'Nothing new to upload'**
  String get resultNothingNew;

  /// No description provided for @resultFilesUploaded.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 file uploaded} other{{n} files uploaded}}'**
  String resultFilesUploaded(int n);

  /// No description provided for @resultOpened.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get resultOpened;

  /// No description provided for @resultOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening…'**
  String get resultOpening;

  /// No description provided for @linkEmpty.
  ///
  /// In en, this message translates to:
  /// **'Type a link'**
  String get linkEmpty;

  /// No description provided for @linkScheme.
  ///
  /// In en, this message translates to:
  /// **'The link must start with http:// or https://'**
  String get linkScheme;

  /// No description provided for @linkTooLong.
  ///
  /// In en, this message translates to:
  /// **'The link is too long'**
  String get linkTooLong;

  /// No description provided for @linkInvalid.
  ///
  /// In en, this message translates to:
  /// **'The link is not a valid web address'**
  String get linkInvalid;

  /// No description provided for @errPinMismatch.
  ///
  /// In en, this message translates to:
  /// **'The server\'s certificate does not match the saved fingerprint. If the server was reinstalled, connect again to trust its new certificate.'**
  String get errPinMismatch;

  /// No description provided for @errSessionEnded.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Sign in again.'**
  String get errSessionEnded;

  /// No description provided for @errNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to do that.'**
  String get errNotAllowed;

  /// No description provided for @errRefused.
  ///
  /// In en, this message translates to:
  /// **'The server refused the request.'**
  String get errRefused;

  /// No description provided for @errTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a minute and try again.'**
  String get errTooMany;

  /// No description provided for @errTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server took too long to answer.'**
  String get errTimeout;

  /// No description provided for @errCertUntrusted.
  ///
  /// In en, this message translates to:
  /// **'The server\'s certificate is not trusted.'**
  String get errCertUntrusted;

  /// No description provided for @errUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check the address and that the phone is on the school network.'**
  String get errUnreachable;

  /// No description provided for @errCode.
  ///
  /// In en, this message translates to:
  /// **'Error {code}'**
  String errCode(String code);

  /// No description provided for @errNotGuardian.
  ///
  /// In en, this message translates to:
  /// **'The address answered, but not with Guardian\'s secure connection.'**
  String get errNotGuardian;

  /// No description provided for @errClosed.
  ///
  /// In en, this message translates to:
  /// **'The server closed the connection.'**
  String get errClosed;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @notInRoom.
  ///
  /// In en, this message translates to:
  /// **'Not in a room'**
  String get notInRoom;

  /// No description provided for @profileNumber.
  ///
  /// In en, this message translates to:
  /// **'Profile #{id}'**
  String profileNumber(String id);

  /// No description provided for @roomNumber.
  ///
  /// In en, this message translates to:
  /// **'Room #{id}'**
  String roomNumber(String id);

  /// No description provided for @computerNumber.
  ///
  /// In en, this message translates to:
  /// **'Computer #{id}'**
  String computerNumber(String id);

  /// No description provided for @programCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 program} other{{n} programs}}'**
  String programCount(int n);

  /// No description provided for @modeFree.
  ///
  /// In en, this message translates to:
  /// **'Runs any program'**
  String get modeFree;

  /// No description provided for @modeBlacklist.
  ///
  /// In en, this message translates to:
  /// **'Blocks listed programs'**
  String get modeBlacklist;

  /// No description provided for @modeWhitelist.
  ///
  /// In en, this message translates to:
  /// **'Allows only listed programs'**
  String get modeWhitelist;

  /// No description provided for @modeBlacklistShort.
  ///
  /// In en, this message translates to:
  /// **'Blocked list'**
  String get modeBlacklistShort;

  /// No description provided for @modeWhitelistShort.
  ///
  /// In en, this message translates to:
  /// **'Allowed list'**
  String get modeWhitelistShort;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @neverConnected.
  ///
  /// In en, this message translates to:
  /// **'Never connected'**
  String get neverConnected;

  /// No description provided for @offlineSince.
  ///
  /// In en, this message translates to:
  /// **'Offline · {ago}'**
  String offlineSince(String ago);

  /// No description provided for @reconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting… (attempt {n}). Showing the last state.'**
  String reconnecting(int n);

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting… (attempt {n})'**
  String connecting(int n);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @copyServerAddress.
  ///
  /// In en, this message translates to:
  /// **'Copy the server address'**
  String get copyServerAddress;

  /// No description provided for @copyCertificate.
  ///
  /// In en, this message translates to:
  /// **'Copy the certificate fingerprint'**
  String get copyCertificate;

  /// No description provided for @navRooms.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get navRooms;

  /// No description provided for @navStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get navStopped;

  /// No description provided for @stoppedPrograms.
  ///
  /// In en, this message translates to:
  /// **'Stopped programs'**
  String get stoppedPrograms;

  /// No description provided for @navComputers.
  ///
  /// In en, this message translates to:
  /// **'Computers'**
  String get navComputers;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @connectTagline.
  ///
  /// In en, this message translates to:
  /// **'Programs on the class computers, from your phone'**
  String get connectTagline;

  /// No description provided for @connectHttpsOnly.
  ///
  /// In en, this message translates to:
  /// **'Guardian always uses https://'**
  String get connectHttpsOnly;

  /// No description provided for @connectAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Type the server address, e.g. 192.168.1.10 or https://server:8443'**
  String get connectAddressHint;

  /// No description provided for @connectPinFormat.
  ///
  /// In en, this message translates to:
  /// **'The fingerprint is 64 hex digits (SHA-256).'**
  String get connectPinFormat;

  /// No description provided for @connectOtherCert.
  ///
  /// In en, this message translates to:
  /// **'The server answered with another certificate:\n{pin}'**
  String connectOtherCert(String pin);

  /// No description provided for @trustTitle.
  ///
  /// In en, this message translates to:
  /// **'Trust this server?'**
  String get trustTitle;

  /// No description provided for @trustOwnCert.
  ///
  /// In en, this message translates to:
  /// **'{url} uses its own certificate. Its fingerprint is:'**
  String trustOwnCert(String url);

  /// No description provided for @trustCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare it with \"Certificate SHA-256\" in the Guardian console (Settings, or Connection info…). The phone remembers it and refuses any other certificate later.'**
  String get trustCompare;

  /// No description provided for @trust.
  ///
  /// In en, this message translates to:
  /// **'Trust'**
  String get trust;

  /// No description provided for @connectTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to the school server'**
  String get connectTitle;

  /// No description provided for @serverAddress.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get serverAddress;

  /// No description provided for @serverAddressExample.
  ///
  /// In en, this message translates to:
  /// **'192.168.1.10 or https://server:8443'**
  String get serverAddressExample;

  /// No description provided for @serverPortDefault.
  ///
  /// In en, this message translates to:
  /// **'Port 8443 when none is given'**
  String get serverPortDefault;

  /// No description provided for @havePin.
  ///
  /// In en, this message translates to:
  /// **'I have the certificate fingerprint'**
  String get havePin;

  /// No description provided for @pinOptional.
  ///
  /// In en, this message translates to:
  /// **'Certificate SHA-256 (optional)'**
  String get pinOptional;

  /// No description provided for @pinOptionalHelp.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to see it and confirm it on connect'**
  String get pinOptionalHelp;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @typeLogin.
  ///
  /// In en, this message translates to:
  /// **'Type your login.'**
  String get typeLogin;

  /// No description provided for @typePassword.
  ///
  /// In en, this message translates to:
  /// **'Type your password.'**
  String get typePassword;

  /// No description provided for @typeBootstrapCode.
  ///
  /// In en, this message translates to:
  /// **'Type the code from the server log.'**
  String get typeBootstrapCode;

  /// No description provided for @passwordsDiffer.
  ///
  /// In en, this message translates to:
  /// **'The passwords are not the same.'**
  String get passwordsDiffer;

  /// No description provided for @bootstrapCodeWrong.
  ///
  /// In en, this message translates to:
  /// **'The code is wrong or was already used.'**
  String get bootstrapCodeWrong;

  /// No description provided for @wrongLogin.
  ///
  /// In en, this message translates to:
  /// **'Wrong login or password.'**
  String get wrongLogin;

  /// No description provided for @certTrustedByPhone.
  ///
  /// In en, this message translates to:
  /// **'Certificate trusted by the phone'**
  String get certTrustedByPhone;

  /// No description provided for @fingerprintShort.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint {start}…'**
  String fingerprintShort(String start);

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @createAdmin.
  ///
  /// In en, this message translates to:
  /// **'Create the administrator'**
  String get createAdmin;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @createAdminHelp.
  ///
  /// In en, this message translates to:
  /// **'Only on a brand-new server: the one-time code is in its log.'**
  String get createAdminHelp;

  /// No description provided for @bootstrapCode.
  ///
  /// In en, this message translates to:
  /// **'Bootstrap code'**
  String get bootstrapCode;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @passwordAgain.
  ///
  /// In en, this message translates to:
  /// **'Password again'**
  String get passwordAgain;

  /// No description provided for @createAndSignIn.
  ///
  /// In en, this message translates to:
  /// **'Create and sign in'**
  String get createAndSignIn;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// No description provided for @newServer.
  ///
  /// In en, this message translates to:
  /// **'New server? Create the administrator'**
  String get newServer;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languagePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone language'**
  String get languagePhone;

  /// No description provided for @addComputers.
  ///
  /// In en, this message translates to:
  /// **'Add computers'**
  String get addComputers;

  /// No description provided for @enrollIntro.
  ///
  /// In en, this message translates to:
  /// **'Make a code, then run the command on each student computer: it downloads the agent from GitHub and installs it.'**
  String get enrollIntro;

  /// No description provided for @room.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get room;

  /// No description provided for @noRoom.
  ///
  /// In en, this message translates to:
  /// **'No room'**
  String get noRoom;

  /// No description provided for @wholeRoom.
  ///
  /// In en, this message translates to:
  /// **'Whole room'**
  String get wholeRoom;

  /// No description provided for @oneComputer.
  ///
  /// In en, this message translates to:
  /// **'One computer'**
  String get oneComputer;

  /// No description provided for @codeForRoom.
  ///
  /// In en, this message translates to:
  /// **'Up to {n} computers, valid {duration}.'**
  String codeForRoom(int n, String duration);

  /// No description provided for @codeForOne.
  ///
  /// In en, this message translates to:
  /// **'One computer, valid {duration}.'**
  String codeForOne(String duration);

  /// No description provided for @createCode.
  ///
  /// In en, this message translates to:
  /// **'Create code'**
  String get createCode;

  /// No description provided for @createAnotherCode.
  ///
  /// In en, this message translates to:
  /// **'Create another code'**
  String get createAnotherCode;

  /// No description provided for @code.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get code;

  /// No description provided for @codeSummary.
  ///
  /// In en, this message translates to:
  /// **'{room} · {uses, plural, =1{one computer} other{up to {uses} computers}} · until {until}'**
  String codeSummary(String room, int uses, String until);

  /// No description provided for @windowsFolder.
  ///
  /// In en, this message translates to:
  /// **'Windows (folder agent-windows)'**
  String get windowsFolder;

  /// No description provided for @linuxFolder.
  ///
  /// In en, this message translates to:
  /// **'Linux (folder agent-linux)'**
  String get linuxFolder;

  /// No description provided for @certSha256.
  ///
  /// In en, this message translates to:
  /// **'Certificate SHA-256'**
  String get certSha256;

  /// No description provided for @newRoom.
  ///
  /// In en, this message translates to:
  /// **'New room'**
  String get newRoom;

  /// No description provided for @noRoomsYet.
  ///
  /// In en, this message translates to:
  /// **'No rooms yet'**
  String get noRoomsYet;

  /// No description provided for @noRoomsAdmin.
  ///
  /// In en, this message translates to:
  /// **'Create a room, then add its computers with a room code.'**
  String get noRoomsAdmin;

  /// No description provided for @noRoomsTeacher.
  ///
  /// In en, this message translates to:
  /// **'Ask an administrator to give you a room.'**
  String get noRoomsTeacher;

  /// No description provided for @keptOff.
  ///
  /// In en, this message translates to:
  /// **'Kept off'**
  String get keptOff;

  /// No description provided for @noComputers.
  ///
  /// In en, this message translates to:
  /// **'No computers'**
  String get noComputers;

  /// No description provided for @onlineOf.
  ///
  /// In en, this message translates to:
  /// **'{online} of {total} online'**
  String onlineOf(int online, int total);

  /// No description provided for @switchProfile.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get switchProfile;

  /// No description provided for @unassignedHelp.
  ///
  /// In en, this message translates to:
  /// **'They follow the school default profile or their own exception.'**
  String get unassignedHelp;

  /// No description provided for @profileFor.
  ///
  /// In en, this message translates to:
  /// **'Profile for {room}'**
  String profileFor(String room);

  /// No description provided for @freeTitle.
  ///
  /// In en, this message translates to:
  /// **'Let them run anything?'**
  String get freeTitle;

  /// No description provided for @freeMessage.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{The computer in {room} will run any program. Continue?} other{All {n} computers in {room} will run any program. Continue?}}'**
  String freeMessage(int n, String room);

  /// No description provided for @switchTo.
  ///
  /// In en, this message translates to:
  /// **'Switch to {profile}'**
  String switchTo(String profile);

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @roomCreated.
  ///
  /// In en, this message translates to:
  /// **'Room {name} created'**
  String roomCreated(String name);

  /// No description provided for @typeName.
  ///
  /// In en, this message translates to:
  /// **'Type a name'**
  String get typeName;

  /// No description provided for @renameRoom.
  ///
  /// In en, this message translates to:
  /// **'Rename room'**
  String get renameRoom;

  /// No description provided for @renamed.
  ///
  /// In en, this message translates to:
  /// **'Renamed'**
  String get renamed;

  /// No description provided for @deleteNamed.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteNamed(String name);

  /// No description provided for @deleteRoomMessage.
  ///
  /// In en, this message translates to:
  /// **'Its computers keep running, without a room: they follow the school default profile until you put them in another room.'**
  String get deleteRoomMessage;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deletedNamed.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted'**
  String deletedNamed(String name);

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @deleteRoom.
  ///
  /// In en, this message translates to:
  /// **'Delete room'**
  String get deleteRoom;

  /// No description provided for @roomGone.
  ///
  /// In en, this message translates to:
  /// **'This room no longer exists'**
  String get roomGone;

  /// No description provided for @keptOffBanner.
  ///
  /// In en, this message translates to:
  /// **'Kept off: a computer started here shuts down as soon as it reaches the server.'**
  String get keptOffBanner;

  /// No description provided for @letThemStart.
  ///
  /// In en, this message translates to:
  /// **'Let them start'**
  String get letThemStart;

  /// No description provided for @activeProfile.
  ///
  /// In en, this message translates to:
  /// **'Active profile'**
  String get activeProfile;

  /// No description provided for @openLink.
  ///
  /// In en, this message translates to:
  /// **'Open link'**
  String get openLink;

  /// No description provided for @collectWorks.
  ///
  /// In en, this message translates to:
  /// **'Collect works'**
  String get collectWorks;

  /// No description provided for @shutDownAll.
  ///
  /// In en, this message translates to:
  /// **'Shut down all'**
  String get shutDownAll;

  /// No description provided for @noComputersHere.
  ///
  /// In en, this message translates to:
  /// **'No computers here yet'**
  String get noComputersHere;

  /// No description provided for @noComputersHereHelp.
  ///
  /// In en, this message translates to:
  /// **'Computers join with a room code from \"Add computers\".'**
  String get noComputersHereHelp;

  /// No description provided for @profileException.
  ///
  /// In en, this message translates to:
  /// **'{profile} (exception)'**
  String profileException(String profile);

  /// No description provided for @allRooms.
  ///
  /// In en, this message translates to:
  /// **'All rooms'**
  String get allRooms;

  /// No description provided for @computer.
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get computer;

  /// No description provided for @allComputers.
  ///
  /// In en, this message translates to:
  /// **'All computers'**
  String get allComputers;

  /// No description provided for @period.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get period;

  /// No description provided for @unknownUser.
  ///
  /// In en, this message translates to:
  /// **'unknown user'**
  String get unknownUser;

  /// No description provided for @closedTimes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{closed once} other{closed {n} times}}'**
  String closedTimes(int n);

  /// No description provided for @inWhitelistOf.
  ///
  /// In en, this message translates to:
  /// **'In the whitelist of {computer}'**
  String inWhitelistOf(String computer);

  /// No description provided for @allowOn.
  ///
  /// In en, this message translates to:
  /// **'Allow on {computer}'**
  String allowOn(String computer);

  /// No description provided for @allowOnHelp.
  ///
  /// In en, this message translates to:
  /// **'Adds it to this computer\'s local whitelist. Helps only while it runs a profile that allows listed programs.'**
  String get allowOnHelp;

  /// No description provided for @inProfile.
  ///
  /// In en, this message translates to:
  /// **'In profile {profile}'**
  String inProfile(String profile);

  /// No description provided for @allowInProfile.
  ///
  /// In en, this message translates to:
  /// **'Allow in profile {profile}'**
  String allowInProfile(String profile);

  /// No description provided for @stoppedByBlacklist.
  ///
  /// In en, this message translates to:
  /// **'It was stopped because it is on the blocked list. Remove it from the profile to allow it.'**
  String get stoppedByBlacklist;

  /// No description provided for @profileRunsAnything.
  ///
  /// In en, this message translates to:
  /// **'This profile runs anything.'**
  String get profileRunsAnything;

  /// No description provided for @onlyComputer.
  ///
  /// In en, this message translates to:
  /// **'Only {computer}'**
  String onlyComputer(String computer);

  /// No description provided for @profileUse.
  ///
  /// In en, this message translates to:
  /// **'Every computer using {profile} gets it.'**
  String profileUse(String profile);

  /// No description provided for @profileUseNow.
  ///
  /// In en, this message translates to:
  /// **'Every computer using {profile} gets it (now: {rooms}).'**
  String profileUseNow(String profile, String rooms);

  /// No description provided for @badWhitelistName.
  ///
  /// In en, this message translates to:
  /// **'\"{program}\" is not a name a whitelist can hold.'**
  String badWhitelistName(String program);

  /// No description provided for @whitelistNotReported.
  ///
  /// In en, this message translates to:
  /// **'{computer} has not reported its whitelist yet (agent too old or never connected), so it cannot be changed safely.'**
  String whitelistNotReported(String computer);

  /// No description provided for @alreadyInWhitelist.
  ///
  /// In en, this message translates to:
  /// **'{program} is already in the whitelist of {computer}'**
  String alreadyInWhitelist(String program, String computer);

  /// No description provided for @allowedOn.
  ///
  /// In en, this message translates to:
  /// **'{program} allowed on {computer}'**
  String allowedOn(String program, String computer);

  /// No description provided for @allowedOnLater.
  ///
  /// In en, this message translates to:
  /// **'{program} allowed on {computer}; it applies when the computer connects'**
  String allowedOnLater(String program, String computer);

  /// No description provided for @profileGone.
  ///
  /// In en, this message translates to:
  /// **'The profile no longer exists.'**
  String get profileGone;

  /// No description provided for @badProfileName.
  ///
  /// In en, this message translates to:
  /// **'\"{program}\" is not a name a profile can hold.'**
  String badProfileName(String program);

  /// No description provided for @profileNotWhitelist.
  ///
  /// In en, this message translates to:
  /// **'{profile} no longer allows only listed programs.'**
  String profileNotWhitelist(String profile);

  /// No description provided for @alreadyInProfile.
  ///
  /// In en, this message translates to:
  /// **'{program} is already in {profile}'**
  String alreadyInProfile(String program, String profile);

  /// No description provided for @allowedIn.
  ///
  /// In en, this message translates to:
  /// **'{program} allowed in {profile}'**
  String allowedIn(String program, String profile);

  /// No description provided for @stoppedOn.
  ///
  /// In en, this message translates to:
  /// **'Stopped on {computer}'**
  String stoppedOn(String computer);

  /// No description provided for @stoppedIn.
  ///
  /// In en, this message translates to:
  /// **'Stopped · {room}'**
  String stoppedIn(String room);

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the list'**
  String get loadFailed;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @nothingStopped.
  ///
  /// In en, this message translates to:
  /// **'Nothing was stopped'**
  String get nothingStopped;

  /// No description provided for @nothingStoppedIn.
  ///
  /// In en, this message translates to:
  /// **'{period}: no program was closed here.'**
  String nothingStoppedIn(String period);

  /// No description provided for @newestRowsOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the newest {n} rows are shown.'**
  String newestRowsOnly(int n);

  /// No description provided for @allowedMark.
  ///
  /// In en, this message translates to:
  /// **'allowed'**
  String get allowedMark;

  /// No description provided for @startsClosedHelp.
  ///
  /// In en, this message translates to:
  /// **'Starts closed (closes less than 3 s apart count once)'**
  String get startsClosedHelp;

  /// No description provided for @searchComputers.
  ///
  /// In en, this message translates to:
  /// **'Search by name or address'**
  String get searchComputers;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @onlineCount.
  ///
  /// In en, this message translates to:
  /// **'Online ({online}/{total})'**
  String onlineCount(int online, int total);

  /// No description provided for @noComputersYet.
  ///
  /// In en, this message translates to:
  /// **'No computers yet'**
  String get noComputersYet;

  /// No description provided for @noComputersYetHelp.
  ///
  /// In en, this message translates to:
  /// **'Install the agent on a student computer with a code from \"Add computers\".'**
  String get noComputersYetHelp;

  /// No description provided for @noComputerMatches.
  ///
  /// In en, this message translates to:
  /// **'No computer matches'**
  String get noComputerMatches;

  /// No description provided for @renameComputer.
  ///
  /// In en, this message translates to:
  /// **'Rename computer'**
  String get renameComputer;

  /// No description provided for @roomOf.
  ///
  /// In en, this message translates to:
  /// **'Room of {computer}'**
  String roomOf(String computer);

  /// No description provided for @movedTo.
  ///
  /// In en, this message translates to:
  /// **'Moved to {room}'**
  String movedTo(String room);

  /// No description provided for @exceptionProfile.
  ///
  /// In en, this message translates to:
  /// **'Exception profile'**
  String get exceptionProfile;

  /// No description provided for @exceptionHelp.
  ///
  /// In en, this message translates to:
  /// **'This computer follows it whatever its room runs.'**
  String get exceptionHelp;

  /// No description provided for @noException.
  ///
  /// In en, this message translates to:
  /// **'No exception (follow the room)'**
  String get noException;

  /// No description provided for @exceptionRemoved.
  ///
  /// In en, this message translates to:
  /// **'Exception removed'**
  String get exceptionRemoved;

  /// No description provided for @exceptionSet.
  ///
  /// In en, this message translates to:
  /// **'Exception: {profile}'**
  String exceptionSet(String profile);

  /// No description provided for @revokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Revoke {computer}?'**
  String revokeTitle(String computer);

  /// No description provided for @revokeMessage.
  ///
  /// In en, this message translates to:
  /// **'The server forgets this computer and refuses its key. To bring it back, enroll it again with a new code.'**
  String get revokeMessage;

  /// No description provided for @revoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get revoke;

  /// No description provided for @revoked.
  ///
  /// In en, this message translates to:
  /// **'{computer} revoked'**
  String revoked(String computer);

  /// No description provided for @computerGone.
  ///
  /// In en, this message translates to:
  /// **'This computer is no longer here'**
  String get computerGone;

  /// No description provided for @revokeMenu.
  ///
  /// In en, this message translates to:
  /// **'Revoke…'**
  String get revokeMenu;

  /// No description provided for @localWhitelist.
  ///
  /// In en, this message translates to:
  /// **'Local whitelist'**
  String get localWhitelist;

  /// No description provided for @policy.
  ///
  /// In en, this message translates to:
  /// **'Policy'**
  String get policy;

  /// No description provided for @noExceptionShort.
  ///
  /// In en, this message translates to:
  /// **'None — follows the room'**
  String get noExceptionShort;

  /// No description provided for @runsNow.
  ///
  /// In en, this message translates to:
  /// **'Runs now'**
  String get runsNow;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @hostname.
  ///
  /// In en, this message translates to:
  /// **'Name on the computer'**
  String get hostname;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @agentVersion.
  ///
  /// In en, this message translates to:
  /// **'Agent version'**
  String get agentVersion;

  /// No description provided for @addresses.
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get addresses;

  /// No description provided for @lastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen'**
  String get lastSeen;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get now;

  /// No description provided for @id.
  ///
  /// In en, this message translates to:
  /// **'Id'**
  String get id;

  /// No description provided for @schoolDefault.
  ///
  /// In en, this message translates to:
  /// **'school default'**
  String get schoolDefault;

  /// No description provided for @exceptionCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 exception} other{{n} exceptions}}'**
  String exceptionCount(int n);

  /// No description provided for @profiles.
  ///
  /// In en, this message translates to:
  /// **'Profiles'**
  String get profiles;

  /// No description provided for @newProfile.
  ///
  /// In en, this message translates to:
  /// **'New profile'**
  String get newProfile;

  /// No description provided for @notUsed.
  ///
  /// In en, this message translates to:
  /// **'Not used'**
  String get notUsed;

  /// No description provided for @usedBy.
  ///
  /// In en, this message translates to:
  /// **'Used by {uses}'**
  String usedBy(String uses);

  /// No description provided for @profileCreated.
  ///
  /// In en, this message translates to:
  /// **'Profile {name} created'**
  String profileCreated(String name);

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved; computers using it get it now'**
  String get profileSaved;

  /// No description provided for @deleteProfileMessage.
  ///
  /// In en, this message translates to:
  /// **'A profile used by a room, a computer or as the school default cannot be deleted.'**
  String get deleteProfileMessage;

  /// No description provided for @discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardTitle;

  /// No description provided for @discardProfile.
  ///
  /// In en, this message translates to:
  /// **'The profile was not saved.'**
  String get discardProfile;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @whatItDoes.
  ///
  /// In en, this message translates to:
  /// **'What it does'**
  String get whatItDoes;

  /// No description provided for @modeBlacklistHelp.
  ///
  /// In en, this message translates to:
  /// **'Everything runs except the programs below.'**
  String get modeBlacklistHelp;

  /// No description provided for @modeWhitelistHelp.
  ///
  /// In en, this message translates to:
  /// **'Only the programs below (and the system) run.'**
  String get modeWhitelistHelp;

  /// No description provided for @modeFreeHelp.
  ///
  /// In en, this message translates to:
  /// **'Nothing is stopped.'**
  String get modeFreeHelp;

  /// No description provided for @programsTitle.
  ///
  /// In en, this message translates to:
  /// **'Programs'**
  String get programsTitle;

  /// No description provided for @emptyWhitelist.
  ///
  /// In en, this message translates to:
  /// **'Empty: only system programs will run.'**
  String get emptyWhitelist;

  /// No description provided for @emptyBlacklist.
  ///
  /// In en, this message translates to:
  /// **'Empty: nothing is blocked yet.'**
  String get emptyBlacklist;

  /// No description provided for @keptWhileFree.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{The listed program is kept but not used while the profile is free.} other{The {n} listed programs are kept but not used while the profile is free.}}'**
  String keptWhileFree(int n);

  /// No description provided for @addPrograms.
  ///
  /// In en, this message translates to:
  /// **'Add programs'**
  String get addPrograms;

  /// No description provided for @addProgramsHelp.
  ///
  /// In en, this message translates to:
  /// **'Executable names; several separated by commas'**
  String get addProgramsHelp;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @searchList.
  ///
  /// In en, this message translates to:
  /// **'Search the list'**
  String get searchList;

  /// No description provided for @noProgramsYet.
  ///
  /// In en, this message translates to:
  /// **'No programs yet.'**
  String get noProgramsYet;

  /// No description provided for @removeNamed.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeNamed(String name);

  /// No description provided for @users.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get users;

  /// No description provided for @newUser.
  ///
  /// In en, this message translates to:
  /// **'New user'**
  String get newUser;

  /// No description provided for @usersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the users'**
  String get usersLoadFailed;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'{login} (you)'**
  String you(String login);

  /// No description provided for @administrator.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get administrator;

  /// No description provided for @teacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get teacher;

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get admin;

  /// No description provided for @disabledMark.
  ///
  /// In en, this message translates to:
  /// **'disabled'**
  String get disabledMark;

  /// No description provided for @noRoomsMark.
  ///
  /// In en, this message translates to:
  /// **'no rooms'**
  String get noRoomsMark;

  /// No description provided for @userCreated.
  ///
  /// In en, this message translates to:
  /// **'User {login} created'**
  String userCreated(String login);

  /// No description provided for @disableTitle.
  ///
  /// In en, this message translates to:
  /// **'Disable {login}?'**
  String disableTitle(String login);

  /// No description provided for @disableMessage.
  ///
  /// In en, this message translates to:
  /// **'They are signed out everywhere and cannot sign in until enabled again.'**
  String get disableMessage;

  /// No description provided for @disable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get disable;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabled;

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get enabled;

  /// No description provided for @newPasswordFor.
  ///
  /// In en, this message translates to:
  /// **'New password for {login}'**
  String newPasswordFor(String login);

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @setPassword.
  ///
  /// In en, this message translates to:
  /// **'Set password'**
  String get setPassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get passwordChanged;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @roleChanged.
  ///
  /// In en, this message translates to:
  /// **'Role changed'**
  String get roleChanged;

  /// No description provided for @adminHelp.
  ///
  /// In en, this message translates to:
  /// **'Administrators see and change everything.'**
  String get adminHelp;

  /// No description provided for @teacherHelp.
  ///
  /// In en, this message translates to:
  /// **'Teachers see only their rooms and can switch their profile.'**
  String get teacherHelp;

  /// No description provided for @noRoomsYetDot.
  ///
  /// In en, this message translates to:
  /// **'No rooms yet.'**
  String get noRoomsYetDot;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @canSignIn.
  ///
  /// In en, this message translates to:
  /// **'Can sign in'**
  String get canSignIn;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @resetPasswordSelf.
  ///
  /// In en, this message translates to:
  /// **'Use \"Change password\" under More for your own'**
  String get resetPasswordSelf;

  /// No description provided for @resetPasswordHelp.
  ///
  /// In en, this message translates to:
  /// **'Signs them out everywhere'**
  String get resetPasswordHelp;

  /// No description provided for @replaceUnseenTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace an unseen list?'**
  String get replaceUnseenTitle;

  /// No description provided for @replaceUnseenMessage.
  ///
  /// In en, this message translates to:
  /// **'This computer has not reported its whitelist yet. Saving replaces whatever its whitelist.txt holds now.'**
  String get replaceUnseenMessage;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @discardWhitelist.
  ///
  /// In en, this message translates to:
  /// **'The whitelist was not saved.'**
  String get discardWhitelist;

  /// No description provided for @whitelistOf.
  ///
  /// In en, this message translates to:
  /// **'Whitelist · {computer}'**
  String whitelistOf(String computer);

  /// No description provided for @undoChanges.
  ///
  /// In en, this message translates to:
  /// **'Undo changes'**
  String get undoChanges;

  /// No description provided for @whitelistLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the whitelist'**
  String get whitelistLoadFailed;

  /// No description provided for @whitelistIntro.
  ///
  /// In en, this message translates to:
  /// **'Programs allowed on this computer on top of its profile\'s list, while it runs a profile that allows only listed programs. A program on a blocked list is still stopped.'**
  String get whitelistIntro;

  /// No description provided for @whitelistEmpty.
  ///
  /// In en, this message translates to:
  /// **'The whitelist is empty.'**
  String get whitelistEmpty;

  /// No description provided for @whitelistReported.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{The computer reported 1 program {ago}.} other{The computer reported {n} programs {ago}.}}'**
  String whitelistReported(int n, String ago);

  /// No description provided for @whitelistNotReportedYet.
  ///
  /// In en, this message translates to:
  /// **'The computer has not reported its whitelist yet.'**
  String get whitelistNotReportedYet;

  /// No description provided for @whitelistWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the computer to apply the change…'**
  String get whitelistWaiting;

  /// No description provided for @whitelistAgentOldLater.
  ///
  /// In en, this message translates to:
  /// **'Its agent is too old to change the whitelist; it applies after an update.'**
  String get whitelistAgentOldLater;

  /// No description provided for @whitelistOffline.
  ///
  /// In en, this message translates to:
  /// **'The computer is offline; it applies the change when it connects.'**
  String get whitelistOffline;

  /// No description provided for @whitelistAgentOld.
  ///
  /// In en, this message translates to:
  /// **'Its agent is too old to change the whitelist from here.'**
  String get whitelistAgentOld;

  /// No description provided for @whitelistError.
  ///
  /// In en, this message translates to:
  /// **'The computer could not apply the last change: {error}'**
  String whitelistError(String error);

  /// No description provided for @passwordChangedOthers.
  ///
  /// In en, this message translates to:
  /// **'Password changed; your other sessions were signed out'**
  String get passwordChangedOthers;

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutTitle;

  /// No description provided for @signOutMessage.
  ///
  /// In en, this message translates to:
  /// **'You will need your password to sign in again.'**
  String get signOutMessage;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @changeServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Change server?'**
  String get changeServerTitle;

  /// No description provided for @changeServerMessage.
  ///
  /// In en, this message translates to:
  /// **'You are signed out of this server.'**
  String get changeServerMessage;

  /// No description provided for @changeServer.
  ///
  /// In en, this message translates to:
  /// **'Change server'**
  String get changeServer;

  /// No description provided for @administration.
  ///
  /// In en, this message translates to:
  /// **'Administration'**
  String get administration;

  /// No description provided for @profilesHelp.
  ///
  /// In en, this message translates to:
  /// **'What each profile blocks or allows'**
  String get profilesHelp;

  /// No description provided for @usersHelp.
  ///
  /// In en, this message translates to:
  /// **'Teachers, administrators and their rooms'**
  String get usersHelp;

  /// No description provided for @addComputersHelp.
  ///
  /// In en, this message translates to:
  /// **'Enrollment codes and install commands'**
  String get addComputersHelp;

  /// No description provided for @consoles.
  ///
  /// In en, this message translates to:
  /// **'Consoles'**
  String get consoles;

  /// No description provided for @consolesHelp.
  ///
  /// In en, this message translates to:
  /// **'Consoles allowed to work without the server'**
  String get consolesHelp;

  /// No description provided for @serverSettings.
  ///
  /// In en, this message translates to:
  /// **'Server settings'**
  String get serverSettings;

  /// No description provided for @serverSettingsHelp.
  ///
  /// In en, this message translates to:
  /// **'School default profile, history kept, agent updates'**
  String get serverSettingsHelp;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @app.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get app;

  /// No description provided for @connection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get connection;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'Guardian for Android'**
  String get aboutApp;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String version(String version);

  /// No description provided for @newPasswordsDiffer.
  ///
  /// In en, this message translates to:
  /// **'The new passwords are not the same.'**
  String get newPasswordsDiffer;

  /// No description provided for @typeCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Type your current password.'**
  String get typeCurrentPassword;

  /// No description provided for @currentPasswordWrong.
  ///
  /// In en, this message translates to:
  /// **'The current password is wrong.'**
  String get currentPasswordWrong;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @newPasswordAgain.
  ///
  /// In en, this message translates to:
  /// **'New password again'**
  String get newPasswordAgain;

  /// No description provided for @daysRange.
  ///
  /// In en, this message translates to:
  /// **'1–3650 days'**
  String get daysRange;

  /// No description provided for @updatesStopped.
  ///
  /// In en, this message translates to:
  /// **'Agents are no longer asked to update'**
  String get updatesStopped;

  /// No description provided for @updatingTo.
  ///
  /// In en, this message translates to:
  /// **'Agents are updating to {version}'**
  String updatingTo(String version);

  /// No description provided for @serverCard.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get serverCard;

  /// No description provided for @serverVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String serverVersion(String version);

  /// No description provided for @serverAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available: {version}'**
  String serverAvailable(String version);

  /// No description provided for @serverNewest.
  ///
  /// In en, this message translates to:
  /// **'This is the newest version.'**
  String get serverNewest;

  /// No description provided for @serverManual.
  ///
  /// In en, this message translates to:
  /// **'This server cannot be updated from the app yet. Run this once on the server (Linux); from version 3.0.7 on, a button appears here.'**
  String get serverManual;

  /// No description provided for @serverCommand.
  ///
  /// In en, this message translates to:
  /// **'Command for the server'**
  String get serverCommand;

  /// No description provided for @updateServerTo.
  ///
  /// In en, this message translates to:
  /// **'Update the server to {version}'**
  String updateServerTo(String version);

  /// No description provided for @updateServerMessage.
  ///
  /// In en, this message translates to:
  /// **'The server restarts and cannot be reached for a moment; the computers keep their profile meanwhile. If the new version does not start, the old one comes back by itself.'**
  String get updateServerMessage;

  /// No description provided for @updateAction.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateAction;

  /// No description provided for @serverUpdateRequested.
  ///
  /// In en, this message translates to:
  /// **'Update to {version}: asked for…'**
  String serverUpdateRequested(String version);

  /// No description provided for @serverUpdateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Update to {version}: downloading…'**
  String serverUpdateDownloading(String version);

  /// No description provided for @serverUpdateStarting.
  ///
  /// In en, this message translates to:
  /// **'Update to {version}: restarting the server…'**
  String serverUpdateStarting(String version);

  /// No description provided for @serverUpdateDone.
  ///
  /// In en, this message translates to:
  /// **'Updated to {version}.'**
  String serverUpdateDone(String version);

  /// No description provided for @serverUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'The update to {version} failed: {error}'**
  String serverUpdateFailed(String version, String error);

  /// No description provided for @serverUpdateRolledBack.
  ///
  /// In en, this message translates to:
  /// **'Version {version} did not work, so the old one is back: {error}'**
  String serverUpdateRolledBack(String version, String error);

  /// No description provided for @agentUpdates.
  ///
  /// In en, this message translates to:
  /// **'Agent updates'**
  String get agentUpdates;

  /// No description provided for @agentsVersions.
  ///
  /// In en, this message translates to:
  /// **'Agents: {versions}'**
  String agentsVersions(String versions);

  /// No description provided for @versionOn.
  ///
  /// In en, this message translates to:
  /// **'{version} on {n}'**
  String versionOn(String version, int n);

  /// No description provided for @newestReleaseNone.
  ///
  /// In en, this message translates to:
  /// **'Newest release on GitHub: none with signed agent files yet'**
  String get newestReleaseNone;

  /// No description provided for @newestRelease.
  ///
  /// In en, this message translates to:
  /// **'Newest release on GitHub: {version}'**
  String newestRelease(String version);

  /// No description provided for @agentsAskedToRun.
  ///
  /// In en, this message translates to:
  /// **'Agents are asked to run {version}: online ones update now, the others when they connect.'**
  String agentsAskedToRun(String version);

  /// No description provided for @updateAllTo.
  ///
  /// In en, this message translates to:
  /// **'Update all agents to {version}'**
  String updateAllTo(String version);

  /// No description provided for @checkNow.
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get checkNow;

  /// No description provided for @stopUpdating.
  ///
  /// In en, this message translates to:
  /// **'Stop updating'**
  String get stopUpdating;

  /// No description provided for @settingsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the settings'**
  String get settingsLoadFailed;

  /// No description provided for @schoolDefaultProfile.
  ///
  /// In en, this message translates to:
  /// **'School default profile'**
  String get schoolDefaultProfile;

  /// No description provided for @schoolDefaultHelp.
  ///
  /// In en, this message translates to:
  /// **'For computers without a room and rooms without a profile.'**
  String get schoolDefaultHelp;

  /// No description provided for @keepHistory.
  ///
  /// In en, this message translates to:
  /// **'Keep history (days)'**
  String get keepHistory;

  /// No description provided for @keepHistoryHelp.
  ///
  /// In en, this message translates to:
  /// **'Stopped programs, commands and the audit log older than this are deleted'**
  String get keepHistoryHelp;

  /// No description provided for @revokeConsoleMessage.
  ///
  /// In en, this message translates to:
  /// **'This console can no longer switch rooms while the server is down.'**
  String get revokeConsoleMessage;

  /// No description provided for @consolesIntro.
  ///
  /// In en, this message translates to:
  /// **'An enrolled Guardian console can still switch room profiles over the school network while the server is down (local fallback mode). Enroll one from the console\'s \"Local fallback…\" window with a console code.'**
  String get consolesIntro;

  /// No description provided for @createConsoleCode.
  ///
  /// In en, this message translates to:
  /// **'Create console code'**
  String get createConsoleCode;

  /// No description provided for @consoleCodeUntil.
  ///
  /// In en, this message translates to:
  /// **'Console code · until {until}'**
  String consoleCodeUntil(String until);

  /// No description provided for @enrolled.
  ///
  /// In en, this message translates to:
  /// **'Enrolled'**
  String get enrolled;

  /// No description provided for @noConsoles.
  ///
  /// In en, this message translates to:
  /// **'No console is enrolled.'**
  String get noConsoles;

  /// No description provided for @consoleNumber.
  ///
  /// In en, this message translates to:
  /// **'Console #{id}'**
  String consoleNumber(String id);

  /// No description provided for @enrolledAgo.
  ///
  /// In en, this message translates to:
  /// **'Enrolled {ago}'**
  String enrolledAgo(String ago);

  /// No description provided for @openLinkOn.
  ///
  /// In en, this message translates to:
  /// **'Open a link on {room}'**
  String openLinkOn(String room);

  /// No description provided for @openLinkHelp.
  ///
  /// In en, this message translates to:
  /// **'It opens in the default browser of every computer where someone is signed in.'**
  String get openLinkHelp;

  /// No description provided for @link.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get link;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @linkOn.
  ///
  /// In en, this message translates to:
  /// **'Link on {room}'**
  String linkOn(String room);

  /// No description provided for @openedOnOf.
  ///
  /// In en, this message translates to:
  /// **'Opened on {ok} of {total}.'**
  String openedOnOf(int ok, int total);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @canStart.
  ///
  /// In en, this message translates to:
  /// **'{room}: computers can start'**
  String canStart(String room);

  /// No description provided for @shutDownTitle.
  ///
  /// In en, this message translates to:
  /// **'Shut down {room}?'**
  String shutDownTitle(String room);

  /// No description provided for @shutDownNow.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 online computer will power off now. Unsaved work on it is lost.} other{{n} online computers will power off now. Unsaved work on them is lost.}}'**
  String shutDownNow(int n);

  /// No description provided for @offlineSkipped.
  ///
  /// In en, this message translates to:
  /// **'{n} offline: skipped.'**
  String offlineSkipped(int n);

  /// No description provided for @keepOff.
  ///
  /// In en, this message translates to:
  /// **'Keep them off'**
  String get keepOff;

  /// No description provided for @keepOffHelp.
  ///
  /// In en, this message translates to:
  /// **'A computer started later shuts down again as soon as it reaches the server, until you let them start. Without internet it runs.'**
  String get keepOffHelp;

  /// No description provided for @shutDown.
  ///
  /// In en, this message translates to:
  /// **'Shut down'**
  String get shutDown;

  /// No description provided for @shuttingDownRoom.
  ///
  /// In en, this message translates to:
  /// **'Shutting down {room}'**
  String shuttingDownRoom(String room);

  /// No description provided for @shuttingDownOf.
  ///
  /// In en, this message translates to:
  /// **'{ok} of {total} shutting down.'**
  String shuttingDownOf(int ok, int total);

  /// No description provided for @worksOf.
  ///
  /// In en, this message translates to:
  /// **'Works of {room}'**
  String worksOf(String room);

  /// No description provided for @uploadedOf.
  ///
  /// In en, this message translates to:
  /// **'{ok} of {total} uploaded ({files, plural, =1{1 file} other{{files} files}}).'**
  String uploadedOf(int ok, int total, int files);

  /// No description provided for @windowsOnline.
  ///
  /// In en, this message translates to:
  /// **'Windows: command prompt or PowerShell opened as administrator'**
  String get windowsOnline;

  /// No description provided for @linuxOnline.
  ///
  /// In en, this message translates to:
  /// **'Linux: in a terminal'**
  String get linuxOnline;

  /// No description provided for @fromArchive.
  ///
  /// In en, this message translates to:
  /// **'Without internet: from the unpacked release archive'**
  String get fromArchive;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'es', 'ro', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'ro':
      return AppLocalizationsRo();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
