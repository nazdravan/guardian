// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Guardian';

  @override
  String get periodHour => 'Последний час';

  @override
  String get periodToday => 'Сегодня';

  @override
  String get periodWeek => 'Последние 7 дней';

  @override
  String get periodAll => 'Всё сохранённое';

  @override
  String get today => 'Сегодня';

  @override
  String get yesterday => 'Вчера';

  @override
  String get agoNever => 'никогда';

  @override
  String get agoJustNow => 'только что';

  @override
  String agoMinutes(int n) {
    return '$n мин назад';
  }

  @override
  String agoHours(int n) {
    return '$n ч назад';
  }

  @override
  String agoDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n дня назад',
      many: '$n дней назад',
      few: '$n дня назад',
      one: '$n день назад',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int n) {
    return '$n мин';
  }

  @override
  String durationHours(int n) {
    return '$n ч';
  }

  @override
  String durationDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n дня',
      many: '$n дней',
      few: '$n дня',
      one: '$n день',
    );
    return '$_temp0';
  }

  @override
  String get appNameEmpty => 'Введите имя программы, например chrome.exe';

  @override
  String atLeastChars(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Не меньше $n символов',
      many: 'Не меньше $n символов',
      few: 'Не меньше $n символов',
      one: 'Не меньше $n символа',
    );
    return '$_temp0';
  }

  @override
  String atMostChars(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Не больше $n символов',
      many: 'Не больше $n символов',
      few: 'Не больше $n символов',
      one: 'Не больше $n символа',
    );
    return '$_temp0';
  }

  @override
  String get appNameChars => 'Только буквы, цифры, пробел, «.», «_» и «-»';

  @override
  String get loginRules => '3–32 символа: строчные буквы, цифры, «.», «_», «-»';

  @override
  String get resultShuttingDown => 'Выключается';

  @override
  String get resultSent => 'Отправлено…';

  @override
  String get resultOffline => 'Не в сети, пропущен';

  @override
  String get resultTooOld => 'Агент устарел: обновите его';

  @override
  String get resultFailed => 'Ошибка';

  @override
  String resultFailedWith(String detail) {
    return 'Ошибка: $detail';
  }

  @override
  String get resultUnknown => 'Неизвестно';

  @override
  String get resultUploaded => 'Загружено';

  @override
  String get resultUploading => 'Загрузка…';

  @override
  String get resultNobody => 'Никто не вошёл';

  @override
  String get resultNothingNew => 'Нечего загружать';

  @override
  String resultFilesUploaded(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Загружено $n файла',
      many: 'Загружено $n файлов',
      few: 'Загружено $n файла',
      one: 'Загружен $n файл',
    );
    return '$_temp0';
  }

  @override
  String get resultOpened => 'Открыто';

  @override
  String get resultOpening => 'Открывается…';

  @override
  String get linkEmpty => 'Введите ссылку';

  @override
  String get linkScheme => 'Ссылка должна начинаться с http:// или https://';

  @override
  String get linkTooLong => 'Ссылка слишком длинная';

  @override
  String get linkInvalid => 'Ссылка не является правильным веб-адресом';

  @override
  String get errPinMismatch =>
      'Сертификат сервера не совпадает с сохранённым отпечатком. Если сервер переустановили, подключитесь заново, чтобы доверять его новому сертификату.';

  @override
  String get errSessionEnded => 'Сеанс завершён. Войдите снова.';

  @override
  String get errNotAllowed => 'Вам это не разрешено.';

  @override
  String get errRefused => 'Сервер отклонил запрос.';

  @override
  String get errTooMany => 'Слишком много попыток. Подождите минуту и попробуйте снова.';

  @override
  String get errTimeout => 'Сервер слишком долго не отвечал.';

  @override
  String get errCertUntrusted => 'Сертификату сервера нет доверия.';

  @override
  String get errUnreachable =>
      'Сервер недоступен. Проверьте адрес и то, что телефон в школьной сети.';

  @override
  String errCode(String code) {
    return 'Ошибка $code';
  }

  @override
  String get errNotGuardian => 'Адрес ответил, но не защищённым соединением Guardian.';

  @override
  String get errClosed => 'Сервер закрыл соединение.';

  @override
  String get none => 'Нет';

  @override
  String get notInRoom => 'Без кабинета';

  @override
  String profileNumber(String id) {
    return 'Профиль #$id';
  }

  @override
  String roomNumber(String id) {
    return 'Кабинет #$id';
  }

  @override
  String computerNumber(String id) {
    return 'Компьютер #$id';
  }

  @override
  String programCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n программы',
      many: '$n программ',
      few: '$n программы',
      one: '$n программа',
    );
    return '$_temp0';
  }

  @override
  String get modeFree => 'Работают любые программы';

  @override
  String get modeBlacklist => 'Блокирует программы из списка';

  @override
  String get modeWhitelist => 'Разрешает только программы из списка';

  @override
  String get modeBlacklistShort => 'Чёрный список';

  @override
  String get modeWhitelistShort => 'Белый список';

  @override
  String get online => 'В сети';

  @override
  String get neverConnected => 'Ни разу не подключался';

  @override
  String offlineSince(String ago) {
    return 'Не в сети · $ago';
  }

  @override
  String reconnecting(int n) {
    return 'Переподключение… (попытка $n). Показано последнее состояние.';
  }

  @override
  String connecting(int n) {
    return 'Подключение… (попытка $n)';
  }

  @override
  String get retry => 'Повторить';

  @override
  String get no => 'Нет';

  @override
  String get save => 'Сохранить';

  @override
  String get cancel => 'Отмена';

  @override
  String get copy => 'Копировать';

  @override
  String get copied => 'Скопировано';

  @override
  String get copyServerAddress => 'Скопировать адрес сервера';

  @override
  String get copyCertificate => 'Скопировать отпечаток сертификата';

  @override
  String get navRooms => 'Кабинеты';

  @override
  String get navStopped => 'Закрытые';

  @override
  String get stoppedPrograms => 'Закрытые программы';

  @override
  String get navComputers => 'Компьютеры';

  @override
  String get navMore => 'Ещё';

  @override
  String get connectTagline => 'Программы на компьютерах класса — с вашего телефона';

  @override
  String get connectHttpsOnly => 'Guardian всегда использует https://';

  @override
  String get connectAddressHint =>
      'Введите адрес сервера, например 192.168.1.10 или https://server:8443';

  @override
  String get connectPinFormat => 'Отпечаток — это 64 шестнадцатеричные цифры (SHA-256).';

  @override
  String connectOtherCert(String pin) {
    return 'Сервер ответил другим сертификатом:\n$pin';
  }

  @override
  String get trustTitle => 'Доверять этому серверу?';

  @override
  String trustOwnCert(String url) {
    return '$url использует собственный сертификат. Его отпечаток:';
  }

  @override
  String get trustCompare =>
      'Сравните его с «Certificate SHA-256» в консоли Guardian (Settings или Connection info…). Телефон запомнит его и потом откажет любому другому сертификату.';

  @override
  String get trust => 'Доверять';

  @override
  String get connectTitle => 'Подключение к школьному серверу';

  @override
  String get serverAddress => 'Адрес сервера';

  @override
  String get serverAddressExample => '192.168.1.10 или https://server:8443';

  @override
  String get serverPortDefault => 'Порт 8443, если не указан';

  @override
  String get havePin => 'У меня есть отпечаток сертификата';

  @override
  String get pinOptional => 'Certificate SHA-256 (необязательно)';

  @override
  String get pinOptionalHelp => 'Оставьте пустым, чтобы увидеть и подтвердить его при подключении';

  @override
  String get continueButton => 'Продолжить';

  @override
  String get typeLogin => 'Введите логин.';

  @override
  String get typePassword => 'Введите пароль.';

  @override
  String get typeBootstrapCode => 'Введите код из журнала сервера.';

  @override
  String get passwordsDiffer => 'Пароли не совпадают.';

  @override
  String get bootstrapCodeWrong => 'Код неверный или уже использован.';

  @override
  String get wrongLogin => 'Неверный логин или пароль.';

  @override
  String get certTrustedByPhone => 'Сертификат, которому доверяет телефон';

  @override
  String fingerprintShort(String start) {
    return 'Отпечаток $start…';
  }

  @override
  String get change => 'Изменить';

  @override
  String get createAdmin => 'Создать администратора';

  @override
  String get signIn => 'Войти';

  @override
  String get createAdminHelp => 'Только на новом сервере: одноразовый код есть в его журнале.';

  @override
  String get bootstrapCode => 'Код первого запуска';

  @override
  String get login => 'Логин';

  @override
  String get password => 'Пароль';

  @override
  String get showPassword => 'Показать пароль';

  @override
  String get hidePassword => 'Скрыть пароль';

  @override
  String get passwordAgain => 'Пароль ещё раз';

  @override
  String get createAndSignIn => 'Создать и войти';

  @override
  String get haveAccount => 'У меня уже есть учётная запись';

  @override
  String get newServer => 'Новый сервер? Создайте администратора';

  @override
  String get languageTitle => 'Язык';

  @override
  String get languagePhone => 'Язык телефона';

  @override
  String get addComputers => 'Добавить компьютеры';

  @override
  String get enrollIntro =>
      'Создайте код и выполните команду на каждом компьютере ученика: она скачает агент с GitHub и установит его.';

  @override
  String get room => 'Кабинет';

  @override
  String get noRoom => 'Без кабинета';

  @override
  String get wholeRoom => 'Весь кабинет';

  @override
  String get oneComputer => 'Один компьютер';

  @override
  String codeForRoom(int n, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'До $n компьютеров, действует $duration.',
      many: 'До $n компьютеров, действует $duration.',
      few: 'До $n компьютеров, действует $duration.',
      one: 'До $n компьютера, действует $duration.',
    );
    return '$_temp0';
  }

  @override
  String codeForOne(String duration) {
    return 'Один компьютер, действует $duration.';
  }

  @override
  String get createCode => 'Создать код';

  @override
  String get createAnotherCode => 'Создать ещё код';

  @override
  String get code => 'Код';

  @override
  String codeSummary(String room, int uses, String until) {
    String _temp0 = intl.Intl.pluralLogic(
      uses,
      locale: localeName,
      other: 'до $uses компьютеров',
      many: 'до $uses компьютеров',
      few: 'до $uses компьютеров',
      one: 'до $uses компьютера',
    );
    return '$room · $_temp0 · до $until';
  }

  @override
  String get windowsFolder => 'Windows (папка agent-windows)';

  @override
  String get linuxFolder => 'Linux (папка agent-linux)';

  @override
  String get certSha256 => 'Certificate SHA-256';

  @override
  String get newRoom => 'Новый кабинет';

  @override
  String get noRoomsYet => 'Кабинетов пока нет';

  @override
  String get noRoomsAdmin => 'Создайте кабинет, затем добавьте его компьютеры кодом кабинета.';

  @override
  String get noRoomsTeacher => 'Попросите администратора дать вам кабинет.';

  @override
  String get keptOff => 'Держать выключенными';

  @override
  String get noComputers => 'Нет компьютеров';

  @override
  String onlineOf(int online, int total) {
    return '$online из $total в сети';
  }

  @override
  String get switchProfile => 'Сменить';

  @override
  String get unassignedHelp => 'Они следуют школьному профилю по умолчанию или своему исключению.';

  @override
  String profileFor(String room) {
    return 'Профиль для $room';
  }

  @override
  String get freeTitle => 'Разрешить запускать всё?';

  @override
  String freeMessage(int n, String room) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Все $n компьютера в $room будут запускать любые программы. Продолжить?',
      many: 'Все $n компьютеров в $room будут запускать любые программы. Продолжить?',
      few: 'Все $n компьютера в $room будут запускать любые программы. Продолжить?',
      one: '$n компьютер в $room будет запускать любые программы. Продолжить?',
    );
    return '$_temp0';
  }

  @override
  String switchTo(String profile) {
    return 'Переключить на $profile';
  }

  @override
  String get name => 'Название';

  @override
  String get create => 'Создать';

  @override
  String roomCreated(String name) {
    return 'Кабинет $name создан';
  }

  @override
  String get typeName => 'Введите название';

  @override
  String get renameRoom => 'Переименовать кабинет';

  @override
  String get renamed => 'Переименовано';

  @override
  String deleteNamed(String name) {
    return 'Удалить $name?';
  }

  @override
  String get deleteRoomMessage =>
      'Его компьютеры продолжают работать без кабинета: они следуют школьному профилю по умолчанию, пока вы не переведёте их в другой кабинет.';

  @override
  String get delete => 'Удалить';

  @override
  String deletedNamed(String name) {
    return '$name удалён';
  }

  @override
  String get rename => 'Переименовать';

  @override
  String get deleteRoom => 'Удалить кабинет';

  @override
  String get roomGone => 'Этого кабинета больше нет';

  @override
  String get keptOffBanner =>
      'Держать выключенными: компьютер, включённый здесь, выключится, как только свяжется с сервером.';

  @override
  String get letThemStart => 'Разрешить включение';

  @override
  String get activeProfile => 'Активный профиль';

  @override
  String get openLink => 'Открыть ссылку';

  @override
  String get collectWorks => 'Собрать работы';

  @override
  String get shutDownAll => 'Выключить все';

  @override
  String get noComputersHere => 'Здесь пока нет компьютеров';

  @override
  String get noComputersHereHelp =>
      'Компьютеры подключаются кодом кабинета из «Добавить компьютеры».';

  @override
  String profileException(String profile) {
    return '$profile (исключение)';
  }

  @override
  String get allRooms => 'Все кабинеты';

  @override
  String get computer => 'Компьютер';

  @override
  String get allComputers => 'Все компьютеры';

  @override
  String get period => 'Период';

  @override
  String get unknownUser => 'неизвестный пользователь';

  @override
  String closedTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'закрыта $n раза',
      many: 'закрыта $n раз',
      few: 'закрыта $n раза',
      one: 'закрыта $n раз',
    );
    return '$_temp0';
  }

  @override
  String inWhitelistOf(String computer) {
    return 'В белом списке $computer';
  }

  @override
  String allowOn(String computer) {
    return 'Разрешить на $computer';
  }

  @override
  String get allowOnHelp =>
      'Добавляет её в локальный белый список этого компьютера. Помогает, только пока на нём профиль, разрешающий программы из списка.';

  @override
  String inProfile(String profile) {
    return 'В профиле $profile';
  }

  @override
  String allowInProfile(String profile) {
    return 'Разрешить в профиле $profile';
  }

  @override
  String get stoppedByBlacklist =>
      'Она закрыта, потому что есть в чёрном списке. Уберите её из профиля, чтобы разрешить.';

  @override
  String get profileRunsAnything => 'Этот профиль разрешает всё.';

  @override
  String onlyComputer(String computer) {
    return 'Только $computer';
  }

  @override
  String profileUse(String profile) {
    return 'Её получает каждый компьютер с профилем $profile.';
  }

  @override
  String profileUseNow(String profile, String rooms) {
    return 'Её получает каждый компьютер с профилем $profile (сейчас: $rooms).';
  }

  @override
  String badWhitelistName(String program) {
    return '«$program» — недопустимое имя для белого списка.';
  }

  @override
  String whitelistNotReported(String computer) {
    return '$computer ещё не сообщил свой белый список (агент устарел или ни разу не подключался), поэтому его нельзя безопасно изменить.';
  }

  @override
  String alreadyInWhitelist(String program, String computer) {
    return '$program уже в белом списке $computer';
  }

  @override
  String allowedOn(String program, String computer) {
    return '$program разрешена на $computer';
  }

  @override
  String allowedOnLater(String program, String computer) {
    return '$program разрешена на $computer; применится, когда компьютер подключится';
  }

  @override
  String get profileGone => 'Профиля больше нет.';

  @override
  String badProfileName(String program) {
    return '«$program» — недопустимое имя для профиля.';
  }

  @override
  String profileNotWhitelist(String profile) {
    return '$profile больше не разрешает только программы из списка.';
  }

  @override
  String alreadyInProfile(String program, String profile) {
    return '$program уже в $profile';
  }

  @override
  String allowedIn(String program, String profile) {
    return '$program разрешена в $profile';
  }

  @override
  String stoppedOn(String computer) {
    return 'Закрытые на $computer';
  }

  @override
  String stoppedIn(String room) {
    return 'Закрытые · $room';
  }

  @override
  String get refresh => 'Обновить';

  @override
  String get loadFailed => 'Не удалось загрузить список';

  @override
  String get tryAgain => 'Попробовать снова';

  @override
  String get nothingStopped => 'Ничего не закрыто';

  @override
  String nothingStoppedIn(String period) {
    return '$period: здесь не закрыта ни одна программа.';
  }

  @override
  String newestRowsOnly(int n) {
    return 'Показаны только последние $n строк.';
  }

  @override
  String get allowedMark => 'разрешена';

  @override
  String get startsClosedHelp =>
      'Закрытые запуски (закрытия с интервалом меньше 3 с считаются за одно)';

  @override
  String get searchComputers => 'Поиск по имени или адресу';

  @override
  String get clear => 'Очистить';

  @override
  String onlineCount(int online, int total) {
    return 'В сети ($online/$total)';
  }

  @override
  String get noComputersYet => 'Компьютеров пока нет';

  @override
  String get noComputersYetHelp =>
      'Установите агент на компьютер ученика с кодом из «Добавить компьютеры».';

  @override
  String get noComputerMatches => 'Ни один компьютер не подходит';

  @override
  String get renameComputer => 'Переименовать компьютер';

  @override
  String roomOf(String computer) {
    return 'Кабинет: $computer';
  }

  @override
  String movedTo(String room) {
    return 'Перемещён в $room';
  }

  @override
  String get exceptionProfile => 'Профиль-исключение';

  @override
  String get exceptionHelp => 'Этот компьютер следует ему, что бы ни было в его кабинете.';

  @override
  String get noException => 'Без исключения (как в кабинете)';

  @override
  String get exceptionRemoved => 'Исключение убрано';

  @override
  String exceptionSet(String profile) {
    return 'Исключение: $profile';
  }

  @override
  String revokeTitle(String computer) {
    return 'Отозвать $computer?';
  }

  @override
  String get revokeMessage =>
      'Сервер забудет этот компьютер и откажет его ключу. Чтобы вернуть его, подключите его снова с новым кодом.';

  @override
  String get revoke => 'Отозвать';

  @override
  String revoked(String computer) {
    return '$computer отозван';
  }

  @override
  String get computerGone => 'Этого компьютера больше нет';

  @override
  String get revokeMenu => 'Отозвать…';

  @override
  String get localWhitelist => 'Локальный белый список';

  @override
  String get policy => 'Правила';

  @override
  String get noExceptionShort => 'Нет — как в кабинете';

  @override
  String get runsNow => 'Сейчас действует';

  @override
  String get details => 'Подробности';

  @override
  String get hostname => 'Имя на компьютере';

  @override
  String get system => 'Система';

  @override
  String get agentVersion => 'Версия агента';

  @override
  String get addresses => 'Адреса';

  @override
  String get lastSeen => 'Был в сети';

  @override
  String get now => 'Сейчас';

  @override
  String get id => 'Id';

  @override
  String get schoolDefault => 'по умолчанию для школы';

  @override
  String exceptionCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n исключения',
      many: '$n исключений',
      few: '$n исключения',
      one: '$n исключение',
    );
    return '$_temp0';
  }

  @override
  String get profiles => 'Профили';

  @override
  String get newProfile => 'Новый профиль';

  @override
  String get notUsed => 'Не используется';

  @override
  String usedBy(String uses) {
    return 'Используют: $uses';
  }

  @override
  String profileCreated(String name) {
    return 'Профиль $name создан';
  }

  @override
  String get profileSaved => 'Сохранено; компьютеры с этим профилем получают его сейчас';

  @override
  String get deleteProfileMessage =>
      'Профиль, который использует кабинет, компьютер или школа по умолчанию, удалить нельзя.';

  @override
  String get discardTitle => 'Отменить изменения?';

  @override
  String get discardProfile => 'Профиль не сохранён.';

  @override
  String get discard => 'Отменить';

  @override
  String get whatItDoes => 'Что он делает';

  @override
  String get modeBlacklistHelp => 'Запускается всё, кроме программ ниже.';

  @override
  String get modeWhitelistHelp => 'Запускаются только программы ниже (и система).';

  @override
  String get modeFreeHelp => 'Ничего не закрывается.';

  @override
  String get programsTitle => 'Программы';

  @override
  String get emptyWhitelist => 'Пусто: будут работать только системные программы.';

  @override
  String get emptyBlacklist => 'Пусто: пока ничего не блокируется.';

  @override
  String keptWhileFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n программы из списка сохраняются, но не используются, пока профиль свободный.',
      many: '$n программ из списка сохраняются, но не используются, пока профиль свободный.',
      few: '$n программы из списка сохраняются, но не используются, пока профиль свободный.',
      one: '$n программа из списка сохраняется, но не используется, пока профиль свободный.',
    );
    return '$_temp0';
  }

  @override
  String get addPrograms => 'Добавить программы';

  @override
  String get addProgramsHelp => 'Имена исполняемых файлов; несколько через запятую';

  @override
  String get add => 'Добавить';

  @override
  String get searchList => 'Поиск в списке';

  @override
  String get noProgramsYet => 'Программ пока нет.';

  @override
  String removeNamed(String name) {
    return 'Убрать $name';
  }

  @override
  String get users => 'Пользователи';

  @override
  String get newUser => 'Новый пользователь';

  @override
  String get usersLoadFailed => 'Не удалось загрузить пользователей';

  @override
  String you(String login) {
    return '$login (вы)';
  }

  @override
  String get administrator => 'Администратор';

  @override
  String get teacher => 'Учитель';

  @override
  String get admin => 'Админ';

  @override
  String get disabledMark => 'отключён';

  @override
  String get noRoomsMark => 'без кабинетов';

  @override
  String userCreated(String login) {
    return 'Пользователь $login создан';
  }

  @override
  String disableTitle(String login) {
    return 'Отключить $login?';
  }

  @override
  String get disableMessage =>
      'Его сеансы везде завершатся, и он не сможет войти, пока его снова не включат.';

  @override
  String get disable => 'Отключить';

  @override
  String get disabled => 'Отключён';

  @override
  String get enabled => 'Включён';

  @override
  String newPasswordFor(String login) {
    return 'Новый пароль для $login';
  }

  @override
  String get newPassword => 'Новый пароль';

  @override
  String get setPassword => 'Задать пароль';

  @override
  String get passwordChanged => 'Пароль изменён';

  @override
  String get role => 'Роль';

  @override
  String get roleChanged => 'Роль изменена';

  @override
  String get adminHelp => 'Администраторы видят и меняют всё.';

  @override
  String get teacherHelp => 'Учителя видят только свои кабинеты и могут менять их профиль.';

  @override
  String get noRoomsYetDot => 'Кабинетов пока нет.';

  @override
  String get account => 'Учётная запись';

  @override
  String get canSignIn => 'Может входить';

  @override
  String get active => 'Активен';

  @override
  String get resetPassword => 'Сбросить пароль';

  @override
  String get resetPasswordSelf => 'Для своего пароля используйте «Сменить пароль» в разделе «Ещё»';

  @override
  String get resetPasswordHelp => 'Завершает его сеансы везде';

  @override
  String get replaceUnseenTitle => 'Заменить неизвестный список?';

  @override
  String get replaceUnseenMessage =>
      'Этот компьютер ещё не сообщил свой белый список. Сохранение заменит всё, что сейчас в его whitelist.txt.';

  @override
  String get replace => 'Заменить';

  @override
  String get saved => 'Сохранено';

  @override
  String get discardWhitelist => 'Белый список не сохранён.';

  @override
  String whitelistOf(String computer) {
    return 'Белый список · $computer';
  }

  @override
  String get undoChanges => 'Отменить изменения';

  @override
  String get whitelistLoadFailed => 'Не удалось загрузить белый список';

  @override
  String get whitelistIntro =>
      'Программы, разрешённые на этом компьютере в дополнение к списку его профиля, пока на нём профиль, разрешающий только программы из списка. Программа из чёрного списка всё равно закрывается.';

  @override
  String get whitelistEmpty => 'Белый список пуст.';

  @override
  String whitelistReported(int n, String ago) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Компьютер сообщил $n программы $ago.',
      many: 'Компьютер сообщил $n программ $ago.',
      few: 'Компьютер сообщил $n программы $ago.',
      one: 'Компьютер сообщил $n программу $ago.',
    );
    return '$_temp0';
  }

  @override
  String get whitelistNotReportedYet => 'Компьютер ещё не сообщил свой белый список.';

  @override
  String get whitelistWaiting => 'Ждём, пока компьютер применит изменение…';

  @override
  String get whitelistAgentOldLater =>
      'Его агент слишком старый, чтобы менять белый список; изменение применится после обновления.';

  @override
  String get whitelistOffline => 'Компьютер не в сети; он применит изменение при подключении.';

  @override
  String get whitelistAgentOld => 'Его агент слишком старый, чтобы менять белый список отсюда.';

  @override
  String whitelistError(String error) {
    return 'Компьютер не смог применить последнее изменение: $error';
  }

  @override
  String get passwordChangedOthers => 'Пароль изменён; другие ваши сеансы завершены';

  @override
  String get signOutTitle => 'Выйти?';

  @override
  String get signOutMessage => 'Чтобы войти снова, понадобится пароль.';

  @override
  String get signOut => 'Выйти';

  @override
  String get changeServerTitle => 'Сменить сервер?';

  @override
  String get changeServerMessage => 'Вы выйдете с этого сервера.';

  @override
  String get changeServer => 'Сменить сервер';

  @override
  String get administration => 'Администрирование';

  @override
  String get profilesHelp => 'Что каждый профиль блокирует или разрешает';

  @override
  String get usersHelp => 'Учителя, администраторы и их кабинеты';

  @override
  String get addComputersHelp => 'Коды подключения и команды установки';

  @override
  String get consoles => 'Консоли';

  @override
  String get consolesHelp => 'Консоли, которые могут работать без сервера';

  @override
  String get serverSettings => 'Настройки сервера';

  @override
  String get serverSettingsHelp =>
      'Профиль школы по умолчанию, срок хранения истории, обновление агентов';

  @override
  String get changePassword => 'Сменить пароль';

  @override
  String get app => 'Приложение';

  @override
  String get connection => 'Подключение';

  @override
  String get aboutApp => 'Guardian для Android';

  @override
  String version(String version) {
    return 'Версия $version';
  }

  @override
  String get newPasswordsDiffer => 'Новые пароли не совпадают.';

  @override
  String get typeCurrentPassword => 'Введите текущий пароль.';

  @override
  String get currentPasswordWrong => 'Текущий пароль неверный.';

  @override
  String get currentPassword => 'Текущий пароль';

  @override
  String get newPasswordAgain => 'Новый пароль ещё раз';

  @override
  String get daysRange => '1–3650 дней';

  @override
  String get updatesStopped => 'Агентам больше не предлагается обновиться';

  @override
  String updatingTo(String version) {
    return 'Агенты обновляются до $version';
  }

  @override
  String get serverCard => 'Сервер';

  @override
  String serverVersion(String version) {
    return 'Версия $version';
  }

  @override
  String serverAvailable(String version) {
    return 'Доступна: $version';
  }

  @override
  String get serverNewest => 'Это новейшая версия.';

  @override
  String get serverManual =>
      'Этот сервер пока нельзя обновить из приложения. Выполните команду один раз на сервере (Linux); начиная с версии 3.0.7 кнопка появится здесь.';

  @override
  String get serverCommand => 'Команда для сервера';

  @override
  String updateServerTo(String version) {
    return 'Обновить сервер до $version';
  }

  @override
  String get updateServerMessage =>
      'Сервер перезапустится и ненадолго станет недоступен; компьютеры сохранят свой профиль. Если новая версия не запустится, старая вернётся сама.';

  @override
  String get updateAction => 'Обновить';

  @override
  String serverUpdateRequested(String version) {
    return 'Обновление до $version: запрошено…';
  }

  @override
  String serverUpdateDownloading(String version) {
    return 'Обновление до $version: загрузка…';
  }

  @override
  String serverUpdateStarting(String version) {
    return 'Обновление до $version: сервер перезапускается…';
  }

  @override
  String serverUpdateDone(String version) {
    return 'Обновлено до $version.';
  }

  @override
  String serverUpdateFailed(String version, String error) {
    return 'Обновление до $version не удалось: $error';
  }

  @override
  String serverUpdateRolledBack(String version, String error) {
    return 'Версия $version не заработала, возвращена старая: $error';
  }

  @override
  String get agentUpdates => 'Обновление агентов';

  @override
  String agentsVersions(String versions) {
    return 'Агенты: $versions';
  }

  @override
  String versionOn(String version, int n) {
    return '$version на $n';
  }

  @override
  String get newestReleaseNone =>
      'Новейший выпуск на GitHub: пока ни одного с подписанными файлами агента';

  @override
  String newestRelease(String version) {
    return 'Новейший выпуск на GitHub: $version';
  }

  @override
  String agentsAskedToRun(String version) {
    return 'Агентам предложено перейти на $version: те, что в сети, обновляются сейчас, остальные — при подключении.';
  }

  @override
  String updateAllTo(String version) {
    return 'Обновить все агенты до $version';
  }

  @override
  String get checkNow => 'Проверить сейчас';

  @override
  String get stopUpdating => 'Остановить обновление';

  @override
  String get settingsLoadFailed => 'Не удалось загрузить настройки';

  @override
  String get schoolDefaultProfile => 'Профиль школы по умолчанию';

  @override
  String get schoolDefaultHelp => 'Для компьютеров без кабинета и кабинетов без профиля.';

  @override
  String get keepHistory => 'Хранить историю (дней)';

  @override
  String get keepHistoryHelp =>
      'Закрытые программы, команды и журнал аудита старше этого срока удаляются';

  @override
  String get revokeConsoleMessage =>
      'Эта консоль больше не сможет переключать кабинеты, пока сервер недоступен.';

  @override
  String get consolesIntro =>
      'Подключённая консоль Guardian может переключать профили кабинетов по школьной сети, даже когда сервер недоступен (локальный режим). Подключите её в окне консоли «Local fallback…» с кодом консоли.';

  @override
  String get createConsoleCode => 'Создать код консоли';

  @override
  String consoleCodeUntil(String until) {
    return 'Код консоли · до $until';
  }

  @override
  String get enrolled => 'Подключённые';

  @override
  String get noConsoles => 'Нет подключённых консолей.';

  @override
  String consoleNumber(String id) {
    return 'Консоль #$id';
  }

  @override
  String enrolledAgo(String ago) {
    return 'Подключена $ago';
  }

  @override
  String openLinkOn(String room) {
    return 'Открыть ссылку в $room';
  }

  @override
  String get openLinkHelp =>
      'Она откроется в браузере по умолчанию на каждом компьютере, где кто-то вошёл.';

  @override
  String get link => 'Ссылка';

  @override
  String get open => 'Открыть';

  @override
  String linkOn(String room) {
    return 'Ссылка в $room';
  }

  @override
  String openedOnOf(int ok, int total) {
    return 'Открыто на $ok из $total.';
  }

  @override
  String get close => 'Закрыть';

  @override
  String canStart(String room) {
    return '$room: компьютеры можно включать';
  }

  @override
  String shutDownTitle(String room) {
    return 'Выключить $room?';
  }

  @override
  String shutDownNow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n компьютера в сети сейчас выключатся. Несохранённая работа на них пропадёт.',
      many: '$n компьютеров в сети сейчас выключатся. Несохранённая работа на них пропадёт.',
      few: '$n компьютера в сети сейчас выключатся. Несохранённая работа на них пропадёт.',
      one: '$n компьютер в сети сейчас выключится. Несохранённая работа на нём пропадёт.',
    );
    return '$_temp0';
  }

  @override
  String offlineSkipped(int n) {
    return 'Не в сети: $n, пропущены.';
  }

  @override
  String get keepOff => 'Держать выключенными';

  @override
  String get keepOffHelp =>
      'Компьютер, включённый позже, снова выключится, как только свяжется с сервером, пока вы не разрешите включение. Без интернета он работает.';

  @override
  String get shutDown => 'Выключить';

  @override
  String shuttingDownRoom(String room) {
    return 'Выключение: $room';
  }

  @override
  String shuttingDownOf(int ok, int total) {
    return 'Выключаются: $ok из $total.';
  }

  @override
  String worksOf(String room) {
    return 'Работы: $room';
  }

  @override
  String uploadedOf(int ok, int total, int files) {
    String _temp0 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: '$files файла',
      many: '$files файлов',
      few: '$files файла',
      one: '$files файл',
    );
    return 'Загружено с $ok из $total ($_temp0).';
  }

  @override
  String get windowsOnline => 'Windows: командная строка или PowerShell от имени администратора';

  @override
  String get linuxOnline => 'Linux: в терминале';

  @override
  String get fromArchive => 'Без интернета: из распакованного архива выпуска';
}
