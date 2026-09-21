import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case russian = "ru"
    case english = "en"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .russian: return "Русский"
        case .english: return "English"
        }
    }

    static var current: AppLanguage {
        let code = UserDefaults.standard.string(forKey: "appLanguage") ?? AppLanguage.russian.rawValue
        return AppLanguage(rawValue: code) ?? .russian
    }
}

enum L10n {
    static func t(_ key: String) -> String {
        translations[key]?[AppLanguage.current] ?? translations[key]?[.russian] ?? key
    }

    static func formatted(_ key: String, _ arguments: CVarArg...) -> String {
        String(format: t(key), arguments: arguments)
    }

    static func place(_ value: String) -> String {
        PlaceNameLocalizer.localized(value)
    }

    static func duration(_ value: String) -> String {
        guard AppLanguage.current == .english else { return value }
        if let exact = durationTranslations[value] { return exact }
        return value
            .replacingOccurrences(of: "Подъем", with: "Ascent")
            .replacingOccurrences(of: "часов", with: "hours")
            .replacingOccurrences(of: "часа", with: "hours")
            .replacingOccurrences(of: " ч ", with: " h ")
            .replacingOccurrences(of: " мин", with: " min")
            .replacingOccurrences(of: "туда и обратно", with: "round trip")
            .replacingOccurrences(of: "В среднем темпе", with: "at an average pace")
    }

    private static let durationTranslations: [String: String] = [
        "Подъем 4-6 часов (В среднем темпе)": "Ascent 4-6 hours (average pace)",
        "9-12 часов туда и обратно": "9-12 hours round trip",
        "2 ч 32 мин": "2 h 32 min",
        "5 ч 10 мин": "5 h 10 min",
        "3 ч 25 мин": "3 h 25 min",
        "Подъем 7-10 часов": "Ascent 7-10 hours"
    ]

