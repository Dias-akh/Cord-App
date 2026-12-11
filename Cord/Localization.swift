import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case russian = "ru"
    case english = "en"
    case kazakh = "kk"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .russian: return "Русский"
        case .english: return "English"
        case .kazakh: return "Қазақша"
        }
    }

    static var current: AppLanguage {
        let code = UserDefaults.standard.string(forKey: "appLanguage") ?? AppLanguage.russian.rawValue
        return AppLanguage(rawValue: code) ?? .russian
    }
}

enum L10n {
    static func t(_ key: String) -> String {
        let entry = translations[key] ?? RoutingStrings.table[key]
        return entry?[AppLanguage.current] ?? entry?[.russian] ?? key
    }

    static func formatted(_ key: String, _ arguments: CVarArg...) -> String {
        String(format: t(key), arguments: arguments)
    }

    static func place(_ value: String) -> String {
        PlaceNameLocalizer.localized(value)
    }

    static func duration(_ value: String) -> String {
        switch AppLanguage.current {
        case .russian:
            return value
        case .english:
            if let exact = durationTranslations[value] { return exact }
            return applyReplacements(value, englishDurationReplacements)
        case .kazakh:
            if let exact = kazakhDurationTranslations[value] { return exact }
            return applyReplacements(value, kazakhDurationReplacements)
        }
    }

    private static func applyReplacements(_ value: String, _ replacements: [(String, String)]) -> String {
        var result = value
        for (source, target) in replacements {
            result = result.replacingOccurrences(of: source, with: target)
        }
        return result
    }

    private static let englishDurationReplacements: [(String, String)] = [
        ("Подъем", "Ascent"),
        ("Подъём", "Ascent"),
        ("туда и обратно", "round trip"),
        ("В среднем темпе", "at an average pace"),
        ("В сред. темпе", "at an average pace"),
        ("часов", "hours"),
        ("часа", "hours"),
        ("час", "hours"),
        (" ч ", " h "),
        (" мин", " min")
    ]

    private static let kazakhDurationReplacements: [(String, String)] = [
        ("Подъем", "Көтерілу"),
        ("Подъём", "Көтерілу"),
        ("туда и обратно", "ары-бері"),
        ("В среднем темпе", "орташа қарқынмен"),
        ("В сред. темпе", "орташа қарқынмен"),
        ("часов", "сағат"),
        ("часа", "сағат"),
        ("час", "сағат"),
        (" ч ", " сағ ")
    ]

    private static let durationTranslations: [String: String] = [
        "Подъем 4-6 часов (В среднем темпе)": "Ascent 4-6 hours (average pace)",
        "9-12 часов туда и обратно": "9-12 hours round trip",
        "2 ч 32 мин": "2 h 32 min",
        "5 ч 10 мин": "5 h 10 min",
        "3 ч 25 мин": "3 h 25 min",
        "Подъем 7-10 часов": "Ascent 7-10 hours"
    ]

    private static let kazakhDurationTranslations: [String: String] = [
        "Подъем 4-6 часов (В среднем темпе)": "Көтерілу 4-6 сағат (орташа қарқынмен)",
        "9-12 часов туда и обратно": "9-12 сағат ары-бері",
        "2 ч 32 мин": "2 сағ 32 мин",
        "5 ч 10 мин": "5 сағ 10 мин",
        "3 ч 25 мин": "3 сағ 25 мин",
        "Подъем 7-10 часов": "Көтерілу 7-10 сағат"
    ]

