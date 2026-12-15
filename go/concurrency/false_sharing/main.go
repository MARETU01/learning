package main

import (
	"fmt"
	"sync"
	"sync/atomic"
	"unsafe"
)

// 两个计数器互不依赖，但如果位于同一缓存行，跨核写入可能反复使缓存失效。
type adjacent struct{ a, b atomic.Int64 }
type padded struct {
	a atomic.Int64
	_ [64]byte // 按常见的 64 字节缓存行演示，实际大小因 CPU 而异
	b atomic.Int64
}

func increment(a, b *atomic.Int64, n int) {
	var wg sync.WaitGroup
	for _, counter := range []*atomic.Int64{a, b} {
		wg.Go(func() {
			for range n {
				counter.Add(1)
			}
		})
	}
	wg.Wait()
}

func main() {
	var x adjacent
	var y padded
	increment(&x.a, &x.b, 10000)
	increment(&y.a, &y.b, 10000)
	fmt.Printf("相邻布局: 间隔 %d 字节，合计 %d\n", unsafe.Offsetof(x.b), x.a.Load()+x.b.Load())
	fmt.Printf("填充布局: 间隔 %d 字节，合计 %d\n", unsafe.Offsetof(y.b), y.a.Load()+y.b.Load())
	fmt.Println("在 go 目录执行 go test ./concurrency/false_sharing -bench . -cpu 2 比较耗时")
}
