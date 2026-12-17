package main

import (
	"fmt"

	// 导入路径由 go.mod 中的模块路径 learning/go 加上包的相对目录组成。
	_ "learning/go/basics/packages/banner"
	greet "learning/go/basics/packages/greeting"
)

func main() {
	fmt.Println("2) 进入 main，使用别名 greet 调用 greeting 包")
	fmt.Println(greet.Hello("  小林  "))
	fmt.Println(greet.Hello(""))
	// greet.normalize("") // 编译错误：小写开头的 normalize 只在 greeting 包内可见
	// 去掉导入别名 greet 后，使用包名 greeting.Hello 调用。
}
