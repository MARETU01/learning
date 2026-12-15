package main

import (
	"fmt"
	"regexp"
)

func main() {
	// 固定表达式只编译一次。第 0 项是完整匹配，后面是括号内的捕获组。
	re := regexp.MustCompile(`([a-z_]+)=([0-9]+)`)
	line := "user_id=42 status=200 elapsed_ms=15"
	for _, match := range re.FindAllStringSubmatch(line, -1) {
		fmt.Printf("字段 %s 的值是 %s\n", match[1], match[2])
	}
	fmt.Println("替换数字:", re.ReplaceAllString(line, "$1=***"))
}
