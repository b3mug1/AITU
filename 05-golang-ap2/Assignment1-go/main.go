package main

import (
	"fmt"

	"Assignment1/Bank"
	"Assignment1/Company"
	"Assignment1/Library"
	"Assignment1/Shapes"
)

func main() {
	for {
		fmt.Println("\n		Main Menu	")
		fmt.Println("1. Library Demo")
		fmt.Println("2. Shapes Demo")
		fmt.Println("3. Company Demo")
		fmt.Println("4. Bank Demo")
		fmt.Println("5. Exit")
		fmt.Print("Choose option: ")

		var choice int
		fmt.Scan(&choice)

		if choice == 5 {
			fmt.Println("Exiting program. Goodbye!")
			break

		} else if choice == 1 {
			fmt.Println("\n Library Demo")
			Library.RunLibraryMenu()

		} else if choice == 2 {
			fmt.Println("\n Shapes Demo")
			Shapes.RunShapesDemo()

		} else if choice == 3 {
			fmt.Println("\n Company Demo")
			Company.RunCompanyDemo()

		} else if choice == 4 {
			fmt.Println("\n Bank Demo")
			Bank.RunBankMenu()

		} else {
			fmt.Println("Wrong choice, please try again.")
		}
	}
}
