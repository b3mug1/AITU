package Library

import "fmt"

func RunLibraryMenu() {
	library := NewLibrary()

	for {
		fmt.Println("\n1. Add book")
		fmt.Println("2. Borrow book")
		fmt.Println("3. Return book")
		fmt.Println("4. List available books")
		fmt.Println("5. Exit")

		var choice int
		fmt.Scan(&choice)

		if choice == 5 {
			break
		} else if choice == 1 {
			var id, title, author string
			fmt.Scan(&id, &title, &author)
			library.AddBook(Book{ID: id, Title: title, Author: author})
		} else if choice == 2 {
			var id string
			fmt.Scan(&id)
			library.BorrowBook(id)
		} else if choice == 3 {
			var id string
			fmt.Scan(&id)
			library.ReturnBook(id)
		} else if choice == 4 {
			library.ListAvailableBooks()
		} else {
			fmt.Println("Invalid choice, please try again.")
		}
	}
}
