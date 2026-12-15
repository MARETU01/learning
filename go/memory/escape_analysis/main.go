package main

import "fmt"

// 在 go 目录执行 go run -gcflags="-m -l" ./memory/escape_analysis
// -m 打印逃逸分析结果，-l 关闭内联，方便看清函数边界。

// 这里只读取指针指向的值，p 不会被保存到函数外。
func read(p *int) int {
	return *p
}

func localValue() int {
	local := 10
	return read(&local)
}

// 调用者在函数返回后还要使用这个地址，观察 moved to heap: shared。
func newValue() *int {
	shared := 20
	return &shared
}

func main() {
	fmt.Println("=== 逃逸分析 ===")
	fmt.Println("1) 传指针给 read:", localValue())
	p := newValue()
	fmt.Println("2) 取出返回的指针:", *p)
	// fmt.Println 的接口参数也可能产生逃逸信息，注意区分对应的行号。
}
