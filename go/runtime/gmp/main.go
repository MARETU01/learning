package main

import (
	"fmt"
	"runtime"
	"sync"
	"time"
)

// G 是 goroutine，M 是操作系统线程，P 是执行 Go 代码所需的调度资源。
// M 持有 P 时可以运行 G。GOMAXPROCS 控制 P 的数量，不限制创建多少个 G。
func calculate(seed uint64) uint64 {
	for range 10_000_000 {
		seed = seed*1664525 + 1013904223
	}
	return seed
}

func run(procs int) {
	old := runtime.GOMAXPROCS(procs)
	defer runtime.GOMAXPROCS(old)

	// 让相同数量的 G 做相同的计算，改变可同时执行 Go 代码的 P 数量。
	start := time.Now()
	var wg sync.WaitGroup
	var results [8]uint64
	for i := range results {
		wg.Go(func() {
			results[i] = calculate(uint64(i + 1))
		})
	}
	wg.Wait()

	var sum uint64
	for _, n := range results {
		sum += n
	}
	fmt.Printf("GOMAXPROCS=%d, 任务数=%d, 校验和=%d, 耗时=%v\n",
		procs, len(results), sum, time.Since(start))
}

func main() {
	fmt.Println("=== GMP 调度与 CPU 密集型任务 ===")
	fmt.Printf("逻辑 CPU=%d, 初始 GOMAXPROCS=%d\n", runtime.NumCPU(), runtime.GOMAXPROCS(0))
	run(1)
	run(2)
	fmt.Println("校验和应该相同，耗时还会受 CPU 配额和其他任务影响。")
}
