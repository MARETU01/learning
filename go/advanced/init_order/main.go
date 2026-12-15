package main

import (
	"fmt"

	"learning/go/advanced/init_order/config"
)

// 先初始化导入的包。同一包内的变量按依赖关系初始化，即使 address 写在 host 前面。
var address = buildAddress(host, config.Port)
var host = loadHost()

func loadHost() string {
	fmt.Println("3) 初始化 main.host")
	return "localhost"
}

func buildAddress(host string, port int) string {
	fmt.Println("4) 初始化 main.address")
	return fmt.Sprintf("%s:%d", host, port)
}

func init() { fmt.Println("5) 执行 main.init，此时地址为", address) }

func main() { fmt.Println("6) 进入 main.main") }
