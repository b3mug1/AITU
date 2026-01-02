# AITU Grades Telegram Bot

A Telegram bot built with **Aiogram** that helps students calculate their **final grade and academic status** based on **midterm** and **endterm** scores.  
The bot uses a **Finite State Machine (FSM)** to guide users step-by-step through the grading process.

---

## Features

- 📥 Step-by-step input of:
  - Midterm score
  - Endterm score
- 🧮 Automatic calculation of:
  - Final score
  - Academic status (Pass / Fail)
- 🤖 Built using **Aiogram**
- ⚡ Asynchronous & lightweight
- ☁️ Ready for deployment (Procfile + runtime included)

---

## Tech Stack

- **Python 3.10.12**
- **Aiogram**
- **Telegram Bot API**
- FSM (Finite State Machine)

---

##  Project Structure

aitu_bot-main/
│
├── aitu_grades.py      # Main bot logic
├── requirements.txt   # Python dependencies
├── Procfile           # Deployment process file
├── runtime.txt        # Python runtime version
└── README.md          # Project documentation

📦 Installation
1️⃣ Clone the repository
git clone https://github.com/your-username/aitu_bot.git
cd aitu_bot

2️⃣ Create a virtual environment (recommended)
python -m venv venv
source venv/bin/activate      # Linux / macOS
venv\Scripts\activate         # Windows

3️⃣ Install dependencies
pip install -r requirements.txt

🔑 Configuration

Open aitu_grades.py and replace the placeholder token:

TOKEN = "bot token"


with your real Telegram Bot token from @BotFather:

TOKEN = "YOUR_TELEGRAM_BOT_TOKEN"

▶️ Running the Bot Locally
python aitu_grades.py


Once running, open Telegram and start the bot:

/start

🤖 Bot Commands & Flow
/start

Starts the bot

Initializes the FSM

Asks for midterm score

Conversation Flow

Enter Midterm score (0–100)

Enter Endterm score (0–100)

Bot calculates:

📊 Final score

📌 Academic status

📐 Grading Logic (Example)

⚠️ Actual formula may vary depending on implementation.

Final Score = (Midterm + Endterm) / 2

Status:
- Pass: Final ≥ 50
- Fail: Final < 50

☁️ Deployment

This project is deployment-ready.

Included Files

Procfile

runtime.txt

Example (Heroku-style deployment)
worker: aitu_grades.py


Make sure to set your bot token as an environment variable in production.

❗ Common Issues

❌ Bot does not start
→ Check if the token is valid

❌ Import errors
→ Ensure dependencies are installed

❌ Bot stops responding
→ Make sure polling is running correctly

📌 Requirements

See requirements.txt:

python-telegram-bot==20.3


⚠️ The bot code uses Aiogram, so ensure compatibility if modifying dependencies.

📜 License

This project is provided for educational purposes.
You are free to modify and extend it.

👨‍💻 Author

Bekzat Murat
AITU Student
Telegram Bot Project
