package main

import "fmt"

// 生成相同的平方数列表，比较逐步扩容和提前分配容量两种写法。
func grow(n int) []int {
	var nums []int
	for i := range n {
		nums = append(nums, i*i)
	}
	return nums
}

func prealloc(n int) []int {
	nums := make([]int, 0, n)
	for i := range n {
		nums = append(nums, i*i)
	}
	return nums
}

func main() {
	fmt.Println("=== 切片预分配 ===")
	fmt.Println("逐步扩容:", grow(8))
	fmt.Println("提前分配:", prealloc(8))
	fmt.Println("在 go 目录运行 go test ./performance/benchmark -bench . -benchmem 比较耗时和分配次数")
}