    private static let translations: [String: [AppLanguage: String]] = [
        "tab.map": [.russian: "Карта", .english: "Map"],
        "tab.store": [.russian: "Магазин", .english: "Store"],
        "tab.profile": [.russian: "Профиль", .english: "Profile"],
        "common.cancel": [.russian: "Отмена", .english: "Cancel"],
        "common.close": [.russian: "Закрыть", .english: "Close"],
        "common.save": [.russian: "Сохранить", .english: "Save"],
        "common.delete": [.russian: "Удалить", .english: "Delete"],
        "common.ok": [.russian: "ОК", .english: "OK"],
        "common.loading": [.russian: "Загрузка...", .english: "Loading..."],

        "auth.welcomeBack": [.russian: "С возвращением!", .english: "Welcome back!"],
        "auth.username": [.russian: "Имя пользователя", .english: "Username"],
        "auth.email": [.russian: "Email", .english: "Email"],
        "auth.password": [.russian: "Пароль", .english: "Password"],
        "auth.login": [.russian: "Войти", .english: "Log in"],
        "auth.notWithUs": [.russian: "Еще не с нами?", .english: "Not with us yet?"],
        "auth.createAccount": [.russian: "Создать Аккаунт", .english: "Create Account"],
        "auth.createNewAccount": [.russian: "Создать новый аккаунт", .english: "Create a new account"],
        "auth.alreadyHaveAccount": [.russian: "У вас уже есть аккаунт?", .english: "Already have an account?"],
        "auth.fillAllFields": [.russian: "Заполните все поля", .english: "Fill in all fields"],
        "auth.fillEmailPassword": [.russian: "Заполните email и пароль", .english: "Fill in email and password"],
        "auth.usernameTaken": [.russian: "Этот никнейм уже занят. Придумайте другой.", .english: "This username is already taken. Choose another one."],
        "auth.authError": [.russian: "Ошибка авторизации", .english: "Authorization error"],

        "settings.title": [.russian: "Настройки", .english: "Settings"],
        "settings.personalData": [.russian: "ЛИЧНЫЕ ДАННЫЕ", .english: "PERSONAL DATA"],
        "settings.security": [.russian: "БЕЗОПАСНОСТЬ", .english: "SECURITY"],
        "settings.language": [.russian: "ЯЗЫК", .english: "LANGUAGE"],
        "settings.appLanguage": [.russian: "Язык приложения", .english: "App language"],
        "settings.about": [.russian: "О ПРИЛОЖЕНИИ", .english: "ABOUT"],
        "settings.faceId": [.russian: "Вход по Face ID", .english: "Face ID sign-in"],
        "settings.resetPassword": [.russian: "Сбросить / Изменить пароль", .english: "Reset / Change password"],
        "settings.privacyPolicy": [.russian: "Политика конфиденциальности", .english: "Privacy Policy"],
        "settings.saveChanges": [.russian: "Сохранить изменения", .english: "Save changes"],
        "settings.signOut": [.russian: "Выйти из аккаунта", .english: "Sign out"],
        "settings.deleteAccount": [.russian: "Удалить аккаунт навсегда", .english: "Delete account permanently"],
        "settings.unsavedTitle": [.russian: "Несохраненные изменения", .english: "Unsaved changes"],
        "settings.dontSave": [.russian: "Не сохранять", .english: "Don't save"],
        "settings.unsavedMessage": [.russian: "Вы изменили имя пользователя. Хотите сохранить изменения перед выходом?", .english: "You changed your username. Save changes before leaving?"],
        "settings.passwordResetTitle": [.russian: "Сброс пароля", .english: "Password reset"],
        "settings.deleteTitle": [.russian: "Удаление аккаунта", .english: "Account deletion"],
        "settings.deleteMessage": [.russian: "Вы уверены, что хотите навсегда удалить свой аккаунт? Это действие необратимо, все ваши данные будут стерты.", .english: "Are you sure you want to permanently delete your account? This action cannot be undone and all your data will be erased."],
        "settings.passwordResetSent": [.russian: "Письмо с инструкциями по смене пароля успешно отправлено на адрес %@.", .english: "Password reset instructions were sent to %@."],
        "settings.deleteNeedsRecentLogin": [.russian: "Для удаления аккаунта требуется свежая авторизация. Пожалуйста, перезайдите в приложение и попробуйте снова.", .english: "Deleting your account requires a recent login. Please sign in again and try once more."],
        "settings.faceIdReason": [.russian: "Подтвердите личность для включения Face ID", .english: "Confirm your identity to enable Face ID"],
        "settings.biometryUnavailable": [.russian: "Биометрия недоступна на этом устройстве или не настроена в системе.", .english: "Biometrics are unavailable on this device or are not set up."],

        "biometric.locked": [.russian: "Приложение заблокировано", .english: "App locked"],
        "biometric.useFaceId": [.russian: "Используйте Face ID для продолжения", .english: "Use Face ID to continue"],
        "biometric.tryAgain": [.russian: "Попробовать снова", .english: "Try again"],
        "biometric.unlockReason": [.russian: "Разблокируйте приложение для продолжения", .english: "Unlock the app to continue"],

        "store.title": [.russian: "Маркетплейс", .english: "Marketplace"],
        "store.toursSubtitle": [.russian: "Найди свой идеальный тур", .english: "Find your ideal tour"],
        "store.gearSubtitle": [.russian: "Профессиональное снаряжение", .english: "Professional gear"],
        "store.services": [.russian: "Услуги", .english: "Services"],
        "store.gear": [.russian: "Оборудование", .english: "Gear"],
        "store.search": [.russian: "Поиск по названию...", .english: "Search by name..."],
        "store.serviceTour": [.russian: "УСЛУГА / ТУР", .english: "SERVICE / TOUR"],
        "store.gearUpper": [.russian: "ОБОРУДОВАНИЕ", .english: "GEAR"],
        "store.description": [.russian: "Описание", .english: "Description"],
        "store.defaultDescription": [.russian: "Подробная информация доступна у организатора.", .english: "Detailed information is available from the organizer."],
        "store.whatsapp": [.russian: "Связаться в WhatsApp", .english: "Contact on WhatsApp"],
        "store.whatsappMessage": [.russian: "Здравствуйте! Меня интересует '%@' (%d ₸) из приложения Cord.", .english: "Hello! I am interested in '%@' (%d ₸) from the Cord app."],

        "sos.cancel": [.russian: "ОТМЕНА", .english: "CANCEL"],
        "sos.instructions": [.russian: "Инструкции по выживанию", .english: "Survival instructions"],
        "sos.dislocationTitle": [.russian: "Вывих или растяжение", .english: "Dislocation or sprain"],
        "sos.dislocationContent": [.russian: "Обеспечьте полный покой пострадавшей конечности. Приложите холод на 15-20 минут. Наложите фиксирующую повязку, но не перетягивайте слишком сильно.", .english: "Keep the injured limb fully rested. Apply cold for 15-20 minutes. Put on a support bandage, but do not tighten it too much."],
        "sos.bleedingTitle": [.russian: "Сильное кровотечение", .english: "Severe bleeding"],
        "sos.bleedingContent": [.russian: "Наложите давящую повязку. Если кровотечение артериальное (алая кровь бьет фонтаном), наложите жгут выше раны и запишите время наложения.", .english: "Apply a pressure bandage. If bleeding is arterial, apply a tourniquet above the wound and record the time."],
        "sos.snakeTitle": [.russian: "Укус змеи", .english: "Snake bite"],
        "sos.snakeContent": [.russian: "Обеспечьте полную неподвижность. Пейте как можно больше воды. Не пытайтесь отсасывать яд или прижигать рану. Срочно вызывайте спасателей.", .english: "Keep the person completely still. Drink as much water as possible. Do not try to suck out venom or cauterize the wound. Call rescuers immediately."],
        "sos.heatstrokeTitle": [.russian: "Тепловой удар", .english: "Heatstroke"],
        "sos.heatstrokeContent": [.russian: "Перенесите человека в тень или прохладное место. Расстегните одежду, смачивайте кожу прохладной водой. Дайте попить подсоленной воды.", .english: "Move the person to shade or a cool place. Loosen clothing, wet the skin with cool water, and give salted water to drink."],
        "sos.signalSent": [.russian: "Сигнал передан", .english: "Signal sent"],
        "sos.signalSentMessage": [.russian: "Ваши координаты переданы. Оставайтесь на текущем месте - это поможет вас быстрее найти.", .english: "Your coordinates have been sent. Stay where you are so rescuers can find you faster."],
        "sos.gotIt": [.russian: "Понятно", .english: "Got it"],
        "sos.notificationTitle": [.russian: "ВНИМАНИЕ! Сигнал SOS!", .english: "ATTENTION! SOS signal!"],
        "sos.notificationBody": [.russian: "Рядом с вами кому-то нужна помощь.", .english: "Someone nearby needs help."],

        "friends.title": [.russian: "Друзья", .english: "Friends"],
        "friends.addNew": [.russian: "ДОБАВИТЬ НОВОГО ДРУГА", .english: "ADD NEW FRIEND"],
        "friends.usernamePlaceholder": [.russian: "Никнейм пользователя...", .english: "User nickname..."],
        "friends.myFriends": [.russian: "МОИ ДРУЗЬЯ", .english: "MY FRIENDS"],
        "friends.empty": [.russian: "У вас пока нет друзей.\nДобавьте кого-нибудь выше!", .english: "You do not have friends yet.\nAdd someone above!"],
        "friends.online": [.russian: "В сети", .english: "Online"],
        "friends.offline": [.russian: "Не в сети", .english: "Offline"],
        "friends.defaultUser": [.russian: "Пользователь", .english: "User"],
        "friends.wantsToAdd": [.russian: "Хочет добавить вас в друзья", .english: "Wants to add you as a friend"],
        "friends.accept": [.russian: "Принять", .english: "Accept"],
        "friends.enterNickname": [.russian: "Введите никнейм", .english: "Enter a nickname"],
        "friends.cantAddSelf": [.russian: "Вы не можете добавить самого себя", .english: "You cannot add yourself"],
        "friends.alreadyFriends": [.russian: "Этот пользователь уже у вас в друзьях", .english: "This user is already your friend"],
        "friends.requestAlreadySent": [.russian: "Запрос этому пользователю уже отправлен", .english: "A request has already been sent to this user"],
        "friends.notFound": [.russian: "Пользователь с никнеймом @%@ не найден", .english: "User @%@ was not found"],
        "friends.requestSent": [.russian: "Запрос в друзья успешно отправлен @%@!", .english: "Friend request sent to @%@!"],
        "friends.badRequestData": [.russian: "Ошибка данных запроса", .english: "Request data error"],
        "friends.accepted": [.russian: "Запрос принят! Вы теперь друзья.", .english: "Request accepted! You are now friends."],

        "notifications.title": [.russian: "Уведомления", .english: "Notifications"],
        "notifications.empty": [.russian: "У вас пока нет новых уведомлений", .english: "You do not have new notifications yet"],

        "profile.myPeaks": [.russian: "Мои открытия", .english: "My discoveries"],
        "profile.reviews": [.russian: "Отзывы", .english: "Reviews"],
        "profile.friends": [.russian: "Друзья", .english: "Friends"],
        "profile.achievements": [.russian: "Достижения", .english: "Achievements"],
        "profile.statistics": [.russian: "Статистика", .english: "Statistics"],
        "profile.noPeaks": [.russian: "Пока нет посещенных горных объектов", .english: "No visited mountain places yet"],
        "profile.noPeaksMessage": [.russian: "Когда вы отметите вершину/достопримечательность на карте, она появится здесь.", .english: "When you mark a peak/mountain objects on the map, it will appear here."],
        "profile.reviewsScreen": [.russian: "Экран: Отзывы", .english: "Screen: Reviews"],
        "profile.achievementsScreen": [.russian: "Экран: Достижения", .english: "Screen: Achievements"],
        "profile.unnamed": [.russian: "Без имени", .english: "Unnamed"],
        "profile.wishlist": [.russian: "Список желаний", .english: "Wishlist"],
        "profile.noWishlist": [.russian: "Список пуст", .english: "No favorites yet"],
        "profile.noWishlistMessage": [.russian: "Добавляйте пики в избранное на карте или в поиске", .english: "Add peaks to favorites from the map or search"],
        "map.searchPrompt": [.russian: "куда вы хотите пойти в этот раз", .english: "where do you want to go this time"],
        "map.weatherForecast": [.russian: "Прогноз погоды", .english: "Weather forecast"],
        "map.start": [.russian: "Старт", .english: "Start"],
        "map.onFoot": [.russian: "%.1f км пешком", .english: "%.1f km on foot"],
        "map.km": [.russian: "%.1f км", .english: "%.1f km"],
        "map.meters": [.russian: "%d м", .english: "%d m"],
        "map.alreadyConquered": [.russian: "Уже в моих открытиях", .english: "Already in my peaks"],
        "map.conqueredPeak": [.russian: "Отметить посещение", .english: "I am right there!"],
        "map.notAtDestination": [.russian: "Вы ещё не на месте назначения. До вершины осталось примерно %@.", .english: "You are not at the destination yet. About %@ remains to the peak."],
        "map.locationDenied": [.russian: "Разрешите доступ к геолокации в настройках, чтобы подтвердить ваше восхождение.", .english: "Allow location access in Settings to confirm the ascent."],
        "map.locationUnavailable": [.russian: "Не удалось определить текущие координаты. Попробуйте ещё раз на открытом месте.", .english: "Could not determine your current coordinates. Try again in an open area."],
        "map.emptyPeakName": [.russian: "Название вершины пустое", .english: "Peak name is empty"],
        "map.peakAlreadyAdded": [.russian: "Данный объект уже есть в разделе «Мои открытия»", .english: "This peak is already in My Discoveries"],
        "map.peakPending": [.russian: "Открытие уже сохранена на телефоне и отправится в БД при появлении сети", .english: "The discovery is already saved on this phone and will be sent to the database when the network is available"],
        "map.peakAdded": [.russian: "Вершина добавлена в «Мои открытия»", .english: "Peak added to My Discoveries"],
        "map.peakSavedOffline": [.russian: "Место сохранено на телефоне и отправится в БД при появлении сети", .english: "The object saved on this phone and will be sent to the database when the network is available"],
        "map.addedToFavorites": [.russian: "Добавлено в избранное", .english: "Added to favorites"],
        "map.removedFromFavorites": [.russian: "Убрано из избранного", .english: "Removed from favorites"],
        "safety.responsibility": [.russian: "Ответственность за безопасность", .english: "Safety responsibility"],
        "safety.disclaimer": [.russian: "Маршрут проходит в условиях природного рельефа, погода в горах может меняться быстро и без предупреждения. Начиная маршрут, вы подтверждаете, что оцениваете свои силы самостоятельно и несёте личную ответственность за собственную безопасность.", .english: "The route crosses natural terrain, and mountain weather can change quickly without warning. By starting the route, you confirm that you assess your abilities yourself and take personal responsibility for your safety."],
        "safety.checkBeforeStart": [.russian: "Проверьте перед стартом", .english: "Check before starting"],
        "safety.readyStart": [.russian: "Я готов(а), начать маршрут", .english: "I am ready to start the route"],
        "safety.easyWalk": [.russian: "Лёгкий прогулочный маршрут", .english: "Easy walking route"],
        "safety.medium": [.russian: "Маршрут средней сложности", .english: "Moderate route"],
        "safety.technical": [.russian: "Высотный технический маршрут", .english: "High-altitude technical route"],
        "safety.waterfall": [.russian: "Лёгкая прогулка к водопаду", .english: "Easy walk to a waterfall"],
        "safety.glacier": [.russian: "Ледник — зона повышенного риска", .english: "Glacier - high-risk area"],
        "peak.confirmedTitle": [.russian: "Пик покорён!", .english: "Peak conquered!"],
        "peak.takePhoto": [.russian: "Сделать фото", .english: "Take photo"],
        "peak.defaultBackground": [.russian: "Стандартный фон", .english: "Default background"],
        "story.shareToInstagram": [.russian: "Поделиться в Instagram", .english: "Share to Instagram"],
        "story.savedToGallery": [.russian: "Сохранено в галерею", .english: "Saved to gallery"],
        
        "story.savedOffline": [.russian: "Карточка сохранена! Мы напомним выложить её, когда вы снова окажетесь в сети.", .english: "Card saved! We'll remind you to post it once you're back online."],
        
        "story.pushTitle": [.russian: "Снова на связи!", .english: "Back online!"],
        "story.pushBody": [.russian: "Карточка похода готова к публикации", .english: "Your hike card is ready to share"],
        "story.bannerTitle": [.russian: "Карточка готова", .english: "Card ready"],
        "story.bannerSubtitle": [.russian: "Нажмите, чтобы опубликовать", .english: "Tap to publish"],
        "safety.route": [.russian: "Маршрут", .english: "Route"],
        "safety.technicalWarning": [.russian: "Это высотный технический маршрут. Рекомендуется идти с опытным гидом или группой, особенно если у вас нет опыта высотных восхождений.", .english: "This is a high-altitude technical route. Going with an experienced guide or group is recommended, especially if you have no high-altitude climbing experience."],
        "safety.glacierWarning": [.russian: "На леднике есть риск трещин, скрытых под снегом. Настоятельно рекомендуется идти только с опытным гидом и в связке.", .english: "On the glacier there is a risk of crevasses hidden under snow. Going only with an experienced guide and roped team is strongly recommended."],
        "safety.easyItems": [.russian: "Вода — минимум 1–1.5 л|Головной убор от солнца|Солнцезащитный крем SPF 30+|Удобная закрытая обувь (кроссовки или лёгкие треккинговые)|Лёгкий перекус (орехи, фрукты, батончики)|Пауэрбанк для телефона|Ветровка на случай смены погоды", .english: "Water - at least 1-1.5 L|Sun hat|SPF 30+ sunscreen|Comfortable closed shoes (sneakers or light trekking shoes)|Light snack (nuts, fruit, bars)|Phone power bank|Windbreaker in case the weather changes"],
        "safety.mediumItems": [.russian: "Вода — не менее 2 л|Солнцезащитный крем SPF 50+|Пауэрбанк (полностью заряженный)|Обильное количество еды — калорийные перекусы (орехи, сухофрукты, шоколад)|Треккинговые ботинки с хорошим протектором|Треккинговые палки|Тёплая кофта/флиска — на высоте резко холодает|Ветро-влагозащитная куртка|Небольшая аптечка первой помощи|Фонарик или headlamp на случай задержки в темноте", .english: "Water - at least 2 L|SPF 50+ sunscreen|Fully charged power bank|Plenty of food - high-calorie snacks (nuts, dried fruit, chocolate)|Trekking boots with good tread|Trekking poles|Warm sweater/fleece - it gets cold quickly at altitude|Windproof and waterproof jacket|Small first-aid kit|Flashlight or headlamp in case you are delayed after dark"],
        "safety.technicalItems": [.russian: "Вода 2–3 л (+ возможность кипячения/фильтрации на месте)|Высококалорийное питание на весь день + аварийный запас|Полный комплект тёплой одежды (термобельё, флис, пуховка)|Треккинговые ботинки с жёсткой подошвой|Каска|Треккинговые палки|Солнцезащитные очки категории 3–4 (важно на снегу и льду)|Крем SPF 50+ и гигиеническая помада с защитой от солнца|Пауэрбанк + телефон заряжен на 100%|Аптечка первой помощи и термоодеяло|Сообщите кому-то маршрут и контрольное время возврата", .english: "Water 2-3 L (+ ability to boil/filter on site)|High-calorie food for the full day + emergency reserve|Full warm clothing set (thermal base layer, fleece, down jacket)|Stiff-soled trekking boots|Helmet|Trekking poles|Category 3-4 sunglasses (important on snow and ice)|SPF 50+ cream and sun-protective lip balm|Power bank + phone charged to 100%|First-aid kit and thermal blanket|Tell someone your route and expected return time"],
        "safety.waterfallItems": [.russian: "Вода 1–1.5 л|Нескользящая закрытая обувь — камни у воды часто мокрые и скользкие|Солнцезащитный крем|Лёгкий перекус|Сменные носки, если планируете подходить близко к воде", .english: "Water 1-1.5 L|Non-slip closed shoes - rocks near water are often wet and slippery|Sunscreen|Light snack|Spare socks if you plan to get close to the water"],
        "safety.glacierItems": [.russian: "Вода 2 л|Кошки и ледоруб — обязательны при выходе на лёд|Каска|Верёвка и обвязка (при выходе с гидом/группой)|Солнцезащитные очки категории 4 (защита от снежной слепоты)|Крем SPF 50+, включая защиту губ|Тёплая непродуваемая одежда|Треккинговые ботинки, совместимые с кошками|Пауэрбанк", .english: "Water 2 L|Crampons and ice axe - required when stepping onto ice|Helmet|Rope and harness (when going with a guide/group)|Category 4 sunglasses (snow blindness protection)|SPF 50+ cream, including lip protection|Warm windproof clothing|Trekking boots compatible with crampons|Power bank"],
        "safety.defaultItems": [.russian: "Вода — не менее 1.5–2 л|Солнцезащитный крем|Удобная закрытая обувь|Перекус|Пауэрбанк", .english: "Water - at least 1.5-2 L|Sunscreen|Comfortable closed shoes|Snack|Power bank"]
    ]
}

