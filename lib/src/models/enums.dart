/// Тип начисления валюты
enum DTDAccrualType {
  /// Заработано
  earned(0),
  
  /// Куплено
  bought(1);
  
  final int value;
  const DTDAccrualType(this.value);
}

/// Статус проверки чека
enum DTDReceiptStatus {
  /// Чек валиден
  receiptValid,
  
  /// Чек не валиден
  receiptNotValid,
  
  /// Ошибка сервера
  receiptServerError,
  
  /// Песочница
  receiptSandbox,
  
  /// Внутренняя ошибка
  receiptInternalError;
}

/// Пол пользователя (только для iOS)
enum DTDGender {
  /// Неизвестно
  unknown(0),
  
  /// Мужской
  male(1),
  
  /// Женский
  female(2);
  
  final int value;
  const DTDGender(this.value);
}

/// Свойства реферальной ссылки
enum DTDReferralProperty {
  /// Источник
  source,
  
  /// Кампания
  campaign,
  
  /// Контент
  content,
  
  /// Медиум
  medium,
  
  /// Термин
  term;
}

/// Социальные сети
enum DTDSocialNetwork {
  /// Facebook
  facebook('fb'),
  
  /// ВКонтакте
  vkontakte('vk'),
  
  /// Twitter
  twitter('tw'),
  
  /// Google+
  googleplus('gp'),
  
  /// WhatsApp
  whatsapp('wp'),
  
  /// Viber
  viber('vb'),
  
  /// Evernote
  evernote('en'),
  
  /// Gmail
  googlemail('gm'),
  
  /// LinkedIn
  linkedin('in'),
  
  /// Pinterest
  pinterest('pi'),
  
  /// Qzone
  qzone('qq'),
  
  /// Reddit
  reddit('rt'),
  
  /// Renren
  renren('rr'),
  
  /// Tumblr
  tumblr('tb');
  
  final String value;
  const DTDSocialNetwork(this.value);
}

