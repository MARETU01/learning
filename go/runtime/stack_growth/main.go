package main

import (
	"fmt"
	"runtime"
)

func show(depth int) {
	var m runtime.MemStats
	runtime.ReadMemStats(&m)
	fmt.Printf("递归深度=%d，进程的 StackInuse=%d KiB\n", depth, m.StackInuse>>10)
}

// 每一层都在递归返回后读取本层数组，保留这些栈帧。
func recurse(depth int) int {
	var buf [4096]byte
	buf[depth%len(buf)] = byte(depth)
	if depth%64 == 0 {
		show(depth)
	}
	total := 0
	if depth < 256 {
		total = recurse(depth + 1)
	}
	return total + int(buf[depth%len(buf)])
}

func main() {
	fmt.Println("=== 递归触发栈增长，统计值包含其他 goroutine 的栈 ===")
	fmt.Println("校验和:", recurse(0))
}