enum PlaceNameLocalizer {
    static func localized(_ value: String) -> String {
        guard AppLanguage.current == .english else { return value }
        if let exact = names[value] { return exact }
        return transliterateCommonWords(in: value)
    }

    private static let names: [String: String] = [
        "Гора Фурманова 3053м": "Mount Furmanov 3053 m",
        "Пик Панорама 3260 м": "Panorama Peak 3260 m",
        "Пик Талгар 5017 м": "Talgar Peak 5017 m",
        "Пик Титова 3871 м": "Titov Peak 3871 m",
        "Большой Алматинский пик 3681 м": "Big Almaty Peak 3681 m",
        "Большой Алматинский пик 3681м": "Big Almaty Peak 3681 m",
        "Пик Чимбулачка 3450 м": "Chimbulachka Peak 3450 m",
        "Вершина Комсомол 4376 м": "Komsomol Summit 4376 m",
        "Вершина Актау 4626 м": "Aktau Summit 4626 m",
        "Вершина Металлург 4575 м": "Metallurg Summit 4575 m",
        "Пик Молодая Гвардия 4400 м": "Molodaya Gvardiya Peak 4400 m",
        "Вершина Школьник 3800 м": "Shkolnik Summit 3800 m",
        "Пик Эдельвейс 3605 м": "Edelweiss Peak 3605 m",
        "Пик Скалистый 3332 м": "Skalisty Peak 3332 m",
        "Пик Погребецкого 4231 м": "Pogrebetsky Peak 4231 m",
        "Бутаковский водопад 2080 м": "Butakovsky Waterfall 2080 m",
        "Пик Карнизный 4075 м": "Karnizny Peak 4075 m",
        "Поляна Терра": "Terra Glade",
        "Гора Еловая 2330 м": "Elovaya Mountain 2330 m",
        "Гора Мохнатка 2280 м": "Mokhnatka Mountain 2280 m",
        "Гора Тыныштау 2150 м": "Tynyshtau Mountain 2150 m",
        "Пик Башута 3355 м": "Bashuta Peak 3355 m",
        "Пик Треугольник 3673 м": "Triangle Peak 3673 m",
        "Гора Смотровая 2350 м": "Smotrovaya Mountain 2350 m",
        "Пик Кумбель 3180 м": "Kumbel Peak 3180 m",
        "Пик Букреева 3010 м": "Bukreev Peak 3010 m",
        "Вершина Маяковского 4208 м": "Mayakovsky Summit 4208 m",
        "Пик Марьяшева 4000 м": "Maryashev Peak 4000 m",
        "Пик Кантбастау 4570 м": "Kantbastau Peak 4570 m",
        "Вершина 25 лет Казахстана 4496 м": "25 Years of Kazakhstan Summit 4496 m",
        "Пик Искра 4179 м": "Iskra Peak 4179 m",
        "Пик Советских альпинистов 4379 м": "Soviet Alpinists Peak 4379 m",
        "Пик СГУ 4464 м": "SGU Peak 4464 m",
        "Пик Пушкина 4386 м": "Pushkin Peak 4386 m",
        "Вершина Богатырь 4580 м": "Bogatyr Summit 4580 m",
        "Вершина Фрунзе 4450 м": "Frunze Summit 4450 m",
        "Пик Каменский 3674 м": "Kamensky Peak 3674 m",
        "Пик Гигант 4250 м": "Gigant Peak 4250 m",
        "Вершина Три Брата 2860 м": "Three Brothers Summit 2860 m",
        "Вершина Виктора Цоя 3781 м": "Viktor Tsoi Summit 3781 m",
        "Большое Алматинское Озеро": "Big Almaty Lake",
        "Ледник Туюк-Су 3450 м": "Tuyuk-Su Glacier 3450 m",
        "Ледник Богдановича (3374-4376)м": "Bogdanovich Glacier (3374-4376) m",
        "Ледник Абая 3745 м": "Abai Glacier 3745 m",
        "Верхний Бутаковский Водопад": "Upper Butakovsky Waterfall",
        "Водопад Весенний": "Vesenniy Waterfall",
        "Черный Водопад 2700 м": "Black Waterfall 2700 m",
        "Водопад Шукур": "Shukur Waterfall",
        "Водопад Батарейка": "Batareyka Waterfall",
        "Водопад Алатас 2011 м": "Alatas Waterfall 2011 m",
        "Водопад Девичьи Слезы 1900 м": "Maiden's Tears Waterfall 1900 m",
        "Водопад Медвежий 1520 м": "Medvezhiy Waterfall 1520 m",
        "Водопады Горельник": "Gorelnik Waterfalls",
        "Водопад Хоббитов": "Hobbit Waterfall",
        "Кок Жайлау 2250 м": "Kok Zhailau 2250 m",
        "Медео": "Medeu",
        "Пик Фурманова": "Furmanov Peak",
        "Алма-Арасан": "Alma-Arasan",
        "БАП 3681 м": "Big Almaty Peak 3681 m",
        "БАО - короткий маршрут (7.8 км)": "Big Almaty Lake - short route (7.8 km)",
        "БАО по трубе (12 км)": "Big Almaty Lake via the pipe (12 km)",
        "Экопост": "Eco post",
        "Титова (9.2 км)": "Titov (9.2 km)",
        "Пик Титова": "Titov Peak",
        "Пик Карнизный": "Karnizny Peak",
        "Медео - Пик Фурманова": "Medeu - Furmanov Peak",
        "Алма-Арасан - БАП": "Alma-Arasan - Big Almaty Peak"
    ]

    private static func transliterateCommonWords(in value: String) -> String {
        var result = value
        let replacements = [
            "Пик": "Peak",
            "пик": "peak",
            "Гора": "Mount",
            "гора": "mountain",
            "Вершина": "Summit",
            "вершина": "summit",
            "Водопад": "Waterfall",
            "Водопады": "Waterfalls",
            "водопад": "waterfall",
            "Ледник": "Glacier",
            "ледник": "glacier",
            "Большое Алматинское Озеро": "Big Almaty Lake",
            "БАО": "Big Almaty Lake",
            "м": "m",
            "км": "km"
        ]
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
