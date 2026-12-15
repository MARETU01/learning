package main

import (
	"fmt"
	"sync"
)

func main() {
	var a, b sync.Mutex
	var wg sync.WaitGroup
	// 两个任务各持有一把锁，等双方都尝试过第二把锁再释放。
	var held, tried sync.WaitGroup
	held.Add(2)
	tried.Add(2)
	run := func(name string, first, second *sync.Mutex) {
		first.Lock()
		defer first.Unlock()
		held.Done()
		held.Wait()
		// 如果这里都使用 Lock，就会循环等待。TryLock 让示例可以自行结束。
		if second.TryLock() {
			second.Unlock()
		} else {
			fmt.Println(name, "无法获得第二把锁")
		}
		tried.Done()
		tried.Wait()
	}
	wg.Go(func() { run("A -> B", &a, &b) })
	wg.Go(func() { run("B -> A", &b, &a) })
	wg.Wait()

	fmt.Println("解决方法：所有任务按 A、B 的顺序加锁")
	for i := range 2 {
		wg.Go(func() {
			a.Lock()
			defer a.Unlock()
			b.Lock()
			defer b.Unlock()
			fmt.Println("完成任务", i)
		})
	}
	wg.Wait()
}
