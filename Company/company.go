package Company

import "fmt"

type Employee interface {
	GetDetails() string
}

type FullTimeEmployee struct {
	Name   string
	Salary float64
}

func (f FullTimeEmployee) GetDetails() string {
	return fmt.Sprintf("Full-time employee: %s, Salary: %.2f", f.Name, f.Salary)
}

type PartTimeEmployee struct {
	Name  string
	Hours int
	Rate  float64
}

func (p PartTimeEmployee) GetDetails() string {
	totalPay := float64(p.Hours) * p.Rate
	return fmt.Sprintf("Part-time employee: %s, Pay: %.2f", p.Name, totalPay)
}

type Company struct {
	Employees map[uint64]Employee
}

func NewCompany() *Company {
	return &Company{
		Employees: make(map[uint64]Employee),
	}
}

func (c *Company) AddEmployee(id uint64, e Employee) {
	c.Employees[id] = e
}

func (c *Company) ListEmployees() {
	fmt.Println("\n--- Company Employees ---")
	for id, emp := range c.Employees {
		fmt.Println("ID:", id, "|", emp.GetDetails())
	}
}

func RunCompanyDemo() {
	company := NewCompany()

	company.AddEmployee(1, FullTimeEmployee{
		Name:   "Bekzat",
		Salary: 5000,
	})

	company.AddEmployee(2, PartTimeEmployee{
		Name:  "Murat",
		Hours: 80,
		Rate:  20,
	})

	company.ListEmployees()
}
