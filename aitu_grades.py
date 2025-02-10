from telegram import Update, ReplyKeyboardMarkup
from telegram.ext import Application, CommandHandler, MessageHandler, filters, ConversationHandler

TOKEN = "8182365367:AAHy9DIe2FB1SR-PdskmsR9qmMxuRwkwaC4"


REGISTER_MIDTERM, REGISTER_ENDTERM, FINAL = range(3)

async def start(update: Update, context):
    await update.message.reply_text("Введи свою оценку за Register Midterm:")
    return REGISTER_MIDTERM

async def register_midterm(update: Update, context):
    try:
        rm = int(update.message.text)
        if not 0 <= rm <= 100:
            raise ValueError
        context.user_data["RM"] = rm

        if rm < 25:
            await update.message.reply_text("У вас летник.")
            return ConversationHandler.END

        await update.message.reply_text("Введи свою оценку за Register Endterm:")
        return REGISTER_ENDTERM

    except ValueError:
        await update.message.reply_text("Оценка должна быть от 0 до 100. Попробуй снова.")
        return REGISTER_MIDTERM

async def register_endterm(update: Update, context):
    try:
        re = int(update.message.text)  # ✅ Убрали `await`
        if not 0 <= re <= 100:
            raise ValueError
        context.user_data["RE"] = re

        rm, re = context.user_data["RM"], context.user_data["RE"]
        avg = (rm + re) / 2

        if re < 25 or avg < 50:
            await update.message.reply_text("У тебя летник.")
            return ConversationHandler.END

        keyboard = [["Ввести Final"]]
        reply_markup = ReplyKeyboardMarkup(keyboard, one_time_keyboard=True)

        await update.message.reply_text("Ты допущен к финалу. Выбери действие:", reply_markup=reply_markup)
        return FINAL

    except ValueError:
        await update.message.reply_text("Оценка должна быть от 0 до 100. Попробуй снова.")
        return REGISTER_ENDTERM

async def ask_final(update: Update, context):
    await update.message.reply_text("Введи оценку за Final (0-100):")
    return FINAL

async def final(update: Update, context):
    try:
        final_score = int(update.message.text)  # ✅ Убрали `await`
        if not 0 <= final_score <= 100:
            raise ValueError
        context.user_data["Final"] = final_score

        rm, re, final_score = context.user_data["RM"], context.user_data["RE"], context.user_data["Final"]
        total = (rm * 0.3) + (re * 0.3) + (final_score * 0.4)

        if total < 25:
            status = "Летник."
        elif total < 50:
            status = "Пересдача."
        elif total < 70:
            status = "Потеря стипендии."
        elif total < 90:
            status = "Стипендия."
        else:
            status = "Повышенная стипендия."

        await update.message.reply_text(f"Твой итоговый балл: {total:.2f}\nСтатус: {status}")
        return ConversationHandler.END

    except ValueError:
        await update.message.reply_text("Оценка должна быть от 0 до 100. Попробуй снова.")
        return FINAL

async def cancel(update: Update, context):
    await update.message.reply_text("Пока!.")
    return ConversationHandler.END

def main():
    app = Application.builder().token(TOKEN).build()

    conv_handler = ConversationHandler(
        entry_points=[CommandHandler("start", start)],
        states={
            REGISTER_MIDTERM: [MessageHandler(filters.TEXT & ~filters.COMMAND, register_midterm)],
            REGISTER_ENDTERM: [MessageHandler(filters.TEXT & ~filters.COMMAND, register_endterm)],
            FINAL: [
                MessageHandler(filters.Regex("Ввести Final"), ask_final),
                MessageHandler(filters.TEXT & ~filters.COMMAND, final)
            ],
        },
        fallbacks=[CommandHandler("cancel", cancel)],
    )

    app.add_handler(conv_handler)
    app.run_polling()

if __name__ == "__main__":
    main()
