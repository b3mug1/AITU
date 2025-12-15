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
		fmt.Println("\n=== Main Menu ===")
		fmt.Println("1. Library Demo")
		fmt.Println("2. Shapes Demo")
		fmt.Println("3. Company Demo")
		fmt.Println("4. Bank Demo")
		fmt.Println("5. Exit")

		var choice int
		fmt.Scan(&choice)

		if choice == 5 {
			fmt.Println("Exiting program. Goodbye!")
			break
		} else if choice == 1 {
			for {
				fmt.Println("\n--- Library Demo ---")
				Library.RunLibraryMenu()
				fmt.Println("Return to main menu? (y/n)")
				var ans string
				fmt.Scan(&ans)
				if ans == "y" || ans == "Y" {
					break
				}
			}
		} else if choice == 2 {
			for {
				fmt.Println("\n--- Shapes Demo ---")
				Shapes.RunShapesDemo()
				fmt.Println("Return to main menu? (y/n)")
				var ans string
				fmt.Scan(&ans)
				if ans == "y" || ans == "Y" {
					break
				}
			}
		} else if choice == 3 {
			for {
				fmt.Println("\n--- Company Demo ---")
				Company.RunCompanyDemo()
				fmt.Println("Return to main menu? (y/n)")
				var ans string
				fmt.Scan(&ans)
				if ans == "y" || ans == "Y" {
					break
				}
			}
		} else if choice == 4 {
			for {
				fmt.Println("\n--- Bank Demo ---")
				Bank.RunBankMenu()
				fmt.Println("Return to main menu? (y/n)")
				var ans string
				fmt.Scan(&ans)
				if ans == "y" || ans == "Y" {
					break
				}
			}
		} else {
			fmt.Println("Invalid choice, please try again.")
		}
	}
}
