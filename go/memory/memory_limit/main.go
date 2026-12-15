package main

import (
	"fmt"
	"runtime"
	"runtime/debug"
)

func run(limit int64) {
	// 与 GOMEMLIMIT 对应，单位是字节。这是软限制，不能保证进程内存不超标。
	old := debug.SetMemoryLimit(limit)
	defer debug.SetMemoryLimit(old)
	runtime.GC()
	var before, after runtime.MemStats
	runtime.ReadMemStats(&before)
	var live [8][]byte
	for i := range 64 {
		live[i%len(live)] = make([]byte, 1<<20)
	}
	runtime.ReadMemStats(&after)
	runtime.KeepAlive(live)
	// 运行时管理的内存还包括栈和元数据，扣除已经归还给操作系统的部分。
	fmt.Printf("软限制 %d MiB，自动 GC %d 次，Sys - HeapReleased = %.2f MiB\n",
		limit>>20, after.NumGC-before.NumGC, float64(after.Sys-after.HeapReleased)/(1<<20))
}

func main() {
	fmt.Println("=== 保留最近 8 个 1 MiB 数据块，比较两种软限制 ===")
	old := debug.SetGCPercent(500) // 让软限制的影响更容易观察
	defer debug.SetGCPercent(old)
	run(24 << 20)
	run(96 << 20)
}
