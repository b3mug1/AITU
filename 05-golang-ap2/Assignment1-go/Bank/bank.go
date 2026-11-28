package Bank

import "fmt"

type BankAccount struct {
	Owner   string
	Balance float64
}

func (b *BankAccount) Deposit(amount float64) {
	if amount > 0 {
		b.Balance += amount
		fmt.Println("Deposit successful")
	} else {
		fmt.Println("Invalid amount")
	}
}

func (b *BankAccount) Withdraw(amount float64) {
	if amount > 0 && amount <= b.Balance {
		b.Balance -= amount
		fmt.Println("Withdrawal successful")
	} else {
		fmt.Println("Insufficient funds or invalid amount")
	}
}

func (b *BankAccount) GetBalance() float64 {
	return b.Balance
}

func RunBankMenu() {
	account := BankAccount{
		Owner:   "User",
		Balance: 0,
	}

	transactions := []float64{}

	for {
		fmt.Println("\n--- Bank Menu ---")
		fmt.Println("1. Deposit")
		fmt.Println("2. Withdraw")
		fmt.Println("3. Show Balance")
		fmt.Println("4. Exit")
		fmt.Print("Choose option: ")

		var choice int
		fmt.Scan(&choice)

		if choice == 4 {
			fmt.Println("Exiting bank system")
			break
		}

		var amount float64

		switch choice {
		case 1:
			fmt.Print("Enter amount to deposit: ")
			fmt.Scan(&amount)
			account.Deposit(amount)
			transactions = append(transactions, amount)

		case 2:
			fmt.Print("Enter amount to withdraw: ")
			fmt.Scan(&amount)
			account.Withdraw(amount)
			transactions = append(transactions, -amount)

		case 3:
			fmt.Println("Current balance:", account.GetBalance())

		default:
			fmt.Println("Invalid option")
		}
	}
}
