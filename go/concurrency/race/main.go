package main

import (
	"flag"
	"fmt"
	"sync"
	"sync/atomic"
)

// 在 go 目录执行 go run -race ./concurrency/race -unsafe，观察报告中的两个访问位置。
func main() {
	unsafeMode := flag.Bool("unsafe", false, "故意让多个 goroutine 同时修改普通变量")
	flag.Parse()

	var count int64
	var safeCount atomic.Int64
	var wg sync.WaitGroup
	for range 4 {
		wg.Go(func() {
			for range 10_000 {
				if *unsafeMode {
					count++ // 读取、加一、写回，多个 goroutine 可能覆盖彼此的结果
				} else {
					safeCount.Add(1)
				}
			}
		})
	}
	wg.Wait() // 只保证所有任务已结束，无法保护任务之间的并发读写

	if *unsafeMode {
		fmt.Println("普通变量:", count, "期望 40000，即使结果正确也可能有数据竞争")
	} else {
		fmt.Println("原子计数:", safeCount.Load(), "期望 40000")
	}
}
