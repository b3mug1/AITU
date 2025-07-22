import asyncio
from aiogram import Bot, Dispatcher, F
from aiogram.types import Message
from aiogram.filters import Command
from aiogram.fsm.storage.memory import MemoryStorage
from aiogram.fsm.state import State, StatesGroup
from aiogram.fsm.context import FSMContext

TOKEN = "8182365367:AAHy9DIe2FB1SR-PdskmsR9qmMxuRwkwaC4"

class GradeState(StatesGroup):
    midterm = State()
    endterm = State()
    final = State()

bot = Bot(token=TOKEN)
dp = Dispatcher(storage=MemoryStorage())

@dp.message(Command("start"))
async def cmd_start(message: Message, state: FSMContext):
    await state.clear()
    await message.answer(
        "👋 Привет! Меня зовут AITU Grades, я помогу вам расчитать вашу итоговую оценку.\n"
        "Используйте команду /calculate, чтобы начать ввод оценок."
    )
@dp.message(Command("calculate"))
async def cmd_calculate(message: Message, state: FSMContext):
    await message.answer("Введите оценку за Register Midterm:")
    await state.set_state(GradeState.midterm)

@dp.message(GradeState.midterm)
async def handle_midterm(message: Message, state: FSMContext):
    try:
        midterm = int(message.text)
        if not 0 <= midterm <= 100:
            raise ValueError

        if midterm < 25:
            await message.answer("Register Midterm ниже 25 — у вас летник.")
            await state.clear()
            return

        await state.update_data(midterm=midterm)
        await message.answer("Введите оценку за Register Endterm:")
        await state.set_state(GradeState.endterm)

    except ValueError:
        await message.answer("Пожалуйста, введите число от 0 до 100.")

@dp.message(GradeState.endterm)
async def handle_endterm(message: Message, state: FSMContext):
    try:
        endterm = int(message.text)
        if not 0 <= endterm <= 100:
            raise ValueError

        if endterm < 25:
            await message.answer("Register Endterm ниже 25 — у вас летник.")
            await state.clear()
            return

        data = await state.get_data()
        midterm = data["midterm"]
        avg = (midterm + endterm) / 2

        if avg < 50:
            await message.answer(f"Среднее значение RegMid и RegEnd= {avg:.2f} < 50 — у вас летник.")
            await state.clear()
            return

        await state.update_data(endterm=endterm)
        await message.answer("Введите оценку за Final (0–100):")
        await state.set_state(GradeState.final)

    except ValueError:
        await message.answer("Пожалуйста, введите число от 0 до 100.")

@dp.message(GradeState.final)
async def handle_final(message: Message, state: FSMContext):
    try:
        final = int(message.text)
        if not 0 <= final <= 100:
            raise ValueError

        if final < 25:
            await message.answer(" Final ниже 25 — у вас летник.")
            await state.clear()
            return

        data = await state.get_data()
        midterm = data["midterm"]
        endterm = data["endterm"]

        total = midterm * 0.3 + endterm * 0.3 + final * 0.4

        if total < 50:
            status = "У вас летник."
        elif total < 70:
            status = "К сожалению вы потеряли стипендию."
        elif total < 90:
            status = "Поздравляю, у вас есть стипендия."
        else:
            status = "Поздравляю, у вас повышка."

        await message.answer(
            f"📊 Ваша итоговая оценка: {total:.2f}\n📌 Ваш Статус: {status}"
        )
        await state.clear()

    except ValueError:
        await message.answer("Пожалуйста, введите число от 0 до 100.")

async def main():
    await dp.start_polling(bot)

if __name__ == "__main__":
    asyncio.run(main())
