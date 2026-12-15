package main

import "fmt"

// 单线程模拟两个 P 的本地运行队列。忽略全局队列、随机选择受害者和同步细节。
func steal(victim *[]int) []int {
	n := (len(*victim) + 1) / 2
	tasks := append([]int(nil), (*victim)[:n]...)
	*victim = (*victim)[n:]
	return tasks
}

func main() {
	p1 := []int{1, 2, 3, 4, 5, 6, 7}
	var p2 []int
	fmt.Println("初始队列 P1:", p1, "P2:", p2)
	if len(p2) == 0 {
		p2 = steal(&p1)
	}
	fmt.Println("P2 取走约一半任务后 P1:", p1, "P2:", p2)
	for len(p1)+len(p2) > 0 {
		if len(p1) > 0 {
			fmt.Println("P1 执行", p1[0])
			p1 = p1[1:]
		}
		if len(p2) > 0 {
			fmt.Println("P2 执行", p2[0])
			p2 = p2[1:]
		}
	}
}
