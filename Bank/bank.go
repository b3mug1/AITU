package Bank

import "fmt"

type BankAccount struct {
	Balance float64
}

func (b *BankAccount) Deposit(amount float64) {
	if amount > 0 {
		b.Balance += amount
	}
}

func (b *BankAccount) Withdraw(amount float64) {
	if amount > 0 && amount <= b.Balance {
		b.Balance -= amount
	}
}

func (b *BankAccount) GetBalance() float64 {
	return b.Balance
}

func RunBankMenu() {
	account := BankAccount{}
	transactions := []float64{}

	for {
		fmt.Println("\n1. Deposit")
		fmt.Println("2. Withdraw")
		fmt.Println("3. Balance")
		fmt.Println("4. Exit")

		var choice int
		fmt.Scan(&choice)

		if choice == 4 {
			break
		}

		var amount float64

		switch choice {
		case 1:
			fmt.Scan(&amount)
			account.Deposit(amount)
			transactions = append(transactions, amount)
		case 2:
			fmt.Scan(&amount)
			account.Withdraw(amount)
			transactions = append(transactions, -amount)
		case 3:
			fmt.Println("Balance:", account.GetBalance())
		}
	}
}
