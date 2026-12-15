package main

import (
	"fmt"
	"runtime"
	"runtime/debug"
)

// GOGC 控制堆增长目标，值越小，通常越早触发下一次 GC。
// 保留最近 8 块数据，让两次实验的存活对象大小接近。
func run(percent int) {
	old := debug.SetGCPercent(percent)
	defer debug.SetGCPercent(old)

	var blocks [8][]byte
	for i := range blocks {
		blocks[i] = make([]byte, 256<<10)
	}
	runtime.GC() // 先建立相同的起点，这次手动 GC 不计入下面的差值
	var before, after runtime.MemStats
	runtime.ReadMemStats(&before)
	for i := range 256 {
		blocks[i%len(blocks)] = make([]byte, 256<<10)
	}
	runtime.ReadMemStats(&after)
	runtime.KeepAlive(blocks)

	fmt.Printf("GOGC=%d: 累计分配 %.1f MiB, 自动 GC %d 次, 结束时堆大小 %.2f MiB\n",
		percent, float64(after.TotalAlloc-before.TotalAlloc)/(1<<20),
		after.NumGC-before.NumGC, float64(after.HeapAlloc)/(1<<20))
}

func main() {
	fmt.Println("=== 相同分配量下比较 GC 频率 ===")
	run(50)
	run(200)
	fmt.Println("每次运行的次数可能不同，内存软限制 GOMEMLIMIT 也会影响 GC 频率。")
}
