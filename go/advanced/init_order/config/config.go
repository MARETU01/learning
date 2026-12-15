package config

import "fmt"

var Port = load()

func load() int {
	fmt.Println("1) 初始化 config.Port")
	return 8080
}

func init() {
	fmt.Println("2) 执行 config.init")
}
