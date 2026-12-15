package main

import (
	"bytes"
	"fmt"
	"runtime"
)

func header() []byte {
	data := make([]byte, 16<<20)
	copy(data, "Go!")
	// 限制容量可以让下次 append 分配新数组，但这三个字节仍属于原数组。
	return data[:3:3]
}

func showHeap(stage string, s []byte) {
	runtime.GC()
	var m runtime.MemStats
	runtime.ReadMemStats(&m)
	fmt.Printf("%s: %q, len=%d, cap=%d, 堆=%.2f MiB\n",
		stage, s, len(s), cap(s), float64(m.HeapAlloc)/(1<<20))
}

func main() {
	fmt.Println("=== 切片扩容与内存滞留 ===")
	s := header()
	showHeap("1) 只保留头三个字节", s)

	// 超出容量后 append 复制到新数组。保留旧切片时，大数组依然存活。
	next := append(s, '?')
	next[0] = 'g'
	fmt.Printf("2) 扩容后原切片=%q, 新切片=%q, 新容量=%d\n", s, next, cap(next))

	// 只需要保留原来的内容时，直接复制一份即可。
	s = bytes.Clone(s)
	showHeap("3) 复制后丢弃原切片", s)
}
