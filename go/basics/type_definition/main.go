package main

import "fmt"

// 两个新类型的底层类型都是 int64。用不同类型可以防止传错参数。
type UserID int64
type OrderID int64

// 别名与原类型完全相同。改名时可以用别名兼容旧代码。
type CustomerID = UserID

func (id UserID) Valid() bool { return id > 0 }

func main() {
	fmt.Println("1) 类型定义与类型别名")
	var user UserID = 42
	var customer CustomerID = user
	var order OrderID = 42
	fmt.Printf("user=%T，customer=%T，order=%T\n", user, customer, order)
	fmt.Println("别名也能调用 Valid：", customer.Valid())
	// user = order // 编译错误：UserID 和 OrderID 是不同的定义类型
	// order.Valid() // 编译错误：OrderID 没有这个方法

	fmt.Println("2) 显式转换")
	var raw int64 = 7
	user = UserID(raw)
	fmt.Printf("转换前=%T(%d)，转换后=%T(%d)\n", raw, raw, user, user)

	fmt.Println("3) 转换可能丢失信息")
	n := 300
	// 变量转换为 uint8 时只保留低 8 位。需要保留原值时应先检查范围。
	fmt.Printf("%d 转成 uint8 得到 %d\n", n, uint8(n))
	// uint8(300) // 直接转换常量 300 会在编译时报告溢出
}