    private static let translations: [String: [AppLanguage: String]] = [
        "landmark.Мемориал Погибшим": [.russian: "Мемориал Погибшим", .english: "Mountaineers Memorial", .kazakh: "Альпинисттер Мемориалы"],
        "landmark.Поляна Альпийская Роза": [.russian: "Поляна Альпийская Роза", .english: "Alpine Rose Glade", .kazakh: "Альпі Раушан алаңы"],
        "landmark.Альплагерь Талгар (Средний Талгар)": [.russian: "Альплагерь Талгар (Средний Талгар)", .english: "Talgar Alp Camp (Middle Talgar)", .kazakh: "Талғар альплагері (Орта Талғар)"],
        "tab.map": [.russian: "Карта", .english: "Map", .kazakh: "Карта"],
        "tab.store": [.russian: "Магазин", .english: "Store", .kazakh: "Дүкен"],
        "tab.profile": [.russian: "Профиль", .english: "Profile", .kazakh: "Профиль"],
        "common.cancel": [.russian: "Отмена", .english: "Cancel", .kazakh: "Болдырмау"],
        "common.close": [.russian: "Закрыть", .english: "Close", .kazakh: "Жабу"],
        "common.save": [.russian: "Сохранить", .english: "Save", .kazakh: "Сақтау"],
        "common.delete": [.russian: "Удалить", .english: "Delete", .kazakh: "Жою"],
        "common.ok": [.russian: "ОК", .english: "OK", .kazakh: "ОК"],
        "common.loading": [.russian: "Загрузка...", .english: "Loading...", .kazakh: "Жүктелуде..."],
        "common.more": [.russian: "Подробнее", .english: "More", .kazakh: "Толығырақ"],
        "common.collapse": [.russian: "Свернуть", .english: "Collapse", .kazakh: "Жию"],
        "common.done": [.russian: "Готово", .english: "Done", .kazakh: "Дайын"],

        "auth.welcomeBack": [.russian: "С возвращением!", .english: "Welcome back!", .kazakh: "Қайтып оралуыңызбен!"],
        "auth.username": [.russian: "Имя пользователя", .english: "Username", .kazakh: "Пайдаланушы аты"],
        "auth.email": [.russian: "Email", .english: "Email", .kazakh: "Email"],
        "auth.password": [.russian: "Пароль", .english: "Password", .kazakh: "Құпиясөз"],
        "auth.login": [.russian: "Войти", .english: "Log in", .kazakh: "Кіру"],
        "auth.notWithUs": [.russian: "Еще не с нами?", .english: "Not with us yet?", .kazakh: "Әлі бізбен бірге емессіз бе?"],
        "auth.createAccount": [.russian: "Создать Аккаунт", .english: "Create Account", .kazakh: "Аккаунт құру"],
        "auth.createNewAccount": [.russian: "Создать новый аккаунт", .english: "Create a new account", .kazakh: "Жаңа аккаунт құру"],
        "auth.alreadyHaveAccount": [.russian: "У вас уже есть аккаунт?", .english: "Already have an account?", .kazakh: "Аккаунтыңыз бар ма?"],
        "auth.fillAllFields": [.russian: "Заполните все поля", .english: "Fill in all fields", .kazakh: "Барлық өрісті толтырыңыз"],
        "auth.fillEmailPassword": [.russian: "Заполните email и пароль", .english: "Fill in email and password", .kazakh: "Email мен құпиясөзді толтырыңыз"],
        "auth.usernameTaken": [.russian: "Этот никнейм уже занят. Придумайте другой.", .english: "This username is already taken. Choose another one.", .kazakh: "Бұл лақап ат бос емес. Басқасын таңдаңыз."],
        "auth.authError": [.russian: "Ошибка авторизации", .english: "Authorization error", .kazakh: "Авторизация қатесі"],

        "settings.title": [.russian: "Настройки", .english: "Settings", .kazakh: "Баптаулар"],
        "settings.personalData": [.russian: "ЛИЧНЫЕ ДАННЫЕ", .english: "PERSONAL DATA", .kazakh: "ЖЕКЕ ДЕРЕКТЕР"],
        "settings.security": [.russian: "БЕЗОПАСНОСТЬ", .english: "SECURITY", .kazakh: "ҚАУІПСІЗДІК"],
        "settings.language": [.russian: "ЯЗЫК", .english: "LANGUAGE", .kazakh: "ТІЛ"],
        "settings.appLanguage": [.russian: "Язык приложения", .english: "App language", .kazakh: "Қолданба тілі"],
        "settings.about": [.russian: "О ПРИЛОЖЕНИИ", .english: "ABOUT", .kazakh: "ҚОЛДАНБА ТУРАЛЫ"],
        "settings.faceId": [.russian: "Вход по Face ID", .english: "Face ID sign-in", .kazakh: "Face ID арқылы кіру"],
        "settings.resetPassword": [.russian: "Сбросить / Изменить пароль", .english: "Reset / Change password", .kazakh: "Құпиясөзді қалпына келтіру / өзгерту"],
        "settings.privacyPolicy": [.russian: "Политика конфиденциальности", .english: "Privacy Policy", .kazakh: "Құпиялылық саясаты"],
        "settings.saveChanges": [.russian: "Сохранить изменения", .english: "Save changes", .kazakh: "Өзгерістерді сақтау"],
        "settings.signOut": [.russian: "Выйти из аккаунта", .english: "Sign out", .kazakh: "Аккаунттан шығу"],
        "settings.deleteAccount": [.russian: "Удалить аккаунт навсегда", .english: "Delete account permanently", .kazakh: "Аккаунтты біржола жою"],
        "settings.unsavedTitle": [.russian: "Несохраненные изменения", .english: "Unsaved changes", .kazakh: "Сақталмаған өзгерістер"],
        "settings.dontSave": [.russian: "Не сохранять", .english: "Don't save", .kazakh: "Сақтамау"],
        "settings.unsavedMessage": [.russian: "Вы изменили имя пользователя. Хотите сохранить изменения перед выходом?", .english: "You changed your username. Save changes before leaving?", .kazakh: "Пайдаланушы атын өзгерттіңіз. Шығар алдында сақтайсыз ба?"],
        "settings.passwordResetTitle": [.russian: "Сброс пароля", .english: "Password reset", .kazakh: "Құпиясөзді қалпына келтіру"],
        "settings.deleteTitle": [.russian: "Удаление аккаунта", .english: "Account deletion", .kazakh: "Аккаунтты жою"],
        "settings.deleteMessage": [.russian: "Вы уверены, что хотите навсегда удалить свой аккаунт? Это действие необратимо, все ваши данные будут стерты.", .english: "Are you sure you want to permanently delete your account? This action cannot be undone and all your data will be erased.", .kazakh: "Аккаунтыңызды біржола жойғыңыз келетініне сенімдісіз бе? Бұл әрекетті кері қайтару мүмкін емес, барлық деректеріңіз өшіріледі."],
        "settings.passwordResetSent": [.russian: "Письмо с инструкциями по смене пароля успешно отправлено на адрес %@.", .english: "Password reset instructions were sent to %@.", .kazakh: "Құпиясөзді өзгерту нұсқаулары %@ мекенжайына сәтті жіберілді."],
        "settings.deleteNeedsRecentLogin": [.russian: "Для удаления аккаунта требуется свежая авторизация. Пожалуйста, перезайдите в приложение и попробуйте снова.", .english: "Deleting your account requires a recent login. Please sign in again and try once more.", .kazakh: "Аккаунтты жою үшін жаңа авторизация қажет. Қолданбаға қайта кіріп, тағы байқап көріңіз."],
        "settings.faceIdReason": [.russian: "Подтвердите личность для включения Face ID", .english: "Confirm your identity to enable Face ID", .kazakh: "Face ID қосу үшін жеке басыңызды растаңыз"],
        "settings.biometryUnavailable": [.russian: "Биометрия недоступна на этом устройстве или не настроена в системе.", .english: "Biometrics are unavailable on this device or are not set up.", .kazakh: "Биометрия бұл құрылғыда қолжетімсіз немесе жүйеде бапталмаған."],

        "biometric.locked": [.russian: "Приложение заблокировано", .english: "App locked", .kazakh: "Қолданба құлыпталған"],
        "biometric.useFaceId": [.russian: "Используйте Face ID для продолжения", .english: "Use Face ID to continue", .kazakh: "Жалғастыру үшін Face ID қолданыңыз"],
        "biometric.tryAgain": [.russian: "Попробовать снова", .english: "Try again", .kazakh: "Қайта байқау"],
        "biometric.unlockReason": [.russian: "Разблокируйте приложение для продолжения", .english: "Unlock the app to continue", .kazakh: "Жалғастыру үшін қолданба құлпын ашыңыз"],

        "store.title": [.russian: "Маркетплейс", .english: "Marketplace", .kazakh: "Маркетплейс"],
        "store.toursSubtitle": [.russian: "Найди свой идеальный тур", .english: "Find your ideal tour", .kazakh: "Мінсіз туыңызды табыңыз"],
        "store.gearSubtitle": [.russian: "Профессиональное снаряжение", .english: "Professional gear", .kazakh: "Кәсіби жабдық"],
        "store.services": [.russian: "Услуги", .english: "Services", .kazakh: "Қызметтер"],
        "store.gear": [.russian: "Оборудование", .english: "Gear", .kazakh: "Жабдық"],
        "store.search": [.russian: "Поиск по названию...", .english: "Search by name...", .kazakh: "Атауы бойынша іздеу..."],
        "store.serviceTour": [.russian: "УСЛУГА / ТУР", .english: "SERVICE / TOUR", .kazakh: "ҚЫЗМЕТ / ТУР"],
        "store.gearUpper": [.russian: "ОБОРУДОВАНИЕ", .english: "GEAR", .kazakh: "ЖАБДЫҚ"],
        "store.description": [.russian: "Описание", .english: "Description", .kazakh: "Сипаттама"],
        "store.defaultDescription": [.russian: "Подробная информация доступна у организатора.", .english: "Detailed information is available from the organizer.", .kazakh: "Толық ақпаратты ұйымдастырушыдан алуға болады."],
        "store.whatsapp": [.russian: "Связаться в WhatsApp", .english: "Contact on WhatsApp", .kazakh: "WhatsApp арқылы байланысу"],
        "store.whatsappMessage": [.russian: "Здравствуйте! Меня интересует '%@' (%d ₸) из приложения Cord.", .english: "Hello! I am interested in '%@' (%d ₸) from the Cord app.", .kazakh: "Сәлеметсіз бе! Мені Cord қолданбасындағы '%@' (%d ₸) қызықтырады."],

        "sos.cancel": [.russian: "ОТМЕНА", .english: "CANCEL", .kazakh: "БОЛДЫРМАУ"],
        "sos.instructions": [.russian: "Инструкции по выживанию", .english: "Survival instructions", .kazakh: "Аман қалу нұсқаулары"],
        "sos.dislocationTitle": [.russian: "Вывих или растяжение", .english: "Dislocation or sprain", .kazakh: "Шығу немесе созылу"],
        "sos.dislocationContent": [.russian: "Обеспечьте полный покой пострадавшей конечности. Приложите холод на 15-20 минут. Наложите фиксирующую повязку, но не перетягивайте слишком сильно.", .english: "Keep the injured limb fully rested. Apply cold for 15-20 minutes. Put on a support bandage, but do not tighten it too much.", .kazakh: "Зақымдалған аяқ-қолға толық тыныштық беріңіз. 15-20 минут мұз басыңыз. Бекіткіш таңғыш салыңыз, бірақ тым қатты тартпаңыз."],
        "sos.bleedingTitle": [.russian: "Сильное кровотечение", .english: "Severe bleeding", .kazakh: "Қатты қан кету"],
        "sos.bleedingContent": [.russian: "Наложите давящую повязку. Если кровотечение артериальное (алая кровь бьет фонтаном), наложите жгут выше раны и запишите время наложения.", .english: "Apply a pressure bandage. If bleeding is arterial, apply a tourniquet above the wound and record the time.", .kazakh: "Қысым таңғышын салыңыз. Қан кету артериялық болса (қызыл қан атқылап тұрса), жараның үстінен бұрау салып, салған уақытын жазып қойыңыз."],
        "sos.snakeTitle": [.russian: "Укус змеи", .english: "Snake bite", .kazakh: "Жылан шаққанда"],
        "sos.snakeContent": [.russian: "Обеспечьте полную неподвижность. Пейте как можно больше воды. Не пытайтесь отсасывать яд или прижигать рану. Срочно вызывайте спасателей.", .english: "Keep the person completely still. Drink as much water as possible. Do not try to suck out venom or cauterize the wound. Call rescuers immediately.", .kazakh: "Толық қозғалыссыз болыңыз. Мүмкіндігінше көп су ішіңіз. Уды сорып алуға немесе жараны күйдіруге тырыспаңыз. Құтқарушыларды дереу шақырыңыз."],
        "sos.heatstrokeTitle": [.russian: "Тепловой удар", .english: "Heatstroke", .kazakh: "Күннен соғу"],
        "sos.heatstrokeContent": [.russian: "Перенесите человека в тень или прохладное место. Расстегните одежду, смачивайте кожу прохладной водой. Дайте попить подсоленной воды.", .english: "Move the person to shade or a cool place. Loosen clothing, wet the skin with cool water, and give salted water to drink.", .kazakh: "Адамды көлеңкеге немесе салқын жерге апарыңыз. Киімін ағытып, теріні салқын сумен сулаңыз. Тұздалған су беріңіз."],
        "sos.signalSent": [.russian: "Сигнал передан", .english: "Signal sent", .kazakh: "Сигнал жіберілді"],
        "sos.signalSentMessage": [.russian: "Ваши координаты переданы. Оставайтесь на текущем месте - это поможет вас быстрее найти.", .english: "Your coordinates have been sent. Stay where you are so rescuers can find you faster.", .kazakh: "Координаттарыңыз жіберілді. Орныңызда қалыңыз — бұл сізді тезірек табуға көмектеседі."],
        "sos.gotIt": [.russian: "Понятно", .english: "Got it", .kazakh: "Түсінікті"],
        "sos.notificationTitle": [.russian: "ВНИМАНИЕ! Сигнал SOS!", .english: "ATTENTION! SOS signal!", .kazakh: "НАЗАР АУДАРЫҢЫЗ! SOS сигналы!"],
        "sos.notificationBody": [.russian: "Рядом с вами кому-то нужна помощь.", .english: "Someone nearby needs help.", .kazakh: "Жаныңызда біреуге көмек қажет."],

        "friends.title": [.russian: "Друзья", .english: "Friends", .kazakh: "Достар"],
        "friends.addNew": [.russian: "ДОБАВИТЬ НОВОГО ДРУГА", .english: "ADD NEW FRIEND", .kazakh: "ЖАҢА ДОС ҚОСУ"],
        "friends.usernamePlaceholder": [.russian: "Никнейм пользователя...", .english: "User nickname...", .kazakh: "Пайдаланушы лақап аты..."],
        "friends.myFriends": [.russian: "МОИ ДРУЗЬЯ", .english: "MY FRIENDS", .kazakh: "МЕНІҢ ДОСТАРЫМ"],
        "friends.empty": [.russian: "У вас пока нет друзей.\nДобавьте кого-нибудь выше!", .english: "You do not have friends yet.\nAdd someone above!", .kazakh: "Сізде әзірге дос жоқ.\nЖоғарыдан біреуді қосыңыз!"],
        "friends.online": [.russian: "В сети", .english: "Online", .kazakh: "Желіде"],
        "friends.offline": [.russian: "Не в сети", .english: "Offline", .kazakh: "Желіде емес"],
        "friends.defaultUser": [.russian: "Пользователь", .english: "User", .kazakh: "Пайдаланушы"],
        "friends.wantsToAdd": [.russian: "Хочет добавить вас в друзья", .english: "Wants to add you as a friend", .kazakh: "Сізді досқа қосқысы келеді"],
        "friends.accept": [.russian: "Принять", .english: "Accept", .kazakh: "Қабылдау"],
        "friends.enterNickname": [.russian: "Введите никнейм", .english: "Enter a nickname", .kazakh: "Лақап атты енгізіңіз"],
        "friends.cantAddSelf": [.russian: "Вы не можете добавить самого себя", .english: "You cannot add yourself", .kazakh: "Өзіңізді қоса алмайсыз"],
        "friends.alreadyFriends": [.russian: "Этот пользователь уже у вас в друзьях", .english: "This user is already your friend", .kazakh: "Бұл пайдаланушы досыңызда бар"],
        "friends.requestAlreadySent": [.russian: "Запрос этому пользователю уже отправлен", .english: "A request has already been sent to this user", .kazakh: "Бұл пайдаланушыға сұраныс жіберілген"],
        "friends.notFound": [.russian: "Пользователь с никнеймом @%@ не найден", .english: "User @%@ was not found", .kazakh: "@%@ лақап аты бар пайдаланушы табылмады"],
        "friends.requestSent": [.russian: "Запрос в друзья успешно отправлен @%@!", .english: "Friend request sent to @%@!", .kazakh: "@%@ пайдаланушысына дос сұранысы жіберілді!"],
        "friends.badRequestData": [.russian: "Ошибка данных запроса", .english: "Request data error", .kazakh: "Сұраныс деректерінің қатесі"],
        "friends.accepted": [.russian: "Запрос принят! Вы теперь друзья.", .english: "Request accepted! You are now friends.", .kazakh: "Сұраныс қабылданды! Енді сіздер доссыздар."],

        "notifications.title": [.russian: "Уведомления", .english: "Notifications", .kazakh: "Хабарландырулар"],
        "notifications.empty": [.russian: "У вас пока нет новых уведомлений", .english: "You do not have new notifications yet", .kazakh: "Сізде әзірге жаңа хабарландыру жоқ"],

        "profile.myPeaks": [.russian: "Мои открытия", .english: "My discoveries", .kazakh: "Менің жаңалықтарым"],
        "profile.reviews": [.russian: "Отзывы", .english: "Reviews", .kazakh: "Пікірлер"],
        "profile.friends": [.russian: "Друзья", .english: "Friends", .kazakh: "Достар"],
        "profile.achievements": [.russian: "Достижения", .english: "Achievements", .kazakh: "Жетістіктер"],
        "profile.statistics": [.russian: "Статистика", .english: "Statistics", .kazakh: "Статистика"],
        "profile.noPeaks": [.russian: "Пока нет посещенных горных объектов", .english: "No visited mountain places yet", .kazakh: "Әзірге барылған тау нысандары жоқ"],
        "profile.noPeaksMessage": [.russian: "Когда вы отметите вершину/достопримечательность на карте, она появится здесь.", .english: "When you mark a peak/mountain objects on the map, it will appear here.", .kazakh: "Картада шыңды/көрікті жерді белгілегенде, ол осында пайда болады."],
        "profile.reviewsScreen": [.russian: "Экран: Отзывы", .english: "Screen: Reviews", .kazakh: "Экран: Пікірлер"],
        "profile.achievementsScreen": [.russian: "Экран: Достижения", .english: "Screen: Achievements", .kazakh: "Экран: Жетістіктер"],
        "profile.unnamed": [.russian: "Без имени", .english: "Unnamed", .kazakh: "Атауы жоқ"],
        "profile.wishlist": [.russian: "Список желаний", .english: "Wishlist", .kazakh: "Тілектер тізімі"],
        "profile.noWishlist": [.russian: "Список пуст", .english: "No favorites yet", .kazakh: "Тізім бос"],
        "profile.noWishlistMessage": [.russian: "Добавляйте пики в избранное на карте или в поиске", .english: "Add peaks to favorites from the map or search", .kazakh: "Шыңдарды картада немесе іздеуде таңдаулыға қосыңыз"],

        "map.searchPrompt": [.russian: "куда вы хотите пойти в этот раз", .english: "where do you want to go this time", .kazakh: "бұл жолы қайда барғыңыз келеді"],
        "map.weatherForecast": [.russian: "Прогноз погоды", .english: "Weather forecast", .kazakh: "Ауа райы болжамы"],
        "map.start": [.russian: "Старт", .english: "Start", .kazakh: "Бастау"],
        "map.onFoot": [.russian: "%.1f км пешком", .english: "%.1f km on foot", .kazakh: "%.1f км жаяу"],
        "map.km": [.russian: "%.1f км", .english: "%.1f km", .kazakh: "%.1f км"],
        "map.meters": [.russian: "%d м", .english: "%d m", .kazakh: "%d м"],
        "map.alreadyConquered": [.russian: "Уже в моих открытиях", .english: "Already in my peaks", .kazakh: "Жаңалықтарымда бар"],
        "map.conqueredPeak": [.russian: "Отметить посещение", .english: "I am right there!", .kazakh: "Мен осындамын!"],
        "map.notAtDestination": [.russian: "Вы ещё не на месте назначения. До вершины осталось примерно %@.", .english: "You are not at the destination yet. About %@ remains to the peak.", .kazakh: "Сіз әлі межелі жерде емессіз. Шыңға шамамен %@ қалды."],
        "map.locationDenied": [.russian: "Разрешите доступ к геолокации в настройках, чтобы подтвердить ваше восхождение.", .english: "Allow location access in Settings to confirm the ascent.", .kazakh: "Шыққаныңызды растау үшін баптауларда геолокацияға рұқсат беріңіз."],
        "map.locationUnavailable": [.russian: "Не удалось определить текущие координаты. Попробуйте ещё раз на открытом месте.", .english: "Could not determine your current coordinates. Try again in an open area.", .kazakh: "Ағымдағы координаттарды анықтау мүмкін болмады. Ашық жерде қайта байқаңыз."],
        "map.emptyPeakName": [.russian: "Название вершины пустое", .english: "Peak name is empty", .kazakh: "Шың атауы бос"],
        "map.peakAlreadyAdded": [.russian: "Данный объект уже есть в разделе «Мои открытия»", .english: "This peak is already in My Discoveries", .kazakh: "Бұл нысан «Менің жаңалықтарым» бөлімінде бар"],
        "map.peakPending": [.russian: "Открытие уже сохранена на телефоне и отправится в БД при появлении сети", .english: "The discovery is already saved on this phone and will be sent to the database when the network is available", .kazakh: "Жаңалық телефонда сақталды және желі пайда болғанда дерекқорға жіберіледі"],
        "map.peakAdded": [.russian: "Вершина добавлена в «Мои открытия»", .english: "Peak added to My Discoveries", .kazakh: "Шың «Менің жаңалықтарыма» қосылды"],
        "map.peakSavedOffline": [.russian: "Место сохранено на телефоне и отправится в БД при появлении сети", .english: "The object saved on this phone and will be sent to the database when the network is available", .kazakh: "Нысан телефонда сақталды және желі пайда болғанда дерекқорға жіберіледі"],
        "map.addedToFavorites": [.russian: "Добавлено в избранное", .english: "Added to favorites", .kazakh: "Таңдаулыға қосылды"],
        "map.removedFromFavorites": [.russian: "Убрано из избранного", .english: "Removed from favorites", .kazakh: "Таңдаулыдан алынды"],
        "map.viewTimings": [.russian: "Посмотреть тайминги", .english: "View timings", .kazakh: "Таймингтерді көру"],
        "map.weather": [.russian: "Погода", .english: "Weather", .kazakh: "Ауа райы"],
        "map.whatToTake": [.russian: "Что взять", .english: "What to take", .kazakh: "Не алу керек"],

        "auto.routeName": [.russian: "Маршрут на %@", .english: "Route to %@", .kazakh: "%@ маршруты"],
        "auto.durationBadge": [.russian: "Подъём ~%@ пешком", .english: "Ascent ~%@ on foot", .kazakh: "Көтерілу ~%@ жаяу"],
        "auto.durationDays": [.russian: "Восхождение ~%@", .english: "Ascent ~%@", .kazakh: "Шығу ~%@"],
        "auto.durationDaysAcclim": [.russian: "Восхождение ~%@ (вкл. %@ акклиматизации)", .english: "Ascent ~%@ (incl. %@ acclimatization)", .kazakh: "Шығу ~%@ (бейімделу %@ қоса)"],
        "auto.minutes": [.russian: "%d мин", .english: "%d min", .kazakh: "%d мин"],
        "auto.hoursOnly": [.russian: "%d ч", .english: "%d h", .kazakh: "%d сағ"],
        "auto.hoursMinutes": [.russian: "%d ч %d мин", .english: "%d h %d min", .kazakh: "%d сағ %d мин"],
        "auto.building": [.russian: "Строим маршрут…", .english: "Building route…", .kazakh: "Маршрут құрылуда…"],
        "auto.baseCamp": [.russian: "Базовый лагерь", .english: "Base camp", .kazakh: "Базалық лагерь"],
        "auto.unavailable": [.russian: "Автомаршрут недоступен для этого пика", .english: "An auto-route is not available for this peak", .kazakh: "Бұл шыңға автомаршрут қолжетімсіз"],
        "map.inProgress": [.russian: "В пути", .english: "On the way", .kazakh: "Жолда"],
        "map.travelTime": [.russian: "время в пути", .english: "travel time", .kazakh: "жол уақыты"],
        "map.distance": [.russian: "расстояние", .english: "distance", .kazakh: "қашықтық"],
        "map.conquered": [.russian: "Покорено", .english: "Conquered", .kazakh: "Бағындырылды"],
        "map.conquerPeak": [.russian: "Покорить пик", .english: "Conquer peak", .kazakh: "Шыңды бағындыру"],

        "safety.responsibility": [.russian: "Ответственность за безопасность", .english: "Safety responsibility", .kazakh: "Қауіпсіздік жауапкершілігі"],
        "safety.disclaimer": [.russian: "Маршрут проходит в условиях природного рельефа, погода в горах может меняться быстро и без предупреждения. Начиная маршрут, вы подтверждаете, что оцениваете свои силы самостоятельно и несёте личную ответственность за собственную безопасность.", .english: "The route crosses natural terrain, and mountain weather can change quickly without warning. By starting the route, you confirm that you assess your abilities yourself and take personal responsibility for your safety.", .kazakh: "Маршрут табиғи бедер жағдайында өтеді, таудағы ауа райы тез әрі ескертусіз өзгеруі мүмкін. Маршрутты бастай отырып, сіз өз мүмкіндігіңізді өзіңіз бағалайтыныңызды және жеке қауіпсіздігіңіз үшін жеке жауапты екеніңізді растайсыз."],
        "safety.checkBeforeStart": [.russian: "Проверьте перед стартом", .english: "Check before starting", .kazakh: "Бастар алдында тексеріңіз"],
        "safety.whatToTakeTitle": [.russian: "Что взять с собой", .english: "What to take", .kazakh: "Өзіңізбен не алу керек"],
        "safety.alpineShort": [.russian: "Серьёзный маршрут: нужно альпснаряжение", .english: "Serious route: alpine gear required", .kazakh: "Күрделі маршрут: альпжабдық қажет"],
        "safety.alpineWarning": [.russian: "Маршрут занимает от 12 часов — это серьёзный выход. Нужны альпинистское снаряжение, навыки и, скорее всего, ночёвка. Не выходите в одиночку и без подготовки.", .english: "The route takes 12+ hours — this is a serious outing. Mountaineering gear, skills and most likely an overnight stay are required. Do not go alone or unprepared.", .kazakh: "Маршрут 12 сағаттан асады — бұл күрделі шығу. Альпинистік жабдық, дағды және, сірә, түнеу қажет. Жалғыз әрі дайындықсыз шықпаңыз."],
        "safety.provisionsTitle": [.russian: "Запас на поход", .english: "Provisions", .kazakh: "Азық-түлік қоры"],
        "safety.provisionsDays": [.russian: "~%d дн в пути", .english: "~%d days on route", .kazakh: "~%d күн жолда"],
        "safety.provisionsWater": [.russian: "Вода ~%d л", .english: "Water ~%d L", .kazakh: "Су ~%d л"],
        "safety.provisionsFood": [.russian: "Еда ~%d ккал", .english: "Food ~%d kcal", .kazakh: "Тамақ ~%d ккал"],
        "safety.provisionsAcclimNote": [.russian: "%d дн хода + %d дн акклиматизации", .english: "%d days hiking + %d days acclimatization", .kazakh: "%d күн жүру + %d күн бейімделу"],
        "safety.acclimShort": [.russian: "Выше 4500 м: нужна акклиматизация", .english: "Above 4500 m: acclimatization needed", .kazakh: "4500 м-ден жоғары: бейімделу қажет"],
        "safety.acclimWarning": [.russian: "Пик выше 4500 м — акклиматизация обязательна. Заложите ~%d дн на акклиматизацию перед восхождением.", .english: "Peak above 4500 m — acclimatization is mandatory. Plan ~%d day(s) to acclimatize before the ascent.", .kazakh: "Шың 4500 м-ден жоғары — бейімделу міндетті. Шығар алдында ~%d күн бейімделуге жоспарлаңыз."],
        "safety.readyStart": [.russian: "Я готов(а), начать маршрут", .english: "I am ready to start the route", .kazakh: "Дайынмын, маршрутты бастау"],
        "safety.easyWalk": [.russian: "Лёгкий прогулочный маршрут", .english: "Easy walking route", .kazakh: "Жеңіл серуендеу маршруты"],
        "safety.medium": [.russian: "Маршрут средней сложности", .english: "Moderate route", .kazakh: "Орташа күрделіктегі маршрут"],
        "safety.technical": [.russian: "Высотный технический маршрут", .english: "High-altitude technical route", .kazakh: "Биік таулы техникалық маршрут"],
        "safety.waterfall": [.russian: "Лёгкая прогулка к водопаду", .english: "Easy walk to a waterfall", .kazakh: "Сарқырамаға жеңіл серуен"],
        "safety.glacier": [.russian: "Ледник — зона повышенного риска", .english: "Glacier - high-risk area", .kazakh: "Мұздық — қаупі жоғары аймақ"],
        "peak.confirmedTitle": [.russian: "Пик покорён!", .english: "Peak conquered!", .kazakh: "Шың бағындырылды!"],
        "peak.takePhoto": [.russian: "Сделать фото", .english: "Take photo", .kazakh: "Фото түсіру"],
        "peak.defaultBackground": [.russian: "Стандартный фон", .english: "Default background", .kazakh: "Әдепкі фон"],
        "story.shareToInstagram": [.russian: "Поделиться в Instagram", .english: "Share to Instagram", .kazakh: "Instagram-да бөлісу"],
        "story.savedToGallery": [.russian: "Сохранено в галерею", .english: "Saved to gallery", .kazakh: "Галереяға сақталды"],
        "story.savedOffline": [.russian: "Карточка сохранена! Мы напомним выложить её, когда вы снова окажетесь в сети.", .english: "Card saved! We'll remind you to post it once you're back online.", .kazakh: "Карточка сақталды! Қайта желіге қосылғанда оны жариялауды еске саламыз."],
        "story.pushTitle": [.russian: "Снова на связи!", .english: "Back online!", .kazakh: "Қайта желідесіз!"],
        "story.pushBody": [.russian: "Карточка похода готова к публикации", .english: "Your hike card is ready to share", .kazakh: "Жорық карточкасы жариялауға дайын"],
        "story.bannerTitle": [.russian: "Карточка готова", .english: "Card ready", .kazakh: "Карточка дайын"],
        "story.bannerSubtitle": [.russian: "Нажмите, чтобы опубликовать", .english: "Tap to publish", .kazakh: "Жариялау үшін басыңыз"],
        "story.conquered": [.russian: "ПИК ПОКОРЁН", .english: "PEAK CONQUERED", .kazakh: "ШЫҢ БАҒЫНДЫРЫЛДЫ"],
        "story.distance": [.russian: "ДИСТАНЦИЯ", .english: "DISTANCE", .kazakh: "ҚАШЫҚТЫҚ"],
        "story.elevationGain": [.russian: "НАБОР ВЫСОТЫ", .english: "ELEVATION GAIN", .kazakh: "БИІКТІК ЖИНАУ"],
        "story.time": [.russian: "ВРЕМЯ", .english: "TIME", .kazakh: "УАҚЫТ"],
        "story.traverseComplete": [.russian: "ТРАВЕРС ЗАВЕРШЁН", .english: "TRAVERSE COMPLETE", .kazakh: "ТРАВЕРС АЯҚТАЛДЫ"],
        "story.peaksPerDay": [.russian: "%d ПИКОВ ЗА ДЕНЬ", .english: "%d PEAKS IN A DAY", .kazakh: "БІР КҮНДЕ %d ШЫҢ"],
        "story.durationFormat": [.russian: "%dч %02dм", .english: "%dh %02dm", .kazakh: "%dсағ %02dм"],
        "safety.route": [.russian: "Маршрут", .english: "Route", .kazakh: "Маршрут"],
        "safety.technicalWarning": [.russian: "Это высотный технический маршрут. Рекомендуется идти с опытным гидом или группой, особенно если у вас нет опыта высотных восхождений.", .english: "This is a high-altitude technical route. Going with an experienced guide or group is recommended, especially if you have no high-altitude climbing experience.", .kazakh: "Бұл биік таулы техникалық маршрут. Әсіресе биіктікке шығу тәжірибеңіз болмаса, тәжірибелі гидпен немесе топпен жүру ұсынылады."],
        "safety.glacierWarning": [.russian: "На леднике есть риск трещин, скрытых под снегом. Настоятельно рекомендуется идти только с опытным гидом и в связке.", .english: "On the glacier there is a risk of crevasses hidden under snow. Going only with an experienced guide and roped team is strongly recommended.", .kazakh: "Мұздықта қар астында жасырылған жарықтар қаупі бар. Тек тәжірибелі гидпен және байланыста жүру қатаң ұсынылады."],
        "safety.easyItems": [.russian: "Вода — минимум 1–1.5 л|Головной убор от солнца|Солнцезащитный крем SPF 30+|Удобная закрытая обувь (кроссовки или лёгкие треккинговые)|Лёгкий перекус (орехи, фрукты, батончики)|Пауэрбанк для телефона|Ветровка на случай смены погоды", .english: "Water - at least 1-1.5 L|Sun hat|SPF 30+ sunscreen|Comfortable closed shoes (sneakers or light trekking shoes)|Light snack (nuts, fruit, bars)|Phone power bank|Windbreaker in case the weather changes", .kazakh: "Су — кемінде 1–1.5 л|Күннен қорғайтын бас киім|SPF 30+ күннен қорғау кремі|Ыңғайлы жабық аяқ киім (кроссовка немесе жеңіл треккинг)|Жеңіл тамақ (жаңғақ, жеміс, батончик)|Телефонға пауэрбанк|Ауа райы өзгерсе деп жел өтпейтін куртка"],
        "safety.mediumItems": [.russian: "Вода — не менее 2 л|Солнцезащитный крем SPF 50+|Пауэрбанк (полностью заряженный)|Обильное количество еды — калорийные перекусы (орехи, сухофрукты, шоколад)|Треккинговые ботинки с хорошим протектором|Треккинговые палки|Тёплая кофта/флиска — на высоте резко холодает|Ветро-влагозащитная куртка|Небольшая аптечка первой помощи|Фонарик или headlamp на случай задержки в темноте", .english: "Water - at least 2 L|SPF 50+ sunscreen|Fully charged power bank|Plenty of food - high-calorie snacks (nuts, dried fruit, chocolate)|Trekking boots with good tread|Trekking poles|Warm sweater/fleece - it gets cold quickly at altitude|Windproof and waterproof jacket|Small first-aid kit|Flashlight or headlamp in case you are delayed after dark", .kazakh: "Су — кемінде 2 л|SPF 50+ күннен қорғау кремі|Пауэрбанк (толық зарядталған)|Мол тамақ — калориясы жоғары тағамдар (жаңғақ, кептірілген жеміс, шоколад)|Жақсы протекторлы треккинг бәтеңкесі|Треккинг таяқтары|Жылы кофта/флис — биіктікте күрт суытады|Жел-ылғалдан қорғайтын куртка|Шағын алғашқы көмек қобдишасы|Қараңғыда кешіксеңіз деп қол шамы немесе headlamp"],
        "safety.technicalItems": [.russian: "Вода 2–3 л (+ возможность кипячения/фильтрации на месте)|Высококалорийное питание на весь день + аварийный запас|Полный комплект тёплой одежды (термобельё, флис, пуховка)|Треккинговые ботинки с жёсткой подошвой|Каска|Треккинговые палки|Солнцезащитные очки категории 3–4 (важно на снегу и льду)|Крем SPF 50+ и гигиеническая помада с защитой от солнца|Пауэрбанк + телефон заряжен на 100%|Аптечка первой помощи и термоодеяло|Сообщите кому-то маршрут и контрольное время возврата", .english: "Water 2-3 L (+ ability to boil/filter on site)|High-calorie food for the full day + emergency reserve|Full warm clothing set (thermal base layer, fleece, down jacket)|Stiff-soled trekking boots|Helmet|Trekking poles|Category 3-4 sunglasses (important on snow and ice)|SPF 50+ cream and sun-protective lip balm|Power bank + phone charged to 100%|First-aid kit and thermal blanket|Tell someone your route and expected return time", .kazakh: "Су 2–3 л (+ орнында қайнату/сүзу мүмкіндігі)|Күні бойына калориясы жоғары тамақ + апаттық қор|Жылы киімнің толық жиынтығы (термокиім, флис, мамық куртка)|Қатты табанды треккинг бәтеңкесі|Каска|Треккинг таяқтары|3–4 санатты күннен қорғау көзілдірігі (қар мен мұзда маңызды)|SPF 50+ крем және күннен қорғайтын гигиеналық далап|Пауэрбанк + телефон 100% зарядталған|Алғашқы көмек қобдишасы және жылу көрпесі|Біреуге маршрутты және қайту уақытын хабарлаңыз"],
        "safety.waterfallItems": [.russian: "Вода 1–1.5 л|Нескользящая закрытая обувь — камни у воды часто мокрые и скользкие|Солнцезащитный крем|Лёгкий перекус|Сменные носки, если планируете подходить близко к воде", .english: "Water 1-1.5 L|Non-slip closed shoes - rocks near water are often wet and slippery|Sunscreen|Light snack|Spare socks if you plan to get close to the water", .kazakh: "Су 1–1.5 л|Таймайтын жабық аяқ киім — су маңындағы тастар жиі дымқыл әрі тайғақ|Күннен қорғау кремі|Жеңіл тамақ|Суға жақын барсаңыз деп ауыстыратын шұлық"],
        "safety.glacierItems": [.russian: "Вода 2 л|Кошки и ледоруб — обязательны при выходе на лёд|Каска|Верёвка и обвязка (при выходе с гидом/группой)|Солнцезащитные очки категории 4 (защита от снежной слепоты)|Крем SPF 50+, включая защиту губ|Тёплая непродуваемая одежда|Треккинговые ботинки, совместимые с кошками|Пауэрбанк", .english: "Water 2 L|Crampons and ice axe - required when stepping onto ice|Helmet|Rope and harness (when going with a guide/group)|Category 4 sunglasses (snow blindness protection)|SPF 50+ cream, including lip protection|Warm windproof clothing|Trekking boots compatible with crampons|Power bank", .kazakh: "Су 2 л|Мысықтар мен мұз балта — мұзға шыққанда міндетті|Каска|Арқан және белбеу (гид/топпен шыққанда)|4 санатты күннен қорғау көзілдірігі (қардан соқырлықтан қорғау)|SPF 50+ крем, ерін қорғанысын қоса|Жылы, жел өтпейтін киім|Мысықтарға үйлесімді треккинг бәтеңкесі|Пауэрбанк"],
        "safety.defaultItems": [.russian: "Вода — не менее 1.5–2 л|Солнцезащитный крем|Удобная закрытая обувь|Перекус|Пауэрбанк", .english: "Water - at least 1.5-2 L|Sunscreen|Comfortable closed shoes|Snack|Power bank", .kazakh: "Су — кемінде 1.5–2 л|Күннен қорғау кремі|Ыңғайлы жабық аяқ киім|Тамақ|Пауэрбанк"],

        "timings.noPoints": [.russian: "Для этого маршрута пока нет точек с таймингами.", .english: "There are no timing points for this route yet.", .kazakh: "Бұл маршрутта әзірге тайминг нүктелері жоқ."],
        "timings.placeholder": [.russian: "напр. 09:30 – 10:00", .english: "e.g. 09:30 – 10:00", .kazakh: "мыс. 09:30 – 10:00"],
        "timings.routeTitle": [.russian: "Тайминги маршрута", .english: "Route timings", .kazakh: "Маршрут таймингтері"],

        "branding.recordedIn": [.russian: "Записано в %@", .english: "Recorded in %@", .kazakh: "%@-та жазылды"],

        "weather.atCenter": [.russian: "Погода в этой точке", .english: "Weather at this point", .kazakh: "Осы нүктедегі ауа райы"],
        "weather.tempByHour": [.russian: "Температура по часам", .english: "Hourly temperature", .kazakh: "Сағаттық температура"],
        "weather.uvByHour": [.russian: "УФ-индекс по часам", .english: "Hourly UV index", .kazakh: "Сағаттық УК-индексі"],
        "weather.today": [.russian: "сегодня", .english: "today", .kazakh: "бүгін"],
        "weather.feelsLike": [.russian: "Ощущается как", .english: "Feels like", .kazakh: "Сезіну бойынша"],
        "weather.humidity": [.russian: "Влажность", .english: "Humidity", .kazakh: "Ылғалдылық"],
        "weather.wind": [.russian: "Ветер", .english: "Wind", .kazakh: "Жел"],
        "weather.gusts": [.russian: "порывы", .english: "gusts", .kazakh: "екпіні"],
        "weather.visibility": [.russian: "Видимость", .english: "Visibility", .kazakh: "Көріну"],
        "weather.uvIndex": [.russian: "УФ-индекс", .english: "UV index", .kazakh: "УК-индексі"],
        "weather.sun": [.russian: "Солнце", .english: "Sun", .kazakh: "Күн"],
        "weather.sunrise": [.russian: "восход", .english: "sunrise", .kazakh: "күн шығу"],
        "weather.sunset": [.russian: "закат", .english: "sunset", .kazakh: "күн бату"],
        "weather.daylightLabel": [.russian: "световой день", .english: "daylight", .kazakh: "жарық күн"],
        "weather.feelsShort": [.russian: "ощущается", .english: "feels", .kazakh: "сезінуі"],
        "weather.daylight": [.russian: "%d ч %d мин", .english: "%d h %d min", .kazakh: "%d сағ %d мин"],
        "weather.uv.low": [.russian: "низкий", .english: "low", .kazakh: "төмен"],
        "weather.uv.moderate": [.russian: "умеренный", .english: "moderate", .kazakh: "орташа"],
        "weather.uv.high": [.russian: "высокий", .english: "high", .kazakh: "жоғары"],
        "weather.uv.veryHigh": [.russian: "очень высокий", .english: "very high", .kazakh: "өте жоғары"],
        "weather.uv.extreme": [.russian: "экстремальный", .english: "extreme", .kazakh: "экстремалды"],
        "weather.compass": [.russian: "С|СВ|В|ЮВ|Ю|ЮЗ|З|СЗ", .english: "N|NE|E|SE|S|SW|W|NW", .kazakh: "С|СШ|Ш|ОШ|О|ОБ|Б|СБ"],
        "weather.uvFootnote.boosted": [.russian: "УФ скорректирован на высоту пика: +%d%% к данным модели (оценка, ~10%% на 1000 м). ", .english: "UV adjusted for peak altitude: +%d%% to model data (estimate, ~10%% per 1000 m). ", .kazakh: "УК шың биіктігіне түзетілді: модель деректеріне +%d%% (бағалау, 1000 м-ге ~10%%). "],
        "weather.uvFootnote.plain": [.russian: "Данные модели, без поправки на высоту. ", .english: "Model data, without altitude correction. ", .kazakh: "Модель деректері, биіктікке түзетусіз. "],
        "weather.uvFootnote.snow": [.russian: "На снегу и ледниках реальный УФ может быть заметно выше: свежий снег отражает до 80% излучения.", .english: "On snow and glaciers the real UV can be noticeably higher: fresh snow reflects up to 80% of radiation.", .kazakh: "Қар мен мұздықта нақты УК айтарлықтай жоғары болуы мүмкін: жаңа қар сәуленің 80%-на дейінін шағылыстырады."],

        "weather.condition": [.russian: "Погода", .english: "Weather", .kazakh: "Ауа райы"],
        "weather.conditionByHour": [.russian: "Погода по часам", .english: "Hourly weather", .kazakh: "Сағаттық ауа райы"],
        "weather.cond.clear": [.russian: "Ясно", .english: "Clear", .kazakh: "Ашық"],
        "weather.cond.mainlyClear": [.russian: "Малооблачно", .english: "Mainly clear", .kazakh: "Негізінен ашық"],
        "weather.cond.partlyCloudy": [.russian: "Переменная облачность", .english: "Partly cloudy", .kazakh: "Айнымалы бұлттылық"],
        "weather.cond.overcast": [.russian: "Пасмурно", .english: "Overcast", .kazakh: "Бұлтты"],
        "weather.cond.fog": [.russian: "Туман", .english: "Fog", .kazakh: "Тұман"],
        "weather.cond.drizzle": [.russian: "Морось", .english: "Drizzle", .kazakh: "Себелеген жаңбыр"],
        "weather.cond.rain": [.russian: "Дождь", .english: "Rain", .kazakh: "Жаңбыр"],
        "weather.cond.showers": [.russian: "Ливень", .english: "Showers", .kazakh: "Нөсер"],
        "weather.cond.snow": [.russian: "Снег", .english: "Snow", .kazakh: "Қар"],
        "weather.cond.thunderstorm": [.russian: "Гроза", .english: "Thunderstorm", .kazakh: "Найзағай"],
        "weather.cond.cloudy": [.russian: "Облачно", .english: "Cloudy", .kazakh: "Бұлтты"],

        "unit.km": [.russian: "км", .english: "km", .kazakh: "км"],
        "unit.ms": [.russian: "м/с", .english: "m/s", .kazakh: "м/с"],

        "error.generic": [.russian: "Ошибка: %@", .english: "Error: %@", .kazakh: "Қате: %@"],
        "error.profileUpdate": [.russian: "Ошибка обновления профиля: %@", .english: "Profile update error: %@", .kazakh: "Профильді жаңарту қатесі: %@"],
        "error.nicknameCheck": [.russian: "Ошибка проверки никнейма: %@", .english: "Nickname check error: %@", .kazakh: "Лақап атты тексеру қатесі: %@"],
        "error.dataSave": [.russian: "Ошибка сохранения данных: %@", .english: "Data save error: %@", .kazakh: "Деректерді сақтау қатесі: %@"],
        "error.signOut": [.russian: "Ошибка при выходе: %@", .english: "Sign-out error: %@", .kazakh: "Шығу қатесі: %@"],
        "error.search": [.russian: "Ошибка поиска: %@", .english: "Search error: %@", .kazakh: "Іздеу қатесі: %@"],
        "error.requestSend": [.russian: "Не удалось отправить запрос: %@", .english: "Failed to send request: %@", .kazakh: "Сұранысты жіберу мүмкін болмады: %@"],
        "error.confirm": [.russian: "Ошибка подтверждения: %@", .english: "Confirmation error: %@", .kazakh: "Растау қатесі: %@"]
    ]
}

