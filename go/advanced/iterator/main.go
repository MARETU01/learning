package main

import (
	"fmt"
	"iter"
)

// Seq2 每次交给 range 两个值，这里是原下标和元素。
func backward[T any](s []T) iter.Seq2[int, T] {
	return func(yield func(int, T) bool) {
		for i := len(s) - 1; i >= 0; i-- {
			if !yield(i, s[i]) {
				// 调用方 break 后 yield 返回 false，不能继续调用它。
				fmt.Println("收到停止信号，结束迭代")
				return
			}
		}
	}
}

func main() {
	fmt.Println("=== 从后往前找最近一次失败 ===")
	for i, state := range backward([]string{"失败", "成功", "失败", "成功"}) {
		fmt.Println(i, state)
		if state == "失败" {
			break
		}
	}
}
