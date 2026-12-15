package main

import "fmt"

// 模拟运行时为小规模正整数计算候选容量的过程，省略溢出检查和分配器取整。
// 增长策略是实现细节，语言规范没有固定扩容倍数。
func nextCap(old, need int) int {
	if need <= old {
		return old
	}
	if need > 2*old {
		return need
	}
	const threshold = 256
	if old < threshold {
		return 2 * old
	}
	n := old
	for n < need {
		n += (n + 3*threshold) >> 2
	}
	return n
}

func main() {
	fmt.Println("=== 候选容量与实际容量（元素为 byte）===")
	for _, old := range []int{8, 128, 256, 512, 1024, 4096} {
		s := make([]byte, old)
		s = append(s, 1)
		fmt.Printf("原容量=%d, 候选=%d, 实际=%d\n", old, nextCap(old, old+1), cap(s))
	}
	// 一次追加大量元素时，候选容量至少要能容纳新长度。
	s := append(make([]byte, 8), make([]byte, 100)...)
	fmt.Printf("一次追加 100 个元素: 候选=%d, 实际=%d\n", nextCap(8, 108), cap(s))
}
