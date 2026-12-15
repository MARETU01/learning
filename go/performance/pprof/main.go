package main

import (
	"fmt"
	"log"
	"os"
	"runtime"
	"runtime/pprof"
	"time"
)

// 多次扫描同一块数据，方便在 CPU 采样中找到热点。
func checksum(data []byte) uint64 {
	var sum uint64
	for _, b := range data {
		sum = sum*31 + uint64(b)
	}
	return sum
}

func main() {
	fmt.Println("=== pprof 查看 CPU 热点和堆内存 ===")
	// 每次运行在系统临时目录创建新文件，避免覆盖之前的采样。
	cpu, err := os.CreateTemp("", "go-cpu-*.pprof")
	if err != nil {
		log.Fatal(err)
	}
	if err := pprof.StartCPUProfile(cpu); err != nil {
		log.Fatal(err)
	}

	data := make([]byte, 8<<20)
	for i := range data {
		data[i] = byte(i)
	}
	start := time.Now()
	var sum uint64
	for time.Since(start) < 500*time.Millisecond {
		sum = checksum(data)
	}
	pprof.StopCPUProfile() // 等采样数据写完，再关闭文件
	if err := cpu.Close(); err != nil {
		log.Fatal(err)
	}
	fmt.Println("校验和:", sum)
	fmt.Printf("1) 查看 CPU 热点: go tool pprof -top \"%s\"\n", cpu.Name())

	heap, err := os.CreateTemp("", "go-heap-*.pprof")
	if err != nil {
		log.Fatal(err)
	}
	// 采集一次 GC 之后的堆快照，确保 data 在采样时仍然可达。
	runtime.GC()
	if err := pprof.WriteHeapProfile(heap); err != nil {
		log.Fatal(err)
	}
	runtime.KeepAlive(data)
	if err := heap.Close(); err != nil {
		log.Fatal(err)
	}
	fmt.Printf("2) 查看存活对象占用: go tool pprof -top -inuse_space \"%s\"\n", heap.Name())
}
