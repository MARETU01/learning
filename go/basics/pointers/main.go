package main

import "fmt"

// 本文件演示 Go 语言指针的常见用法：取址、解引用、函数传参、结构体指针接收者、new、以及一些易踩坑

type User struct {
	Name string
	Age  int
}

// 值接收者：不会修改调用者
func (u User) BirthdayByValue() {
	u.Age++
}

// 指针接收者：会修改调用者
func (u *User) BirthdayByPointer() {
	u.Age++
}

func exampleBasicPointer() {
	fmt.Println("1) 基本用法: 取址(&)、解引用(*):")

	var x int = 10
	p := &x
	fmt.Printf("x=%d address=%p\n", x, p)

	*p = 20
	fmt.Printf("after *p=20 -> x=%d *p=%d\n", x, *p)

	// 指针的零值是 nil
	var nilPtr *int
	fmt.Printf("nil pointer: %v\n", nilPtr)
	fmt.Println()
}

func incByValue(x int) {
	x++
}

func incByPointer(x *int) {
	*x++
}

func exampleFunctionArgs() {
	fmt.Println("2) 函数参数: 传值时分别复制整数和指针:")

	x := 1
	incByValue(x)
	fmt.Printf("after incByValue(x) -> x=%d\n", x)

	incByPointer(&x)
	fmt.Printf("after incByPointer(&x) -> x=%d\n", x)
	fmt.Println()
}

func exampleStructPointer() {
	fmt.Println("3) 结构体与指针接收者方法:")

	u := User{Name: "Alice", Age: 20}
	u.BirthdayByValue()
	fmt.Printf("after BirthdayByValue -> %+v\n", u)

	u.BirthdayByPointer()
	fmt.Printf("after BirthdayByPointer -> %+v\n", u)

	// 结构体指针可以直接访问字段，Go 会自动解引用
	up := &u
	up.Age += 10
	fmt.Printf("after up.Age+=10 -> %+v (up=%p)\n", u, up)
	fmt.Println()
}

func exampleNew() {
	fmt.Println("4) new: 分配零值并返回指针:")

	p := new(int) // *int, 指向一个值为 0 的 int
	fmt.Printf("p=%p *p=%d\n", p, *p)
	*p = 99
	fmt.Printf("after *p=99 -> *p=%d\n", *p)
	fmt.Println()
}

func exampleSliceAndMap() {
	fmt.Println("5) slice 和 map 按值传递时共享哪些数据:")

	// slice 本身是一个 descriptor，传参时拷贝 descriptor，但底层数组共享
	s := []int{1, 2, 3}
	modifySlice(s)
	fmt.Printf("after modifySlice -> %v\n", s)

	// 函数收到 map 值的副本，两者访问同一张表，所以写入的键值在调用方可见。
	m := map[string]int{"a": 1}
	modifyMap(m)
	fmt.Printf("after modifyMap -> %v\n", m)

	// 通常返回 append 得到的新切片。这里演示另一种方式：通过 *[]T 更新调用方的切片。
	arr := []int{1, 2}
	appendToSlice(&arr, 3, 4)
	fmt.Printf("after appendToSlice -> %v\n", arr)

	// map 也可以用指针，但一般没必要；仅在需要把 map 本身置为 nil/重建时才考虑
	fmt.Println()
}

func modifySlice(s []int) {
	if len(s) > 0 {
		s[0] = 100
	}
}

func modifyMap(m map[string]int) {
	m["b"] = 2
}

func appendToSlice(s *[]int, nums ...int) {
	*s = append(*s, nums...)
}

func exampleRangePointers() {
	fmt.Println("6) range 变量和切片元素取址")
	vals := []int{10, 20, 30}

	// 从 Go 1.22 起，:= 声明的 v 每轮独立，保存的是各轮副本的地址。
	var copies []*int
	for _, v := range vals {
		copies = append(copies, &v)
	}

	// 用 = 给循环外的变量赋值，所有指针都指向同一个 v。
	var reused []*int
	var v int
	for _, v = range vals {
		reused = append(reused, &v)
	}

	// 用索引取得切片元素本身的地址。
	var elements []*int
	for i := range vals {
		elements = append(elements, &vals[i])
	}

	fmt.Println("原切片", vals)
	vals[0] = 99
	fmt.Println("修改首元素后", vals)
	fmt.Println("每轮声明 v", *copies[0], *copies[1], *copies[2])
	fmt.Println("复用变量 v", *reused[0], *reused[1], *reused[2])
	fmt.Println("按索引取址", *elements[0], *elements[1], *elements[2])
}

func main() {
	fmt.Print("Go 指针示例输出:\n\n")

	exampleBasicPointer()
	exampleFunctionArgs()
	exampleStructPointer()
	exampleNew()
	exampleSliceAndMap()
	exampleRangePointers()
}
