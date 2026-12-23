// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Guardian';

  @override
  String get periodHour => 'Letzte Stunde';

  @override
  String get periodToday => 'Heute';

  @override
  String get periodWeek => 'Letzte 7 Tage';

  @override
  String get periodAll => 'Alles Gespeicherte';

  @override
  String get today => 'Heute';

  @override
  String get yesterday => 'Gestern';

  @override
  String get agoNever => 'nie';

  @override
  String get agoJustNow => 'gerade eben';

  @override
  String agoMinutes(int n) {
    return 'vor $n Min.';
  }

  @override
  String agoHours(int n) {
    return 'vor $n Std.';
  }

  @override
  String agoDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'vor $n Tagen',
      one: 'vor 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int n) {
    return '$n Min.';
  }

  @override
  String durationHours(int n) {
    return '$n Std.';
  }

  @override
  String durationDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n Tage', one: '1 Tag');
    return '$_temp0';
  }

  @override
  String get appNameEmpty => 'Geben Sie einen Programmnamen ein, z. B. chrome.exe';

  @override
  String atLeastChars(int n) {
    return 'Mindestens $n Zeichen';
  }

  @override
  String atMostChars(int n) {
    return 'Höchstens $n Zeichen';
  }

  @override
  String get appNameChars => 'Nur Buchstaben, Ziffern, Leerzeichen, „.“, „_“ und „-“';

  @override
  String get loginRules => '3–32 Zeichen: Kleinbuchstaben, Ziffern, „.“, „_“, „-“';

  @override
  String get resultShuttingDown => 'Wird heruntergefahren';

  @override
  String get resultSent => 'Gesendet…';

  @override
  String get resultOffline => 'Offline, übersprungen';

  @override
  String get resultTooOld => 'Agent zu alt: bitte aktualisieren';

  @override
  String get resultFailed => 'Fehlgeschlagen';

  @override
  String resultFailedWith(String detail) {
    return 'Fehlgeschlagen: $detail';
  }

  @override
  String get resultUnknown => 'Unbekannt';

  @override
  String get resultUploaded => 'Hochgeladen';

  @override
  String get resultUploading => 'Wird hochgeladen…';

  @override
  String get resultNobody => 'Niemand angemeldet';

  @override
  String get resultNothingNew => 'Nichts Neues zum Hochladen';

  @override
  String resultFilesUploaded(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Dateien hochgeladen',
      one: '1 Datei hochgeladen',
    );
    return '$_temp0';
  }

  @override
  String get resultOpened => 'Geöffnet';

  @override
  String get resultOpening => 'Wird geöffnet…';

  @override
  String get linkEmpty => 'Geben Sie einen Link ein';

  @override
  String get linkScheme => 'Der Link muss mit http:// oder https:// beginnen';

  @override
  String get linkTooLong => 'Der Link ist zu lang';

  @override
  String get linkInvalid => 'Der Link ist keine gültige Webadresse';

  @override
  String get errPinMismatch =>
      'Das Zertifikat des Servers passt nicht zum gespeicherten Fingerabdruck. Wenn der Server neu installiert wurde, verbinden Sie sich erneut, um seinem neuen Zertifikat zu vertrauen.';

  @override
  String get errSessionEnded => 'Ihre Sitzung ist abgelaufen. Melden Sie sich erneut an.';

  @override
  String get errNotAllowed => 'Das dürfen Sie nicht.';

  @override
  String get errRefused => 'Der Server hat die Anfrage abgelehnt.';

  @override
  String get errTooMany => 'Zu viele Versuche. Warten Sie eine Minute und versuchen Sie es erneut.';

  @override
  String get errTimeout => 'Der Server hat zu lange nicht geantwortet.';

  @override
  String get errCertUntrusted => 'Dem Zertifikat des Servers wird nicht vertraut.';

  @override
  String get errUnreachable =>
      'Der Server ist nicht erreichbar. Prüfen Sie die Adresse und ob das Telefon im Schulnetz ist.';

  @override
  String errCode(String code) {
    return 'Fehler $code';
  }

  @override
  String get errNotGuardian =>
      'Die Adresse hat geantwortet, aber nicht mit der sicheren Verbindung von Guardian.';

  @override
  String get errClosed => 'Der Server hat die Verbindung geschlossen.';

  @override
  String get none => 'Keins';

  @override
  String get notInRoom => 'Ohne Raum';

  @override
  String profileNumber(String id) {
    return 'Profil #$id';
  }

  @override
  String roomNumber(String id) {
    return 'Raum #$id';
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
      other: '$n Programme',
      one: '1 Programm',
    );
    return '$_temp0';
  }

  @override
  String get modeFree => 'Jedes Programm läuft';

  @override
  String get modeBlacklist => 'Sperrt die Programme der Liste';

  @override
  String get modeWhitelist => 'Erlaubt nur die Programme der Liste';

  @override
  String get modeBlacklistShort => 'Sperrliste';

  @override
  String get modeWhitelistShort => 'Erlaubt-Liste';

  @override
  String get online => 'Online';

  @override
  String get neverConnected => 'Nie verbunden';

  @override
  String offlineSince(String ago) {
    return 'Offline · $ago';
  }

  @override
  String reconnecting(int n) {
    return 'Neu verbinden… (Versuch $n). Der letzte Stand wird angezeigt.';
  }

  @override
  String connecting(int n) {
    return 'Verbinden… (Versuch $n)';
  }

  @override
  String get retry => 'Wiederholen';

  @override
  String get no => 'Nein';

  @override
  String get save => 'Speichern';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get copy => 'Kopieren';

  @override
  String get copied => 'Kopiert';

  @override
  String get copyServerAddress => 'Serveradresse kopieren';

  @override
  String get copyCertificate => 'Zertifikat-Fingerabdruck kopieren';

  @override
  String get navRooms => 'Räume';

  @override
  String get navStopped => 'Beendet';

  @override
  String get stoppedPrograms => 'Beendete Programme';

  @override
  String get navComputers => 'Computer';

  @override
  String get navMore => 'Mehr';

  @override
  String get connectTagline => 'Die Programme auf den Computern der Klasse, vom Telefon aus';

  @override
  String get connectHttpsOnly => 'Guardian verwendet immer https://';

  @override
  String get connectAddressHint =>
      'Geben Sie die Serveradresse ein, z. B. 192.168.1.10 oder https://server:8443';

  @override
  String get connectPinFormat => 'Der Fingerabdruck besteht aus 64 Hexadezimalziffern (SHA-256).';

  @override
  String connectOtherCert(String pin) {
    return 'Der Server hat mit einem anderen Zertifikat geantwortet:\n$pin';
  }

  @override
  String get trustTitle => 'Diesem Server vertrauen?';

  @override
  String trustOwnCert(String url) {
    return '$url verwendet ein eigenes Zertifikat. Sein Fingerabdruck ist:';
  }

  @override
  String get trustCompare =>
      'Vergleichen Sie ihn mit „Certificate SHA-256“ in der Guardian-Konsole (Settings oder Connection info…). Das Telefon merkt ihn sich und lehnt später jedes andere Zertifikat ab.';

  @override
  String get trust => 'Vertrauen';

  @override
  String get connectTitle => 'Mit dem Schulserver verbinden';

  @override
  String get serverAddress => 'Serveradresse';

  @override
  String get serverAddressExample => '192.168.1.10 oder https://server:8443';

  @override
  String get serverPortDefault => 'Port 8443, wenn keiner angegeben ist';

  @override
  String get havePin => 'Ich habe den Fingerabdruck des Zertifikats';

  @override
  String get pinOptional => 'Certificate SHA-256 (optional)';

  @override
  String get pinOptionalHelp => 'Leer lassen, um ihn beim Verbinden zu sehen und zu bestätigen';

  @override
  String get continueButton => 'Weiter';

  @override
  String get typeLogin => 'Geben Sie Ihren Benutzernamen ein.';

  @override
  String get typePassword => 'Geben Sie Ihr Passwort ein.';

  @override
  String get typeBootstrapCode => 'Geben Sie den Code aus dem Serverprotokoll ein.';

  @override
  String get passwordsDiffer => 'Die Passwörter stimmen nicht überein.';

  @override
  String get bootstrapCodeWrong => 'Der Code ist falsch oder wurde schon verwendet.';

  @override
  String get wrongLogin => 'Benutzername oder Passwort falsch.';

  @override
  String get certTrustedByPhone => 'Zertifikat, dem das Telefon vertraut';

  @override
  String fingerprintShort(String start) {
    return 'Fingerabdruck $start…';
  }

  @override
  String get change => 'Ändern';

  @override
  String get createAdmin => 'Administrator anlegen';

  @override
  String get signIn => 'Anmelden';

  @override
  String get createAdminHelp =>
      'Nur auf einem neuen Server: Der Einmalcode steht in seinem Protokoll.';

  @override
  String get bootstrapCode => 'Startcode';

  @override
  String get login => 'Benutzername';

  @override
  String get password => 'Passwort';

  @override
  String get showPassword => 'Passwort anzeigen';

  @override
  String get hidePassword => 'Passwort verbergen';

  @override
  String get passwordAgain => 'Passwort wiederholen';

  @override
  String get createAndSignIn => 'Anlegen und anmelden';

  @override
  String get haveAccount => 'Ich habe schon ein Konto';

  @override
  String get newServer => 'Neuer Server? Administrator anlegen';

  @override
  String get languageTitle => 'Sprache';

  @override
  String get languagePhone => 'Sprache des Telefons';

  @override
  String get addComputers => 'Computer hinzufügen';

  @override
  String get enrollIntro =>
      'Erstellen Sie einen Code und führen Sie den Befehl auf jedem Schülercomputer aus: Er lädt den Agenten von GitHub herunter und installiert ihn.';

  @override
  String get room => 'Raum';

  @override
  String get noRoom => 'Kein Raum';

  @override
  String get wholeRoom => 'Ganzer Raum';

  @override
  String get oneComputer => 'Ein Computer';

  @override
  String codeForRoom(int n, String duration) {
    return 'Bis zu $n Computer, gültig $duration.';
  }

  @override
  String codeForOne(String duration) {
    return 'Ein Computer, gültig $duration.';
  }

  @override
  String get createCode => 'Code erstellen';

  @override
  String get createAnotherCode => 'Weiteren Code erstellen';

  @override
  String get code => 'Code';

  @override
  String codeSummary(String room, int uses, String until) {
    String _temp0 = intl.Intl.pluralLogic(
      uses,
      locale: localeName,
      other: 'bis zu $uses Computer',
      one: 'ein Computer',
    );
    return '$room · $_temp0 · bis $until';
  }

  @override
  String get windowsFolder => 'Windows (Ordner agent-windows)';

  @override
  String get linuxFolder => 'Linux (Ordner agent-linux)';

  @override
  String get certSha256 => 'Certificate SHA-256';

  @override
  String get newRoom => 'Neuer Raum';

  @override
  String get noRoomsYet => 'Noch keine Räume';

  @override
  String get noRoomsAdmin =>
      'Legen Sie einen Raum an und fügen Sie seine Computer mit einem Raumcode hinzu.';

  @override
  String get noRoomsTeacher => 'Bitten Sie einen Administrator, Ihnen einen Raum zuzuweisen.';

  @override
  String get keptOff => 'Ausgeschaltet gehalten';

  @override
  String get noComputers => 'Keine Computer';

  @override
  String onlineOf(int online, int total) {
    return '$online von $total online';
  }

  @override
  String get switchProfile => 'Wechseln';

  @override
  String get unassignedHelp =>
      'Sie folgen dem Standardprofil der Schule oder ihrer eigenen Ausnahme.';

  @override
  String profileFor(String room) {
    return 'Profil für $room';
  }

  @override
  String get freeTitle => 'Alles ausführen lassen?';

  @override
  String freeMessage(int n, String room) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Alle $n Computer in $room führen jedes Programm aus. Fortfahren?',
      one: 'Der Computer in $room führt jedes Programm aus. Fortfahren?',
    );
    return '$_temp0';
  }

  @override
  String switchTo(String profile) {
    return 'Zu $profile wechseln';
  }

  @override
  String get name => 'Name';

  @override
  String get create => 'Anlegen';

  @override
  String roomCreated(String name) {
    return 'Raum $name angelegt';
  }

  @override
  String get typeName => 'Geben Sie einen Namen ein';

  @override
  String get renameRoom => 'Raum umbenennen';

  @override
  String get renamed => 'Umbenannt';

  @override
  String deleteNamed(String name) {
    return '$name löschen?';
  }

  @override
  String get deleteRoomMessage =>
      'Seine Computer laufen ohne Raum weiter: Sie folgen dem Standardprofil der Schule, bis Sie sie in einen anderen Raum verschieben.';

  @override
  String get delete => 'Löschen';

  @override
  String deletedNamed(String name) {
    return '$name gelöscht';
  }

  @override
  String get rename => 'Umbenennen';

  @override
  String get deleteRoom => 'Raum löschen';

  @override
  String get roomGone => 'Diesen Raum gibt es nicht mehr';

  @override
  String get keptOffBanner =>
      'Ausgeschaltet gehalten: Ein hier gestarteter Computer fährt herunter, sobald er den Server erreicht.';

  @override
  String get letThemStart => 'Starten erlauben';

  @override
  String get activeProfile => 'Aktives Profil';

  @override
  String get openLink => 'Link öffnen';

  @override
  String get collectWorks => 'Arbeiten einsammeln';

  @override
  String get shutDownAll => 'Alle herunterfahren';

  @override
  String get noComputersHere => 'Hier sind noch keine Computer';

  @override
  String get noComputersHereHelp =>
      'Computer kommen mit einem Raumcode aus „Computer hinzufügen“ dazu.';

  @override
  String profileException(String profile) {
    return '$profile (Ausnahme)';
  }

  @override
  String get allRooms => 'Alle Räume';

  @override
  String get computer => 'Computer';

  @override
  String get allComputers => 'Alle Computer';

  @override
  String get period => 'Zeitraum';

  @override
  String get unknownUser => 'unbekannter Benutzer';

  @override
  String closedTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n-mal beendet',
      one: 'einmal beendet',
    );
    return '$_temp0';
  }

  @override
  String inWhitelistOf(String computer) {
    return 'In der Whitelist von $computer';
  }

  @override
  String allowOn(String computer) {
    return 'Auf $computer erlauben';
  }

  @override
  String get allowOnHelp =>
      'Fügt es der lokalen Whitelist dieses Computers hinzu. Hilft nur, solange er ein Profil verwendet, das die Programme der Liste erlaubt.';

  @override
  String inProfile(String profile) {
    return 'Im Profil $profile';
  }

  @override
  String allowInProfile(String profile) {
    return 'Im Profil $profile erlauben';
  }

  @override
  String get stoppedByBlacklist =>
      'Es wurde beendet, weil es auf der Sperrliste steht. Entfernen Sie es aus dem Profil, um es zu erlauben.';

  @override
  String get profileRunsAnything => 'Dieses Profil führt alles aus.';

  @override
  String onlyComputer(String computer) {
    return 'Nur $computer';
  }

  @override
  String profileUse(String profile) {
    return 'Jeder Computer mit $profile erhält es.';
  }

  @override
  String profileUseNow(String profile, String rooms) {
    return 'Jeder Computer mit $profile erhält es (jetzt: $rooms).';
  }

  @override
  String badWhitelistName(String program) {
    return '„$program“ ist kein gültiger Name für eine Whitelist.';
  }

  @override
  String whitelistNotReported(String computer) {
    return '$computer hat seine Whitelist noch nicht gemeldet (Agent zu alt oder nie verbunden), daher kann sie nicht sicher geändert werden.';
  }

  @override
  String alreadyInWhitelist(String program, String computer) {
    return '$program ist schon in der Whitelist von $computer';
  }

  @override
  String allowedOn(String program, String computer) {
    return '$program auf $computer erlaubt';
  }

  @override
  String allowedOnLater(String program, String computer) {
    return '$program auf $computer erlaubt; es gilt, sobald sich der Computer verbindet';
  }

  @override
  String get profileGone => 'Das Profil gibt es nicht mehr.';

  @override
  String badProfileName(String program) {
    return '„$program“ ist kein gültiger Name für ein Profil.';
  }

  @override
  String profileNotWhitelist(String profile) {
    return '$profile erlaubt nicht mehr nur die Programme der Liste.';
  }

  @override
  String alreadyInProfile(String program, String profile) {
    return '$program ist schon in $profile';
  }

  @override
  String allowedIn(String program, String profile) {
    return '$program in $profile erlaubt';
  }

  @override
  String stoppedOn(String computer) {
    return 'Beendet auf $computer';
  }

  @override
  String stoppedIn(String room) {
    return 'Beendet · $room';
  }

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get loadFailed => 'Die Liste konnte nicht geladen werden';

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String get nothingStopped => 'Nichts wurde beendet';

  @override
  String nothingStoppedIn(String period) {
    return '$period: Hier wurde kein Programm beendet.';
  }

  @override
  String newestRowsOnly(int n) {
    return 'Nur die neuesten $n Zeilen werden angezeigt.';
  }

  @override
  String get allowedMark => 'erlaubt';

  @override
  String get startsClosedHelp =>
      'Beendete Starts (Beendigungen weniger als 3 s auseinander zählen einmal)';

  @override
  String get searchComputers => 'Nach Name oder Adresse suchen';

  @override
  String get clear => 'Leeren';

  @override
  String onlineCount(int online, int total) {
    return 'Online ($online/$total)';
  }

  @override
  String get noComputersYet => 'Noch keine Computer';

  @override
  String get noComputersYetHelp =>
      'Installieren Sie den Agenten auf einem Schülercomputer mit einem Code aus „Computer hinzufügen“.';

  @override
  String get noComputerMatches => 'Kein Computer passt';

  @override
  String get renameComputer => 'Computer umbenennen';

  @override
  String roomOf(String computer) {
    return 'Raum von $computer';
  }

  @override
  String movedTo(String room) {
    return 'Nach $room verschoben';
  }

  @override
  String get exceptionProfile => 'Ausnahmeprofil';

  @override
  String get exceptionHelp => 'Dieser Computer folgt ihm, egal was sein Raum verwendet.';

  @override
  String get noException => 'Keine Ausnahme (dem Raum folgen)';

  @override
  String get exceptionRemoved => 'Ausnahme entfernt';

  @override
  String exceptionSet(String profile) {
    return 'Ausnahme: $profile';
  }

  @override
  String revokeTitle(String computer) {
    return '$computer widerrufen?';
  }

  @override
  String get revokeMessage =>
      'Der Server vergisst diesen Computer und lehnt seinen Schlüssel ab. Um ihn zurückzuholen, registrieren Sie ihn erneut mit einem neuen Code.';

  @override
  String get revoke => 'Widerrufen';

  @override
  String revoked(String computer) {
    return '$computer widerrufen';
  }

  @override
  String get computerGone => 'Dieser Computer ist nicht mehr da';

  @override
  String get revokeMenu => 'Widerrufen…';

  @override
  String get localWhitelist => 'Lokale Whitelist';

  @override
  String get policy => 'Regeln';

  @override
  String get noExceptionShort => 'Keine — folgt dem Raum';

  @override
  String get runsNow => 'Gilt jetzt';

  @override
  String get details => 'Details';

  @override
  String get hostname => 'Name auf dem Computer';

  @override
  String get system => 'System';

  @override
  String get agentVersion => 'Agent-Version';

  @override
  String get addresses => 'Adressen';

  @override
  String get lastSeen => 'Zuletzt gesehen';

  @override
  String get now => 'Jetzt';

  @override
  String get id => 'Id';

  @override
  String get schoolDefault => 'Standard der Schule';

  @override
  String exceptionCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Ausnahmen',
      one: '1 Ausnahme',
    );
    return '$_temp0';
  }

  @override
  String get profiles => 'Profile';

  @override
  String get newProfile => 'Neues Profil';

  @override
  String get notUsed => 'Nicht verwendet';

  @override
  String usedBy(String uses) {
    return 'Verwendet von $uses';
  }

  @override
  String profileCreated(String name) {
    return 'Profil $name angelegt';
  }

  @override
  String get profileSaved => 'Gespeichert; Computer mit diesem Profil erhalten es jetzt';

  @override
  String get deleteProfileMessage =>
      'Ein Profil, das ein Raum, ein Computer oder die Schule als Standard verwendet, kann nicht gelöscht werden.';

  @override
  String get discardTitle => 'Änderungen verwerfen?';

  @override
  String get discardProfile => 'Das Profil wurde nicht gespeichert.';

  @override
  String get discard => 'Verwerfen';

  @override
  String get whatItDoes => 'Was es tut';

  @override
  String get modeBlacklistHelp => 'Alles läuft außer den Programmen unten.';

  @override
  String get modeWhitelistHelp => 'Nur die Programme unten (und das System) laufen.';

  @override
  String get modeFreeHelp => 'Nichts wird beendet.';

  @override
  String get programsTitle => 'Programme';

  @override
  String get emptyWhitelist => 'Leer: Nur Systemprogramme laufen.';

  @override
  String get emptyBlacklist => 'Leer: Noch wird nichts gesperrt.';

  @override
  String keptWhileFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Die $n Programme der Liste bleiben erhalten, werden aber nicht verwendet, solange das Profil frei ist.',
      one:
          'Das Programm der Liste bleibt erhalten, wird aber nicht verwendet, solange das Profil frei ist.',
    );
    return '$_temp0';
  }

  @override
  String get addPrograms => 'Programme hinzufügen';

  @override
  String get addProgramsHelp => 'Namen der ausführbaren Dateien; mehrere durch Kommas getrennt';

  @override
  String get add => 'Hinzufügen';

  @override
  String get searchList => 'Liste durchsuchen';

  @override
  String get noProgramsYet => 'Noch keine Programme.';

  @override
  String removeNamed(String name) {
    return '$name entfernen';
  }

  @override
  String get users => 'Benutzer';

  @override
  String get newUser => 'Neuer Benutzer';

  @override
  String get usersLoadFailed => 'Die Benutzer konnten nicht geladen werden';

  @override
  String you(String login) {
    return '$login (Sie)';
  }

  @override
  String get administrator => 'Administrator';

  @override
  String get teacher => 'Lehrkraft';

  @override
  String get admin => 'Admin';

  @override
  String get disabledMark => 'deaktiviert';

  @override
  String get noRoomsMark => 'keine Räume';

  @override
  String userCreated(String login) {
    return 'Benutzer $login angelegt';
  }

  @override
  String disableTitle(String login) {
    return '$login deaktivieren?';
  }

  @override
  String get disableMessage =>
      'Alle Sitzungen werden beendet, und eine Anmeldung ist erst nach erneuter Aktivierung möglich.';

  @override
  String get disable => 'Deaktivieren';

  @override
  String get disabled => 'Deaktiviert';

  @override
  String get enabled => 'Aktiviert';

  @override
  String newPasswordFor(String login) {
    return 'Neues Passwort für $login';
  }

  @override
  String get newPassword => 'Neues Passwort';

  @override
  String get setPassword => 'Passwort festlegen';

  @override
  String get passwordChanged => 'Passwort geändert';

  @override
  String get role => 'Rolle';

  @override
  String get roleChanged => 'Rolle geändert';

  @override
  String get adminHelp => 'Administratoren sehen und ändern alles.';

  @override
  String get teacherHelp => 'Lehrkräfte sehen nur ihre Räume und können deren Profil wechseln.';

  @override
  String get noRoomsYetDot => 'Noch keine Räume.';

  @override
  String get account => 'Konto';

  @override
  String get canSignIn => 'Darf sich anmelden';

  @override
  String get active => 'Aktiv';

  @override
  String get resetPassword => 'Passwort zurücksetzen';

  @override
  String get resetPasswordSelf => 'Für Ihr eigenes Passwort „Passwort ändern“ unter Mehr verwenden';

  @override
  String get resetPasswordHelp => 'Beendet alle Sitzungen';

  @override
  String get replaceUnseenTitle => 'Unbekannte Liste ersetzen?';

  @override
  String get replaceUnseenMessage =>
      'Dieser Computer hat seine Whitelist noch nicht gemeldet. Speichern ersetzt alles, was seine whitelist.txt jetzt enthält.';

  @override
  String get replace => 'Ersetzen';

  @override
  String get saved => 'Gespeichert';

  @override
  String get discardWhitelist => 'Die Whitelist wurde nicht gespeichert.';

  @override
  String whitelistOf(String computer) {
    return 'Whitelist · $computer';
  }

  @override
  String get undoChanges => 'Änderungen zurücknehmen';

  @override
  String get whitelistLoadFailed => 'Die Whitelist konnte nicht geladen werden';

  @override
  String get whitelistIntro =>
      'Programme, die auf diesem Computer zusätzlich zur Liste seines Profils erlaubt sind, solange er ein Profil verwendet, das nur die Programme der Liste erlaubt. Ein Programm auf der Sperrliste wird trotzdem beendet.';

  @override
  String get whitelistEmpty => 'Die Whitelist ist leer.';

  @override
  String whitelistReported(int n, String ago) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Der Computer hat $ago $n Programme gemeldet.',
      one: 'Der Computer hat $ago 1 Programm gemeldet.',
    );
    return '$_temp0';
  }

  @override
  String get whitelistNotReportedYet => 'Der Computer hat seine Whitelist noch nicht gemeldet.';

  @override
  String get whitelistWaiting => 'Warten, bis der Computer die Änderung übernimmt…';

  @override
  String get whitelistAgentOldLater =>
      'Sein Agent ist zu alt, um die Whitelist zu ändern; sie gilt nach einer Aktualisierung.';

  @override
  String get whitelistOffline =>
      'Der Computer ist offline; er übernimmt die Änderung, sobald er sich verbindet.';

  @override
  String get whitelistAgentOld => 'Sein Agent ist zu alt, um die Whitelist von hier aus zu ändern.';

  @override
  String whitelistError(String error) {
    return 'Der Computer konnte die letzte Änderung nicht übernehmen: $error';
  }

  @override
  String get passwordChangedOthers => 'Passwort geändert; Ihre anderen Sitzungen wurden beendet';

  @override
  String get signOutTitle => 'Abmelden?';

  @override
  String get signOutMessage => 'Zum erneuten Anmelden brauchen Sie Ihr Passwort.';

  @override
  String get signOut => 'Abmelden';

  @override
  String get changeServerTitle => 'Server wechseln?';

  @override
  String get changeServerMessage => 'Sie werden von diesem Server abgemeldet.';

  @override
  String get changeServer => 'Server wechseln';

  @override
  String get administration => 'Verwaltung';

  @override
  String get profilesHelp => 'Was jedes Profil sperrt oder erlaubt';

  @override
  String get usersHelp => 'Lehrkräfte, Administratoren und ihre Räume';

  @override
  String get addComputersHelp => 'Registrierungscodes und Installationsbefehle';

  @override
  String get consoles => 'Konsolen';

  @override
  String get consolesHelp => 'Konsolen, die ohne den Server arbeiten dürfen';

  @override
  String get serverSettings => 'Servereinstellungen';

  @override
  String get serverSettingsHelp =>
      'Standardprofil der Schule, Aufbewahrung des Verlaufs, Agent-Aktualisierungen';

  @override
  String get changePassword => 'Passwort ändern';

  @override
  String get app => 'App';

  @override
  String get connection => 'Verbindung';

  @override
  String get aboutApp => 'Guardian für Android';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get newPasswordsDiffer => 'Die neuen Passwörter stimmen nicht überein.';

  @override
  String get typeCurrentPassword => 'Geben Sie Ihr aktuelles Passwort ein.';

  @override
  String get currentPasswordWrong => 'Das aktuelle Passwort ist falsch.';

  @override
  String get currentPassword => 'Aktuelles Passwort';

  @override
  String get newPasswordAgain => 'Neues Passwort wiederholen';

  @override
  String get daysRange => '1–3650 Tage';

  @override
  String get updatesStopped => 'Agenten werden nicht mehr zur Aktualisierung aufgefordert';

  @override
  String updatingTo(String version) {
    return 'Agenten werden auf $version aktualisiert';
  }

  @override
  String get serverCard => 'Server';

  @override
  String serverVersion(String version) {
    return 'Version $version';
  }

  @override
  String serverAvailable(String version) {
    return 'Verfügbar: $version';
  }

  @override
  String get serverNewest => 'Das ist die neueste Version.';

  @override
  String get serverManual =>
      'Dieser Server lässt sich noch nicht aus der App aktualisieren. Führe dies einmal auf dem Server aus (Linux); ab Version 3.0.7 erscheint die Schaltfläche hier.';

  @override
  String get serverCommand => 'Befehl für den Server';

  @override
  String updateServerTo(String version) {
    return 'Server auf $version aktualisieren';
  }

  @override
  String get updateServerMessage =>
      'Der Server startet neu und ist kurz nicht erreichbar; die Computer behalten ihr Profil. Startet die neue Version nicht, kehrt die alte von selbst zurück.';

  @override
  String get updateAction => 'Aktualisieren';

  @override
  String serverUpdateRequested(String version) {
    return 'Aktualisierung auf $version: angefordert…';
  }

  @override
  String serverUpdateDownloading(String version) {
    return 'Aktualisierung auf $version: wird heruntergeladen…';
  }

  @override
  String serverUpdateStarting(String version) {
    return 'Aktualisierung auf $version: Server startet neu…';
  }

  @override
  String serverUpdateDone(String version) {
    return 'Auf $version aktualisiert.';
  }

  @override
  String serverUpdateFailed(String version, String error) {
    return 'Aktualisierung auf $version fehlgeschlagen: $error';
  }

  @override
  String serverUpdateRolledBack(String version, String error) {
    return 'Version $version lief nicht, die alte ist wieder da: $error';
  }

  @override
  String get agentUpdates => 'Agent-Aktualisierungen';

  @override
  String agentsVersions(String versions) {
    return 'Agenten: $versions';
  }

  @override
  String versionOn(String version, int n) {
    return '$version auf $n';
  }

  @override
  String get newestReleaseNone =>
      'Neuestes Release auf GitHub: noch keins mit signierten Agent-Dateien';

  @override
  String newestRelease(String version) {
    return 'Neuestes Release auf GitHub: $version';
  }

  @override
  String agentsAskedToRun(String version) {
    return 'Agenten sollen $version verwenden: Die Online-Agenten aktualisieren jetzt, die anderen beim Verbinden.';
  }

  @override
  String updateAllTo(String version) {
    return 'Alle Agenten auf $version aktualisieren';
  }

  @override
  String get checkNow => 'Jetzt prüfen';

  @override
  String get stopUpdating => 'Aktualisierung stoppen';

  @override
  String get settingsLoadFailed => 'Die Einstellungen konnten nicht geladen werden';

  @override
  String get schoolDefaultProfile => 'Standardprofil der Schule';

  @override
  String get schoolDefaultHelp => 'Für Computer ohne Raum und Räume ohne Profil.';

  @override
  String get keepHistory => 'Verlauf aufbewahren (Tage)';

  @override
  String get keepHistoryHelp =>
      'Ältere beendete Programme, Befehle und das Audit-Protokoll werden gelöscht';

  @override
  String get revokeConsoleMessage =>
      'Diese Konsole kann keine Räume mehr umschalten, solange der Server ausgefallen ist.';

  @override
  String get consolesIntro =>
      'Eine registrierte Guardian-Konsole kann Raumprofile über das Schulnetz umschalten, auch wenn der Server ausgefallen ist (lokaler Modus). Registrieren Sie eine im Fenster „Local fallback…“ der Konsole mit einem Konsolencode.';

  @override
  String get createConsoleCode => 'Konsolencode erstellen';

  @override
  String consoleCodeUntil(String until) {
    return 'Konsolencode · bis $until';
  }

  @override
  String get enrolled => 'Registriert';

  @override
  String get noConsoles => 'Keine Konsole registriert.';

  @override
  String consoleNumber(String id) {
    return 'Konsole #$id';
  }

  @override
  String enrolledAgo(String ago) {
    return 'Registriert $ago';
  }

  @override
  String openLinkOn(String room) {
    return 'Link in $room öffnen';
  }

  @override
  String get openLinkHelp =>
      'Er öffnet sich im Standardbrowser jedes Computers, an dem jemand angemeldet ist.';

  @override
  String get link => 'Link';

  @override
  String get open => 'Öffnen';

  @override
  String linkOn(String room) {
    return 'Link in $room';
  }

  @override
  String openedOnOf(int ok, int total) {
    return 'Auf $ok von $total geöffnet.';
  }

  @override
  String get close => 'Schließen';

  @override
  String canStart(String room) {
    return '$room: Computer dürfen starten';
  }

  @override
  String shutDownTitle(String room) {
    return '$room herunterfahren?';
  }

  @override
  String shutDownNow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n Computer online werden jetzt ausgeschaltet. Ungespeicherte Arbeit darauf geht verloren.',
      one:
          '1 Computer online wird jetzt ausgeschaltet. Ungespeicherte Arbeit darauf geht verloren.',
    );
    return '$_temp0';
  }

  @override
  String offlineSkipped(int n) {
    return '$n offline: übersprungen.';
  }

  @override
  String get keepOff => 'Ausgeschaltet halten';

  @override
  String get keepOffHelp =>
      'Ein später gestarteter Computer fährt wieder herunter, sobald er den Server erreicht, bis Sie das Starten erlauben. Ohne Internet läuft er.';

  @override
  String get shutDown => 'Herunterfahren';

  @override
  String shuttingDownRoom(String room) {
    return '$room wird heruntergefahren';
  }

  @override
  String shuttingDownOf(int ok, int total) {
    return '$ok von $total fahren herunter.';
  }

  @override
  String worksOf(String room) {
    return 'Arbeiten aus $room';
  }

  @override
  String uploadedOf(int ok, int total, int files) {
    String _temp0 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: '$files Dateien',
      one: '1 Datei',
    );
    return '$ok von $total hochgeladen ($_temp0).';
  }

  @override
  String get windowsOnline => 'Windows: Eingabeaufforderung oder PowerShell als Administrator';

  @override
  String get linuxOnline => 'Linux: in einem Terminal';

  @override
  String get fromArchive => 'Ohne Internet: aus dem entpackten Release-Archiv';
}