enum PlaceNameLocalizer {
    static func localized(_ value: String) -> String {
        switch AppLanguage.current {
        case .russian:
            return value
        case .english:
            if let pair = names[value] { return pair.en }
            return transliterate(value, englishWords)
        case .kazakh:
            if let pair = names[value] { return pair.kk }
            return transliterate(value, kazakhWords)
        }
    }

    // en — английское название, kk — казахское.
    private static let names: [String: (en: String, kk: String)] = [
        "Гора Фурманова 3053м": ("Mount Furmanov 3053 m", "Фурманов тауы 3053 м"),
        "Гора Туран 3970 м": ("Turan Mountain 3970 m", "Тұран тауы 3970 м"),
        "Гора Турист 3954 м": ("Turist Mountain 3954 m", "Турист тауы 3954 м"),
        "Пик Панорама 3260 м": ("Panorama Peak 3260 m", "Панорама шыңы 3260 м"),
        "Пик Талгар 5017 м": ("Talgar Peak 5017 m", "Талғар шыңы 5017 м"),
        "Пик Титова 3871 м": ("Titov Peak 3871 m", "Титов шыңы 3871 м"),
        "Большой Алматинский пик 3681 м": ("Big Almaty Peak 3681 m", "Үлкен Алматы шыңы 3681 м"),
        "Большой Алматинский пик 3681м": ("Big Almaty Peak 3681 m", "Үлкен Алматы шыңы 3681 м"),
        "Пик Чимбулачка 3450 м": ("Chimbulachka Peak 3450 m", "Шымбұлақша шыңы 3450 м"),
        "Пик Алматы 4376 м": ("Almaty Peak 4376 m", "Алматы шыңы 4376 м"),
        "Вершина Комсомол 4376 м": ("Komsomol Summit 4376 m", "Комсомол шыңы 4376 м"),
        "Вершина Актау 4626 м": ("Aktau Summit 4626 m", "Ақтау шыңы 4626 м"),
        "Вершина Металлург 4575 м": ("Metallurg Summit 4575 m", "Металлург шыңы 4575 м"),
        "Пик Молодая Гвардия 4400 м": ("Molodaya Gvardiya Peak 4400 m", "Молодая Гвардия шыңы 4400 м"),
        "Вершина Школьник 3800 м": ("Shkolnik Summit 3800 m", "Школьник шыңы 3800 м"),
        "Пик Эдельвейс 3605 м": ("Edelweiss Peak 3605 m", "Эдельвейс шыңы 3605 м"),
        "Пик Скалистый 3332 м": ("Skalisty Peak 3332 m", "Скалистый шыңы 3332 м"),
        "Пик Погребецкого 4231 м": ("Pogrebetsky Peak 4231 m", "Погребецкий шыңы 4231 м"),
        "Бутаковский водопад 2080 м": ("Butakovsky Waterfall 2080 m", "Бутаков сарқырамасы 2080 м"),
        "Пик Карнизный 4075 м": ("Karnizny Peak 4075 m", "Карнизный шыңы 4075 м"),
        "Поляна Терра": ("Terra Glade", "Терра алаңы"),
        "Гора Еловая 2330 м": ("Elovaya Mountain 2330 m", "Еловая тауы 2330 м"),
        "Гора Мохнатка 2280 м": ("Mokhnatka Mountain 2280 m", "Мохнатка тауы 2280 м"),
        "Гора Тыныштау 2150 м": ("Tynyshtau Mountain 2150 m", "Тыныштау тауы 2150 м"),
        "Пик Башута 3355 м": ("Bashuta Peak 3355 m", "Башута шыңы 3355 м"),
        "Пик Треугольник 3673 м": ("Triangle Peak 3673 m", "Үшбұрыш шыңы 3673 м"),
        "Пик Треугольник 3637 м": ("Triangle Peak 3637 m", "Үшбұрыш шыңы 3637 м"),
        "Гора Смотровая 2350 м": ("Smotrovaya Mountain 2350 m", "Смотровая тауы 2350 м"),
        "Пик Кумбель 3180 м": ("Kumbel Peak 3180 m", "Көмбел шыңы 3180 м"),
        "Пик Букреева 3010 м": ("Bukreev Peak 3010 m", "Букреев шыңы 3010 м"),
        "Вершина Маяковского 4208 м": ("Mayakovsky Summit 4208 m", "Маяковский шыңы 4208 м"),
        "Пик им. Валерия Хрищатого 3950": ("Valeriy Khrishchaty Peak 3950", "Валерий Хрищатый шыңы 3950"),
        "Пик Память 3652 м": ("Pamyat Peak 3652 m", "Память шыңы 3652 м"),
        "Пик Памяти 4000 м": ("Pamyati Peak 4000 m", "Памяти шыңы 4000 м"),
        "Пик Локомотив 4209 м": ("Lokomotiv Peak 4209 m", "Локомотив шыңы 4209 м"),
        "Пик Приборная 3330 м": ("Pribornaya Peak 3330 m", "Приборная шыңы 3330 м"),
        "Пик Медик 3492 м": ("Medik Peak 3492 m", "Медик шыңы 3492 м"),
        "Пик Мынжылкы 3670 м": ("Mynzhylky Peak 3670 m", "Мыңжылқы шыңы 3670 м"),
        "Пик Молодежный 4147 м": ("Molodezhny Peak 4147 m", "Молодежный шыңы 4147 м"),
        "Пик 50 лет ВЛКСМ 4020 м": ("50 Years of VLKSM Peak 4020 m", "ВЛКСМ-ге 50 жыл шыңы 4020 м"),
        "Пик Марьяшева 4000 м": ("Maryashev Peak 4000 m", "Марьяшев шыңы 4000 м"),
        "Пик Кантбастау 4570 м": ("Kantbastau Peak 4570 m", "Қантбастау шыңы 4570 м"),
        "Вершина 25 лет Казахстана 4496 м": ("25 Years of Kazakhstan Summit 4496 m", "Қазақстанның 25 жылдығы шыңы 4496 м"),
        "Пик Искра 4179 м": ("Iskra Peak 4179 m", "Искра шыңы 4179 м"),
        "Пик им. Сатпаева 4317 м": ("Satpayev Peak 4317 m", "Сәтбаев шыңы 4317 м"),
        "Пик Советских альпинистов 4379 м": ("Soviet Alpinists Peak 4379 m", "Кеңес альпинистері шыңы 4379 м"),
        "Пик СГУ 4464 м": ("SGU Peak 4464 m", "СГУ шыңы 4464 м"),
        "Пик Пушкина 4386 м": ("Pushkin Peak 4386 m", "Пушкин шыңы 4386 м"),
        "Вершина Богатырь 4580 м": ("Bogatyr Summit 4580 m", "Богатырь шыңы 4580 м"),
        "Вершина Фрунзе 4450 м": ("Frunze Summit 4450 m", "Фрунзе шыңы 4450 м"),
        "Пик Каменский 3674 м": ("Kamensky Peak 3674 m", "Каменский шыңы 3674 м"),
        "Пик Гигант 4250 м": ("Gigant Peak 4250 m", "Гигант шыңы 4250 м"),
        "Вершина Три Брата 2860 м": ("Three Brothers Summit 2860 m", "Үш бауырлас шыңы 2860 м"),
        "Скалы Три Брата 2860 м": ("Three Brothers Rocks 2860 m", "Үш бауырлас жартастары 2860 м"),
        "Вершина Виктора Цоя 3781 м": ("Viktor Tsoi Summit 3781 m", "Виктор Цой шыңы 3781 м"),
        "Большое Алматинское Озеро": ("Big Almaty Lake", "Үлкен Алматы көлі"),
        "Ледник Туюк-Су 3450 м": ("Tuyuk-Su Glacier 3450 m", "Тұйықсу мұздығы 3450 м"),
        "Ледник Богдановича (3374-4376)м": ("Bogdanovich Glacier (3374-4376) m", "Богданович мұздығы (3374-4376) м"),
        "Ледник Абая 3745 м": ("Abai Glacier 3745 m", "Абай мұздығы 3745 м"),
        "Верхний Бутаковский Водопад": ("Upper Butakovsky Waterfall", "Жоғарғы Бутаков сарқырамасы"),
        "Водопад Весенний": ("Vesenniy Waterfall", "Весенний сарқырамасы"),
        "Черный Водопад 2700 м": ("Black Waterfall 2700 m", "Қара сарқырама 2700 м"),
        "Водопад Шукур": ("Shukur Waterfall", "Шұқыр сарқырамасы"),
        "Водопад Батарейка": ("Batareyka Waterfall", "Батарейка сарқырамасы"),
        "Водопад Алатас 2011 м": ("Alatas Waterfall 2011 m", "Алатас сарқырамасы 2011 м"),
        "Водопад Девичьи Слезы 1900 м": ("Maiden's Tears Waterfall 1900 m", "Қыз жасы сарқырамасы 1900 м"),
        "Водопад Медвежий 1520 м": ("Medvezhiy Waterfall 1520 m", "Аю сарқырамасы 1520 м"),
        "Водопады Горельник": ("Gorelnik Waterfalls", "Горельник сарқырамалары"),
        "Водопад Хоббитов": ("Hobbit Waterfall", "Хоббиттер сарқырамасы"),
        "Кок Жайлау 2250 м": ("Kok Zhailau 2250 m", "Көк Жайлау 2250 м"),
        "Медео": ("Medeu", "Медеу"),
        "Пик Фурманова": ("Furmanov Peak", "Фурманов шыңы"),
        "Алма-Арасан": ("Alma-Arasan", "Алма-Арасан"),
        "БАП 3681 м": ("Big Almaty Peak 3681 m", "Үлкен Алматы шыңы 3681 м"),
        "БАО - короткий маршрут (7.8 км)": ("Big Almaty Lake - short route (7.8 km)", "Үлкен Алматы көлі - қысқа маршрут (7.8 км)"),
        "БАО по трубе (12 км)": ("Big Almaty Lake via the pipe (12 km)", "Үлкен Алматы көлі құбыр арқылы (12 км)"),
        "Экопост": ("Eco post", "Экопост"),
        "Титова (9.2 км)": ("Titov (9.2 km)", "Титов (9.2 км)"),
        "Пик Титова": ("Titov Peak", "Титов шыңы"),
        "Пик Карнизный": ("Karnizny Peak", "Карнизный шыңы"),
        "Медео - Пик Фурманова": ("Medeu - Furmanov Peak", "Медеу - Фурманов шыңы"),
        "Алма-Арасан - БАП": ("Alma-Arasan - Big Almaty Peak", "Алма-Арасан - Үлкен Алматы шыңы")
    ]

