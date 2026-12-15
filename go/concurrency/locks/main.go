package main

import (
	"fmt"
	"sync"
	"sync/atomic"
)

// 两个写协程各加 10000 次，两个读协程同时读取快照。
func run(name string, add func(), read func() int64) {
	var wg sync.WaitGroup
	for range 2 {
		wg.Go(func() {
			for range 10_000 {
				add()
			}
		})
		wg.Go(func() {
			for range 10_000 {
				read()
			}
		})
	}
	wg.Wait()
	fmt.Printf("%s: 最终计数=%d, 期望=20000\n", name, read())
}

func main() {
	fmt.Println("=== 三种并发安全的计数方式 ===")

	// 1) 互斥锁：读写使用同一把锁，一次只允许一个 goroutine 进入。
	var mu sync.Mutex
	var a int64
	run("Mutex", func() {
		mu.Lock()
		a++
		mu.Unlock()
	}, func() int64 {
		mu.Lock()
		defer mu.Unlock()
		return a
	})

	// 2) 读写锁：多个读者可以同时持有读锁，写入时需要独占。
	var rw sync.RWMutex
	var b int64
	run("RWMutex", func() {
		rw.Lock()
		b++
		rw.Unlock()
	}, func() int64 {
		rw.RLock()
		defer rw.RUnlock()
		return b
	})

	// 3) 原子操作：适合单个计数器。多个字段需要一起更新时可以用锁保护。
	var c atomic.Int64
	run("Atomic", func() { c.Add(1) }, c.Load)
}
