package main

import "fmt"

type Status int

const (
	Unknown Status = iota // 0，给零值一个明确的含义
	Pending               // 1，沿用上一条声明的类型和表达式，iota 每条常量声明递增一次
	Done                  // 2
)

type Permission uint8

// 新的 const 块从 iota = 0 开始。每个权限占一位，可以自由组合。
const (
	Read Permission = 1 << iota
	Write
	Execute
)

func main() {
	fmt.Println("1) 无类型常量与有类型常量")
	const size = 100
	var count int32 = size
	var ratio float64 = size
	fmt.Printf("同一个常量赋给两种类型：%T=%d，%T=%.1f\n", count, count, ratio, ratio)

	const limit int32 = 100
	// var x float64 = limit // 编译错误：有类型常量需要显式转换
	fmt.Println("转换后的上限 =", float64(limit))
	// const tooBig uint8 = 256 // 编译错误：常量超出 uint8 的取值范围

	fmt.Println("2) 用 iota 定义一组状态")
	var status Status
	fmt.Printf("初始状态=%d，是否未知=%t\n", status, status == Unknown)
	fmt.Printf("待处理=%d，已完成=%d\n", Pending, Done)
	// Status 仍可取其他整数值。接收外部输入时要检查状态是否合法。

	fmt.Println("3) 用 iota 定义位标志")
	fmt.Printf("读=%03b，写=%03b，执行=%03b\n", Read, Write, Execute)
	p := Read | Write
	fmt.Printf("组合=%03b，可读=%t，可执行=%t\n", p, p&Read != 0, p&Execute != 0)
}
