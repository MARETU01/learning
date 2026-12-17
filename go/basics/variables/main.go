package main

import (
	"fmt"
	"strconv"
)

// 包级变量用 var 声明。短变量声明 := 只能用在函数内。
var defaultPort = 8080

func main() {
	fmt.Println("1) 声明、零值与赋值")
	var port int
	var host = "localhost"
	fmt.Printf("初始端口=%d\n", port)
	port = defaultPort
	fmt.Printf("默认地址=%s:%d\n", host, port)

	fmt.Println("2) 同一作用域内复用变量")
	// err 是新变量，port 沿用上面声明的变量。这里至少要有一个新的非空白变量。
	port, err := strconv.Atoi("9000")
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Println("解析成功，port =", port)
	// port, err := strconv.Atoi("8000") // 编译错误：没有新变量

	fmt.Println("3) 内层的 := 遮蔽外层变量")
	// if 的初始化语句有自己的作用域。这里的 port 和 err 都是新变量。
	if port, err := strconv.Atoi("abc"); err != nil {
		fmt.Printf("if 内部：port=%d，err=%v\n", port, err)
	}
	fmt.Printf("if 外部：port=%d，err=%v\n", port, err)

	fmt.Println("4) 用 = 更新外层变量")
	if port, err = strconv.Atoi("8081"); err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("最终地址=%s:%d\n", host, port)
}
