// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get appTitle => 'Guardian';

  @override
  String get periodHour => 'Ultima oră';

  @override
  String get periodToday => 'Azi';

  @override
  String get periodWeek => 'Ultimele 7 zile';

  @override
  String get periodAll => 'Tot ce s-a păstrat';

  @override
  String get today => 'Azi';

  @override
  String get yesterday => 'Ieri';

  @override
  String get agoNever => 'niciodată';

  @override
  String get agoJustNow => 'chiar acum';

  @override
  String agoMinutes(int n) {
    return 'acum $n min';
  }

  @override
  String agoHours(int n) {
    return 'acum $n h';
  }

  @override
  String agoDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'acum $n de zile',
      few: 'acum $n zile',
      one: 'acum o zi',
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
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n de zile',
      few: '$n zile',
      one: 'o zi',
    );
    return '$_temp0';
  }

  @override
  String get appNameEmpty => 'Scrieți numele unui program, de ex. chrome.exe';

  @override
  String atLeastChars(int n) {
    return 'Cel puțin $n caractere';
  }

  @override
  String atMostChars(int n) {
    return 'Cel mult $n de caractere';
  }

  @override
  String get appNameChars => 'Doar litere, cifre, spațiu, „.”, „_” și „-”';

  @override
  String get loginRules => '3–32 caractere: litere mici, cifre, „.”, „_”, „-”';

  @override
  String get resultShuttingDown => 'Se oprește';

  @override
  String get resultSent => 'Trimis…';

  @override
  String get resultOffline => 'Deconectat, sărit';

  @override
  String get resultTooOld => 'Agent prea vechi: actualizați-l';

  @override
  String get resultFailed => 'Eșuat';

  @override
  String resultFailedWith(String detail) {
    return 'Eșuat: $detail';
  }

  @override
  String get resultUnknown => 'Necunoscut';

  @override
  String get resultUploaded => 'Încărcat';

  @override
  String get resultUploading => 'Se încarcă…';

  @override
  String get resultNobody => 'Nu e nimeni autentificat';

  @override
  String get resultNothingNew => 'Nimic nou de încărcat';

  @override
  String resultFilesUploaded(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n de fișiere încărcate',
      few: '$n fișiere încărcate',
      one: '1 fișier încărcat',
    );
    return '$_temp0';
  }

  @override
  String get resultOpened => 'Deschis';

  @override
  String get resultOpening => 'Se deschide…';

  @override
  String get linkEmpty => 'Scrieți un link';

  @override
  String get linkScheme => 'Linkul trebuie să înceapă cu http:// sau https://';

  @override
  String get linkTooLong => 'Linkul este prea lung';

  @override
  String get linkInvalid => 'Linkul nu este o adresă web validă';

  @override
  String get errPinMismatch =>
      'Certificatul serverului nu se potrivește cu amprenta salvată. Dacă serverul a fost reinstalat, conectați-vă din nou pentru a avea încredere în noul certificat.';

  @override
  String get errSessionEnded => 'Sesiunea s-a încheiat. Autentificați-vă din nou.';

  @override
  String get errNotAllowed => 'Nu aveți voie să faceți asta.';

  @override
  String get errRefused => 'Serverul a refuzat cererea.';

  @override
  String get errTooMany => 'Prea multe încercări. Așteptați un minut și încercați din nou.';

  @override
  String get errTimeout => 'Serverul a răspuns prea greu.';

  @override
  String get errCertUntrusted => 'Certificatul serverului nu este de încredere.';

  @override
  String get errUnreachable =>
      'Serverul nu poate fi contactat. Verificați adresa și dacă telefonul este în rețeaua școlii.';

  @override
  String errCode(String code) {
    return 'Eroare $code';
  }

  @override
  String get errNotGuardian => 'Adresa a răspuns, dar nu cu conexiunea securizată Guardian.';

  @override
  String get errClosed => 'Serverul a închis conexiunea.';

  @override
  String get none => 'Niciunul';

  @override
  String get notInRoom => 'Fără sală';

  @override
  String profileNumber(String id) {
    return 'Profilul #$id';
  }

  @override
  String roomNumber(String id) {
    return 'Sala #$id';
  }

  @override
  String computerNumber(String id) {
    return 'Calculatorul #$id';
  }

  @override
  String programCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n de programe',
      few: '$n programe',
      one: '1 program',
    );
    return '$_temp0';
  }

  @override
  String get modeFree => 'Rulează orice program';

  @override
  String get modeBlacklist => 'Blochează programele din listă';

  @override
  String get modeWhitelist => 'Permite doar programele din listă';

  @override
  String get modeBlacklistShort => 'Listă blocată';

  @override
  String get modeWhitelistShort => 'Listă permisă';

  @override
  String get online => 'Conectat';

  @override
  String get neverConnected => 'Nu s-a conectat niciodată';

  @override
  String offlineSince(String ago) {
    return 'Deconectat · $ago';
  }

  @override
  String reconnecting(int n) {
    return 'Reconectare… (încercarea $n). Se arată ultima stare.';
  }

  @override
  String connecting(int n) {
    return 'Conectare… (încercarea $n)';
  }

  @override
  String get retry => 'Reîncearcă';

  @override
  String get no => 'Nu';

  @override
  String get save => 'Salvează';

  @override
  String get cancel => 'Anulează';

  @override
  String get copy => 'Copiază';

  @override
  String get copied => 'Copiat';

  @override
  String get copyServerAddress => 'Copiază adresa serverului';

  @override
  String get copyCertificate => 'Copiază amprenta certificatului';

  @override
  String get navRooms => 'Săli';

  @override
  String get navStopped => 'Oprite';

  @override
  String get stoppedPrograms => 'Programe oprite';

  @override
  String get navComputers => 'Calculatoare';

  @override
  String get navMore => 'Mai mult';

  @override
  String get connectTagline => 'Programele de pe calculatoarele clasei, din telefon';

  @override
  String get connectHttpsOnly => 'Guardian folosește întotdeauna https://';

  @override
  String get connectAddressHint =>
      'Scrieți adresa serverului, de ex. 192.168.1.10 sau https://server:8443';

  @override
  String get connectPinFormat => 'Amprenta are 64 de cifre hexazecimale (SHA-256).';

  @override
  String connectOtherCert(String pin) {
    return 'Serverul a răspuns cu alt certificat:\n$pin';
  }

  @override
  String get trustTitle => 'Aveți încredere în acest server?';

  @override
  String trustOwnCert(String url) {
    return '$url folosește propriul certificat. Amprenta lui este:';
  }

  @override
  String get trustCompare =>
      'Comparați-o cu „Certificate SHA-256” din consola Guardian (Settings sau Connection info…). Telefonul o reține și refuză mai târziu orice alt certificat.';

  @override
  String get trust => 'Am încredere';

  @override
  String get connectTitle => 'Conectare la serverul școlii';

  @override
  String get serverAddress => 'Adresa serverului';

  @override
  String get serverAddressExample => '192.168.1.10 sau https://server:8443';

  @override
  String get serverPortDefault => 'Portul 8443 dacă nu se dă altul';

  @override
  String get havePin => 'Am amprenta certificatului';

  @override
  String get pinOptional => 'Certificate SHA-256 (opțional)';

  @override
  String get pinOptionalHelp => 'Lăsați gol pentru a o vedea și confirma la conectare';

  @override
  String get continueButton => 'Continuă';

  @override
  String get typeLogin => 'Scrieți numele de utilizator.';

  @override
  String get typePassword => 'Scrieți parola.';

  @override
  String get typeBootstrapCode => 'Scrieți codul din jurnalul serverului.';

  @override
  String get passwordsDiffer => 'Parolele nu sunt la fel.';

  @override
  String get bootstrapCodeWrong => 'Codul este greșit sau a fost deja folosit.';

  @override
  String get wrongLogin => 'Nume de utilizator sau parolă greșite.';

  @override
  String get certTrustedByPhone => 'Certificat de încredere pentru telefon';

  @override
  String fingerprintShort(String start) {
    return 'Amprenta $start…';
  }

  @override
  String get change => 'Schimbă';

  @override
  String get createAdmin => 'Creați administratorul';

  @override
  String get signIn => 'Autentificare';

  @override
  String get createAdminHelp => 'Doar pe un server nou: codul unic este în jurnalul lui.';

  @override
  String get bootstrapCode => 'Cod de pornire';

  @override
  String get login => 'Utilizator';

  @override
  String get password => 'Parolă';

  @override
  String get showPassword => 'Arată parola';

  @override
  String get hidePassword => 'Ascunde parola';

  @override
  String get passwordAgain => 'Parola din nou';

  @override
  String get createAndSignIn => 'Creează și autentifică';

  @override
  String get haveAccount => 'Am deja un cont';

  @override
  String get newServer => 'Server nou? Creați administratorul';

  @override
  String get languageTitle => 'Limba';

  @override
  String get languagePhone => 'Limba telefonului';

  @override
  String get addComputers => 'Adaugă calculatoare';

  @override
  String get enrollIntro =>
      'Creați un cod, apoi rulați comanda pe fiecare calculator al elevilor: descarcă agentul de pe GitHub și îl instalează.';

  @override
  String get room => 'Sală';

  @override
  String get noRoom => 'Fără sală';

  @override
  String get wholeRoom => 'Toată sala';

  @override
  String get oneComputer => 'Un calculator';

  @override
  String codeForRoom(int n, String duration) {
    return 'Până la $n calculatoare, valabil $duration.';
  }

  @override
  String codeForOne(String duration) {
    return 'Un calculator, valabil $duration.';
  }

  @override
  String get createCode => 'Creează cod';

  @override
  String get createAnotherCode => 'Creează alt cod';

  @override
  String get code => 'Cod';

  @override
  String codeSummary(String room, int uses, String until) {
    String _temp0 = intl.Intl.pluralLogic(
      uses,
      locale: localeName,
      other: 'până la $uses de calculatoare',
      few: 'până la $uses calculatoare',
      one: 'un calculator',
    );
    return '$room · $_temp0 · până la $until';
  }

  @override
  String get windowsFolder => 'Windows (dosarul agent-windows)';

  @override
  String get linuxFolder => 'Linux (dosarul agent-linux)';

  @override
  String get certSha256 => 'Certificate SHA-256';

  @override
  String get newRoom => 'Sală nouă';

  @override
  String get noRoomsYet => 'Încă nu sunt săli';

  @override
  String get noRoomsAdmin => 'Creați o sală, apoi adăugați calculatoarele ei cu un cod de sală.';

  @override
  String get noRoomsTeacher => 'Cereți unui administrator să vă dea o sală.';

  @override
  String get keptOff => 'Ținute oprite';

  @override
  String get noComputers => 'Niciun calculator';

  @override
  String onlineOf(int online, int total) {
    return '$online din $total conectate';
  }

  @override
  String get switchProfile => 'Schimbă';

  @override
  String get unassignedHelp => 'Urmează profilul implicit al școlii sau propria excepție.';

  @override
  String profileFor(String room) {
    return 'Profil pentru $room';
  }

  @override
  String get freeTitle => 'Le lăsați să ruleze orice?';

  @override
  String freeMessage(int n, String room) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Toate cele $n de calculatoare din $room vor rula orice program. Continuați?',
      few: 'Toate cele $n calculatoare din $room vor rula orice program. Continuați?',
      one: 'Calculatorul din $room va rula orice program. Continuați?',
    );
    return '$_temp0';
  }

  @override
  String switchTo(String profile) {
    return 'Treci la $profile';
  }

  @override
  String get name => 'Nume';

  @override
  String get create => 'Creează';

  @override
  String roomCreated(String name) {
    return 'Sala $name a fost creată';
  }

  @override
  String get typeName => 'Scrieți un nume';

  @override
  String get renameRoom => 'Redenumește sala';

  @override
  String get renamed => 'Redenumit';

  @override
  String deleteNamed(String name) {
    return 'Ștergeți $name?';
  }

  @override
  String get deleteRoomMessage =>
      'Calculatoarele ei continuă să funcționeze, fără sală: urmează profilul implicit al școlii până le puneți în altă sală.';

  @override
  String get delete => 'Șterge';

  @override
  String deletedNamed(String name) {
    return '$name a fost șters';
  }

  @override
  String get rename => 'Redenumește';

  @override
  String get deleteRoom => 'Șterge sala';

  @override
  String get roomGone => 'Această sală nu mai există';

  @override
  String get keptOffBanner =>
      'Ținute oprite: un calculator pornit aici se oprește imediat ce ajunge la server.';

  @override
  String get letThemStart => 'Lasă-le să pornească';

  @override
  String get activeProfile => 'Profil activ';

  @override
  String get openLink => 'Deschide link';

  @override
  String get collectWorks => 'Colectează lucrările';

  @override
  String get shutDownAll => 'Oprește toate';

  @override
  String get noComputersHere => 'Încă nu sunt calculatoare aici';

  @override
  String get noComputersHereHelp =>
      'Calculatoarele se adaugă cu un cod de sală din „Adaugă calculatoare”.';

  @override
  String profileException(String profile) {
    return '$profile (excepție)';
  }

  @override
  String get allRooms => 'Toate sălile';

  @override
  String get computer => 'Calculator';

  @override
  String get allComputers => 'Toate calculatoarele';

  @override
  String get period => 'Perioadă';

  @override
  String get unknownUser => 'utilizator necunoscut';

  @override
  String closedTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'închis de $n de ori',
      few: 'închis de $n ori',
      one: 'închis o dată',
    );
    return '$_temp0';
  }

  @override
  String inWhitelistOf(String computer) {
    return 'În lista albă a lui $computer';
  }

  @override
  String allowOn(String computer) {
    return 'Permite pe $computer';
  }

  @override
  String get allowOnHelp =>
      'Îl adaugă în lista albă locală a acestui calculator. Ajută doar cât timp rulează un profil care permite programele din listă.';

  @override
  String inProfile(String profile) {
    return 'În profilul $profile';
  }

  @override
  String allowInProfile(String profile) {
    return 'Permite în profilul $profile';
  }

  @override
  String get stoppedByBlacklist =>
      'A fost oprit pentru că e în lista blocată. Scoateți-l din profil ca să-l permiteți.';

  @override
  String get profileRunsAnything => 'Acest profil rulează orice.';

  @override
  String onlyComputer(String computer) {
    return 'Doar $computer';
  }

  @override
  String profileUse(String profile) {
    return 'Îl primește fiecare calculator care folosește $profile.';
  }

  @override
  String profileUseNow(String profile, String rooms) {
    return 'Îl primește fiecare calculator care folosește $profile (acum: $rooms).';
  }

  @override
  String badWhitelistName(String program) {
    return '„$program” nu este un nume pe care îl poate conține o listă albă.';
  }

  @override
  String whitelistNotReported(String computer) {
    return '$computer nu și-a raportat încă lista albă (agent prea vechi sau niciodată conectat), așa că nu poate fi schimbată în siguranță.';
  }

  @override
  String alreadyInWhitelist(String program, String computer) {
    return '$program este deja în lista albă a lui $computer';
  }

  @override
  String allowedOn(String program, String computer) {
    return '$program permis pe $computer';
  }

  @override
  String allowedOnLater(String program, String computer) {
    return '$program permis pe $computer; se aplică atunci când calculatorul se conectează';
  }

  @override
  String get profileGone => 'Profilul nu mai există.';

  @override
  String badProfileName(String program) {
    return '„$program” nu este un nume pe care îl poate conține un profil.';
  }

  @override
  String profileNotWhitelist(String profile) {
    return '$profile nu mai permite doar programele din listă.';
  }

  @override
  String alreadyInProfile(String program, String profile) {
    return '$program este deja în $profile';
  }

  @override
  String allowedIn(String program, String profile) {
    return '$program permis în $profile';
  }

  @override
  String stoppedOn(String computer) {
    return 'Oprite pe $computer';
  }

  @override
  String stoppedIn(String room) {
    return 'Oprite · $room';
  }

  @override
  String get refresh => 'Reîmprospătează';

  @override
  String get loadFailed => 'Lista nu a putut fi încărcată';

  @override
  String get tryAgain => 'Încearcă din nou';

  @override
  String get nothingStopped => 'Nu s-a oprit nimic';

  @override
  String nothingStoppedIn(String period) {
    return '$period: niciun program nu a fost închis aici.';
  }

  @override
  String newestRowsOnly(int n) {
    return 'Se arată doar cele mai noi $n rânduri.';
  }

  @override
  String get allowedMark => 'permis';

  @override
  String get startsClosedHelp =>
      'Porniri închise (închiderile la mai puțin de 3 s una de alta contează o dată)';

  @override
  String get searchComputers => 'Căutați după nume sau adresă';

  @override
  String get clear => 'Șterge';

  @override
  String onlineCount(int online, int total) {
    return 'Conectate ($online/$total)';
  }

  @override
  String get noComputersYet => 'Încă nu sunt calculatoare';

  @override
  String get noComputersYetHelp =>
      'Instalați agentul pe un calculator al elevilor cu un cod din „Adaugă calculatoare”.';

  @override
  String get noComputerMatches => 'Niciun calculator nu se potrivește';

  @override
  String get renameComputer => 'Redenumește calculatorul';

  @override
  String roomOf(String computer) {
    return 'Sala lui $computer';
  }

  @override
  String movedTo(String room) {
    return 'Mutat în $room';
  }

  @override
  String get exceptionProfile => 'Profil de excepție';

  @override
  String get exceptionHelp => 'Acest calculator îl urmează orice ar rula sala lui.';

  @override
  String get noException => 'Fără excepție (urmează sala)';

  @override
  String get exceptionRemoved => 'Excepția a fost scoasă';

  @override
  String exceptionSet(String profile) {
    return 'Excepție: $profile';
  }

  @override
  String revokeTitle(String computer) {
    return 'Revocați $computer?';
  }

  @override
  String get revokeMessage =>
      'Serverul uită acest calculator și îi refuză cheia. Pentru a-l readuce, înrolați-l din nou cu un cod nou.';

  @override
  String get revoke => 'Revocă';

  @override
  String revoked(String computer) {
    return '$computer a fost revocat';
  }

  @override
  String get computerGone => 'Acest calculator nu mai este aici';

  @override
  String get revokeMenu => 'Revocă…';

  @override
  String get localWhitelist => 'Lista albă locală';

  @override
  String get policy => 'Reguli';

  @override
  String get noExceptionShort => 'Niciuna — urmează sala';

  @override
  String get runsNow => 'Rulează acum';

  @override
  String get details => 'Detalii';

  @override
  String get hostname => 'Numele pe calculator';

  @override
  String get system => 'Sistem';

  @override
  String get agentVersion => 'Versiunea agentului';

  @override
  String get addresses => 'Adrese';

  @override
  String get lastSeen => 'Văzut ultima dată';

  @override
  String get now => 'Acum';

  @override
  String get id => 'Id';

  @override
  String get schoolDefault => 'implicitul școlii';

  @override
  String exceptionCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n de excepții',
      few: '$n excepții',
      one: '1 excepție',
    );
    return '$_temp0';
  }

  @override
  String get profiles => 'Profiluri';

  @override
  String get newProfile => 'Profil nou';

  @override
  String get notUsed => 'Nefolosit';

  @override
  String usedBy(String uses) {
    return 'Folosit de $uses';
  }

  @override
  String profileCreated(String name) {
    return 'Profilul $name a fost creat';
  }

  @override
  String get profileSaved => 'Salvat; calculatoarele care îl folosesc îl primesc acum';

  @override
  String get deleteProfileMessage =>
      'Un profil folosit de o sală, de un calculator sau ca implicit al școlii nu poate fi șters.';

  @override
  String get discardTitle => 'Renunțați la modificări?';

  @override
  String get discardProfile => 'Profilul nu a fost salvat.';

  @override
  String get discard => 'Renunță';

  @override
  String get whatItDoes => 'Ce face';

  @override
  String get modeBlacklistHelp => 'Rulează totul, în afară de programele de mai jos.';

  @override
  String get modeWhitelistHelp => 'Rulează doar programele de mai jos (și sistemul).';

  @override
  String get modeFreeHelp => 'Nu se oprește nimic.';

  @override
  String get programsTitle => 'Programe';

  @override
  String get emptyWhitelist => 'Goală: vor rula doar programele sistemului.';

  @override
  String get emptyBlacklist => 'Goală: încă nu se blochează nimic.';

  @override
  String keptWhileFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Cele $n de programe din listă se păstrează, dar nu se folosesc cât profilul este liber.',
      few: 'Cele $n programe din listă se păstrează, dar nu se folosesc cât profilul este liber.',
      one: 'Programul din listă se păstrează, dar nu se folosește cât profilul este liber.',
    );
    return '$_temp0';
  }

  @override
  String get addPrograms => 'Adaugă programe';

  @override
  String get addProgramsHelp => 'Numele executabilelor; mai multe separate prin virgulă';

  @override
  String get add => 'Adaugă';

  @override
  String get searchList => 'Căutați în listă';

  @override
  String get noProgramsYet => 'Încă nu sunt programe.';

  @override
  String removeNamed(String name) {
    return 'Scoate $name';
  }

  @override
  String get users => 'Utilizatori';

  @override
  String get newUser => 'Utilizator nou';

  @override
  String get usersLoadFailed => 'Utilizatorii nu au putut fi încărcați';

  @override
  String you(String login) {
    return '$login (dvs.)';
  }

  @override
  String get administrator => 'Administrator';

  @override
  String get teacher => 'Profesor';

  @override
  String get admin => 'Admin';

  @override
  String get disabledMark => 'dezactivat';

  @override
  String get noRoomsMark => 'fără săli';

  @override
  String userCreated(String login) {
    return 'Utilizatorul $login a fost creat';
  }

  @override
  String disableTitle(String login) {
    return 'Dezactivați $login?';
  }

  @override
  String get disableMessage =>
      'Este deconectat peste tot și nu se poate autentifica până nu este activat din nou.';

  @override
  String get disable => 'Dezactivează';

  @override
  String get disabled => 'Dezactivat';

  @override
  String get enabled => 'Activat';

  @override
  String newPasswordFor(String login) {
    return 'Parolă nouă pentru $login';
  }

  @override
  String get newPassword => 'Parola nouă';

  @override
  String get setPassword => 'Setează parola';

  @override
  String get passwordChanged => 'Parola a fost schimbată';

  @override
  String get role => 'Rol';

  @override
  String get roleChanged => 'Rolul a fost schimbat';

  @override
  String get adminHelp => 'Administratorii văd și schimbă totul.';

  @override
  String get teacherHelp => 'Profesorii văd doar sălile lor și le pot schimba profilul.';

  @override
  String get noRoomsYetDot => 'Încă nu sunt săli.';

  @override
  String get account => 'Cont';

  @override
  String get canSignIn => 'Se poate autentifica';

  @override
  String get active => 'Activ';

  @override
  String get resetPassword => 'Resetează parola';

  @override
  String get resetPasswordSelf => 'Pentru parola dvs. folosiți „Schimbă parola” din Mai mult';

  @override
  String get resetPasswordHelp => 'Îl deconectează peste tot';

  @override
  String get replaceUnseenTitle => 'Înlocuiți o listă nevăzută?';

  @override
  String get replaceUnseenMessage =>
      'Acest calculator nu și-a raportat încă lista albă. Salvarea înlocuiește tot ce conține acum fișierul lui whitelist.txt.';

  @override
  String get replace => 'Înlocuiește';

  @override
  String get saved => 'Salvat';

  @override
  String get discardWhitelist => 'Lista albă nu a fost salvată.';

  @override
  String whitelistOf(String computer) {
    return 'Lista albă · $computer';
  }

  @override
  String get undoChanges => 'Anulează modificările';

  @override
  String get whitelistLoadFailed => 'Lista albă nu a putut fi încărcată';

  @override
  String get whitelistIntro =>
      'Programe permise pe acest calculator în plus față de lista profilului, cât timp rulează un profil care permite doar programele din listă. Un program din lista blocată este oprit oricum.';

  @override
  String get whitelistEmpty => 'Lista albă este goală.';

  @override
  String whitelistReported(int n, String ago) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Calculatorul a raportat $n de programe $ago.',
      few: 'Calculatorul a raportat $n programe $ago.',
      one: 'Calculatorul a raportat 1 program $ago.',
    );
    return '$_temp0';
  }

  @override
  String get whitelistNotReportedYet => 'Calculatorul nu și-a raportat încă lista albă.';

  @override
  String get whitelistWaiting => 'Se așteaptă ca calculatorul să aplice modificarea…';

  @override
  String get whitelistAgentOldLater =>
      'Agentul lui este prea vechi pentru a schimba lista albă; se aplică după o actualizare.';

  @override
  String get whitelistOffline =>
      'Calculatorul este deconectat; aplică modificarea când se conectează.';

  @override
  String get whitelistAgentOld =>
      'Agentul lui este prea vechi pentru a schimba lista albă de aici.';

  @override
  String whitelistError(String error) {
    return 'Calculatorul nu a putut aplica ultima modificare: $error';
  }

  @override
  String get passwordChangedOthers =>
      'Parola a fost schimbată; celelalte sesiuni ale dvs. au fost deconectate';

  @override
  String get signOutTitle => 'Vă deconectați?';

  @override
  String get signOutMessage => 'Veți avea nevoie de parolă pentru a vă autentifica din nou.';

  @override
  String get signOut => 'Deconectare';

  @override
  String get changeServerTitle => 'Schimbați serverul?';

  @override
  String get changeServerMessage => 'Veți fi deconectat de la acest server.';

  @override
  String get changeServer => 'Schimbă serverul';

  @override
  String get administration => 'Administrare';

  @override
  String get profilesHelp => 'Ce blochează sau permite fiecare profil';

  @override
  String get usersHelp => 'Profesori, administratori și sălile lor';

  @override
  String get addComputersHelp => 'Coduri de înrolare și comenzi de instalare';

  @override
  String get consoles => 'Console';

  @override
  String get consolesHelp => 'Consolele care pot lucra fără server';

  @override
  String get serverSettings => 'Setările serverului';

  @override
  String get serverSettingsHelp =>
      'Profilul implicit al școlii, istoricul păstrat, actualizarea agenților';

  @override
  String get changePassword => 'Schimbă parola';

  @override
  String get app => 'Aplicația';

  @override
  String get connection => 'Conexiune';

  @override
  String get aboutApp => 'Guardian pentru Android';

  @override
  String version(String version) {
    return 'Versiunea $version';
  }

  @override
  String get newPasswordsDiffer => 'Parolele noi nu sunt la fel.';

  @override
  String get typeCurrentPassword => 'Scrieți parola actuală.';

  @override
  String get currentPasswordWrong => 'Parola actuală este greșită.';

  @override
  String get currentPassword => 'Parola actuală';

  @override
  String get newPasswordAgain => 'Parola nouă din nou';

  @override
  String get daysRange => '1–3650 de zile';

  @override
  String get updatesStopped => 'Agenților nu li se mai cere să se actualizeze';

  @override
  String updatingTo(String version) {
    return 'Agenții se actualizează la $version';
  }

  @override
  String get serverCard => 'Server';

  @override
  String serverVersion(String version) {
    return 'Versiunea $version';
  }

  @override
  String serverAvailable(String version) {
    return 'Disponibilă: $version';
  }

  @override
  String get serverNewest => 'Este cea mai nouă versiune.';

  @override
  String get serverManual =>
      'Serverul nu poate fi actualizat încă din aplicație. Rulează o dată comanda pe server (Linux); de la versiunea 3.0.7, butonul apare aici.';

  @override
  String get serverCommand => 'Comanda pentru server';

  @override
  String updateServerTo(String version) {
    return 'Actualizează serverul la $version';
  }

  @override
  String get updateServerMessage =>
      'Serverul repornește și nu răspunde câteva momente; calculatoarele își păstrează profilul între timp. Dacă versiunea nouă nu pornește, cea veche revine singură.';

  @override
  String get updateAction => 'Actualizează';

  @override
  String serverUpdateRequested(String version) {
    return 'Actualizare la $version: cerută…';
  }

  @override
  String serverUpdateDownloading(String version) {
    return 'Actualizare la $version: se descarcă…';
  }

  @override
  String serverUpdateStarting(String version) {
    return 'Actualizare la $version: serverul repornește…';
  }

  @override
  String serverUpdateDone(String version) {
    return 'Actualizat la $version.';
  }

  @override
  String serverUpdateFailed(String version, String error) {
    return 'Actualizarea la $version a eșuat: $error';
  }

  @override
  String serverUpdateRolledBack(String version, String error) {
    return 'Versiunea $version nu a funcționat, așa că a revenit cea veche: $error';
  }

  @override
  String get agentUpdates => 'Actualizarea agenților';

  @override
  String agentsVersions(String versions) {
    return 'Agenți: $versions';
  }

  @override
  String versionOn(String version, int n) {
    return '$version pe $n';
  }

  @override
  String get newestReleaseNone =>
      'Cea mai nouă versiune pe GitHub: încă niciuna cu fișiere de agent semnate';

  @override
  String newestRelease(String version) {
    return 'Cea mai nouă versiune pe GitHub: $version';
  }

  @override
  String agentsAskedToRun(String version) {
    return 'Agenților li se cere să ruleze $version: cei conectați se actualizează acum, ceilalți când se conectează.';
  }

  @override
  String updateAllTo(String version) {
    return 'Actualizează toți agenții la $version';
  }

  @override
  String get checkNow => 'Verifică acum';

  @override
  String get stopUpdating => 'Oprește actualizarea';

  @override
  String get settingsLoadFailed => 'Setările nu au putut fi încărcate';

  @override
  String get schoolDefaultProfile => 'Profilul implicit al școlii';

  @override
  String get schoolDefaultHelp => 'Pentru calculatoarele fără sală și sălile fără profil.';

  @override
  String get keepHistory => 'Păstrează istoricul (zile)';

  @override
  String get keepHistoryHelp =>
      'Programele oprite, comenzile și jurnalul de audit mai vechi de atât se șterg';

  @override
  String get revokeConsoleMessage =>
      'Această consolă nu mai poate schimba sălile cât serverul nu funcționează.';

  @override
  String get consolesIntro =>
      'O consolă Guardian înrolată poate schimba profilurile sălilor prin rețeaua școlii și cât serverul nu funcționează (modul local). Înrolați una din fereastra „Local fallback…” a consolei, cu un cod de consolă.';

  @override
  String get createConsoleCode => 'Creează cod de consolă';

  @override
  String consoleCodeUntil(String until) {
    return 'Cod de consolă · până la $until';
  }

  @override
  String get enrolled => 'Înrolate';

  @override
  String get noConsoles => 'Nicio consolă nu este înrolată.';

  @override
  String consoleNumber(String id) {
    return 'Consola #$id';
  }

  @override
  String enrolledAgo(String ago) {
    return 'Înrolată $ago';
  }

  @override
  String openLinkOn(String room) {
    return 'Deschide un link în $room';
  }

  @override
  String get openLinkHelp =>
      'Se deschide în browserul implicit al fiecărui calculator pe care este cineva autentificat.';

  @override
  String get link => 'Link';

  @override
  String get open => 'Deschide';

  @override
  String linkOn(String room) {
    return 'Link în $room';
  }

  @override
  String openedOnOf(int ok, int total) {
    return 'Deschis pe $ok din $total.';
  }

  @override
  String get close => 'Închide';

  @override
  String canStart(String room) {
    return '$room: calculatoarele pot porni';
  }

  @override
  String shutDownTitle(String room) {
    return 'Opriți $room?';
  }

  @override
  String shutDownNow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n de calculatoare conectate se vor opri acum. Lucrul nesalvat pe ele se pierde.',
      few: '$n calculatoare conectate se vor opri acum. Lucrul nesalvat pe ele se pierde.',
      one: '1 calculator conectat se va opri acum. Lucrul nesalvat pe el se pierde.',
    );
    return '$_temp0';
  }

  @override
  String offlineSkipped(int n) {
    return '$n deconectate: sărite.';
  }

  @override
  String get keepOff => 'Ține-le oprite';

  @override
  String get keepOffHelp =>
      'Un calculator pornit mai târziu se oprește din nou imediat ce ajunge la server, până le lăsați să pornească. Fără internet funcționează.';

  @override
  String get shutDown => 'Oprește';

  @override
  String shuttingDownRoom(String room) {
    return 'Se oprește $room';
  }

  @override
  String shuttingDownOf(int ok, int total) {
    return '$ok din $total se opresc.';
  }

  @override
  String worksOf(String room) {
    return 'Lucrările din $room';
  }

  @override
  String uploadedOf(int ok, int total, int files) {
    String _temp0 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: '$files de fișiere',
      few: '$files fișiere',
      one: '1 fișier',
    );
    return '$ok din $total încărcate ($_temp0).';
  }

  @override
  String get windowsOnline => 'Windows: linie de comandă sau PowerShell deschise ca administrator';

  @override
  String get linuxOnline => 'Linux: într-un terminal';

  @override
  String get fromArchive => 'Fără internet: din arhiva versiunii, dezarhivată';
}
