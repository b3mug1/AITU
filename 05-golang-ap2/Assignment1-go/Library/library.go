package Library

import "fmt"

type Book struct {
	ID         string
	Title      string
	Author     string
	IsBorrowed bool
}

type Library struct {
	Books map[string]Book
}

func NewLibrary() *Library {
	return &Library{
		Books: make(map[string]Book),
	}
}

func (l *Library) AddBook(book Book) {
	l.Books[book.ID] = book
	fmt.Println("Book added.")
}

func (l *Library) BorrowBook(id string) {
	book, exists := l.Books[id]
	if !exists {
		fmt.Println("Book not found.")
		return
	}

	if book.IsBorrowed {
		fmt.Println("Book already borrowed.")
		return
	}

	book.IsBorrowed = true
	l.Books[id] = book
	fmt.Println("Book borrowed.")
}

func (l *Library) ReturnBook(id string) {
	book, exists := l.Books[id]
	if !exists {
		fmt.Println("Book not found.")
		return
	}

	book.IsBorrowed = false
	l.Books[id] = book
	fmt.Println("Book returned.")
}

func (l *Library) ListAvailableBooks() {
	fmt.Println("\nAvailable books:")
	for _, book := range l.Books {
		if !book.IsBorrowed {
			fmt.Println("-", book.Title, "by", book.Author)
		}
	}
}