    // Запасной вариант для объектов без точного перевода: замена типовых слов.
    // Длинные варианты идут раньше коротких (Водопады → Водопад).
    private static let englishWords: [(String, String)] = [
        ("Большое Алматинское Озеро", "Big Almaty Lake"),
        ("БАО", "Big Almaty Lake"),
        ("Водопады", "Waterfalls"),
        ("Водопад", "Waterfall"),
        ("водопад", "waterfall"),
        ("Вершина", "Summit"),
        ("вершина", "summit"),
        ("Пик", "Peak"),
        ("пик", "peak"),
        ("Гора", "Mount"),
        ("гора", "mountain"),
        ("Ледник", "Glacier"),
        ("ледник", "glacier"),
        ("Скалы", "Rocks"),
        ("Озеро", "Lake"),
        ("км", "km"),
        ("м", "m")
    ]

    private static let kazakhWords: [(String, String)] = [
        ("Большое Алматинское Озеро", "Үлкен Алматы көлі"),
        ("БАО", "Үлкен Алматы көлі"),
        ("Водопады", "Сарқырамалар"),
        ("Водопад", "Сарқырама"),
        ("водопад", "сарқырама"),
        ("Вершина", "Шың"),
        ("вершина", "шың"),
        ("Пик", "Шың"),
        ("пик", "шың"),
        ("Гора", "Тау"),
        ("гора", "тау"),
        ("Ледник", "Мұздық"),
        ("ледник", "мұздық"),
        ("Скалы", "Жартастар"),
        ("Озеро", "Көл")
    ]

    private static func transliterate(_ value: String, _ replacements: [(String, String)]) -> String {
        var result = value
        for (source, target) in replacements {
            result = result.replacingOccurrences(of: source, with: target)
        }
        return result
    }
}

extension String {
    var localizedPlaceName: String { L10n.place(self) }
}

extension Trail {
    var localizedName: String { L10n.place(name) }
    var localizedStartTitle: String { L10n.place(startTitle) }
    var localizedEndTitle: String { L10n.place(endTitle) }
    var localizedDurationText: String { L10n.duration(timeBadge) }
}

extension Peak {
    var localizedName: String { L10n.place(name) }
}
