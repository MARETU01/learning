// Package banner 演示匿名导入的初始化效果。
package banner

import "fmt"

// main 包用 _ 导入 banner，只执行包初始化，无需在 main 中引用包名。
func init() {
	fmt.Println("1) 匿名导入的 banner 包执行 init")
}
