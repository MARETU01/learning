package main

import (
	"fmt"
	"runtime"
	"time"
)

// 固定工作量，循环内没有主动让出执行权的调用，即使抢占关闭也会自行结束。
func calculate(started chan<- struct{}, result chan<- uint64) {
	close(started)
	var v uint64 = 1
	for range 120_000_000 {
		v = v*1664525 + 1013904223
	}
	result <- v
}

func main() {
	old := runtime.GOMAXPROCS(1)
	defer runtime.GOMAXPROCS(old)
	started := make(chan struct{})
	result := make(chan uint64, 1)
	start := time.Now()
	go calculate(started, result)
	<-started
	// 只有一个 P。检查主 goroutine 恢复执行时，计算任务是否已经完成。
	select {
	case v := <-result:
		fmt.Println("本次恢复执行时已完成，结果:", v)
	default:
		fmt.Println("计算还未完成，主 goroutine 已获得执行机会，耗时:", time.Since(start))
		fmt.Println("最终结果:", <-result)
	}
	fmt.Println("调度时机不固定，可结合执行跟踪观察抢占。")
}
