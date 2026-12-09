import os
import telebot

# Токен берётся из переменной окружения: BOT_TOKEN=... python main.py
TOKEN = os.environ["BOT_TOKEN"]

# Инициализируем бота
bot = telebot.TeleBot(TOKEN)

# Этот декоратор говорит боту реагировать на команды /start и /help
@bot.message_handler(commands=['start', 'help'])
def send_welcome(message):
    # Бот отвечает приветствием
    bot.reply_to(message, "Привет! Я твой первый Telegram-бот. Напиши мне что-нибудь!")

# Этот декоратор реагирует на любой текстовый текст от пользователя
@bot.message_handler(func=lambda message: True)
def echo_all(message):
    # Бот просто повторяет присланный текст (эхо-эффект)
    bot.reply_to(message, f"Ты сказал: {message.text}")

# Запускаем бота, чтобы он постоянно проверял новые сообщения
bot.infinity_polling()