package main

import (
	"fmt"
	"runtime"
)

// HeapAlloc 是当前堆上已分配的对象大小，TotalAlloc 是程序启动以来的累计分配量。
// NumGC 包括自动和手动触发的 GC，PauseTotalNs 记录累计暂停时间。
func printMemStats(stage string) {
	var m runtime.MemStats
	runtime.ReadMemStats(&m)
	const mb = 1024 * 1024
	fmt.Printf("%s: 堆 %.2f MiB, 累计分配 %.2f MiB, GC %d 次, 累计暂停 %.3f ms\n",
		stage, float64(m.HeapAlloc)/mb, float64(m.TotalAlloc)/mb, m.NumGC, float64(m.PauseTotalNs)/1e6)
}

func main() {
	fmt.Println("=== 对象的生命周期与 GC ===")
	runtime.GC()
	printMemStats("1) 初始")

	data := make([]byte, 16<<20)
	for i := range data {
		data[i] = 1
	}
	printMemStats("2) 分配 16 MiB")

	// GC 只能回收不可达对象。KeepAlive 保证 data 一直存活到这次统计结束。
	runtime.GC()
	printMemStats("3) 仍有引用，手动 GC")
	runtime.KeepAlive(data)

	data = nil
	runtime.GC()
	printMemStats("4) 解除引用，手动 GC")
	// 观察 HeapAlloc 下降，TotalAlloc 仍然累加。进程占用的物理内存可能稍后才下降。
}
