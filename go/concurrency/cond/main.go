package main

import (
	"fmt"
	"sync"
)

// 用条件变量通知两个读者，数据已经就绪。
func main() {
	cond := sync.NewCond(&sync.Mutex{})
	var ready bool
	var data string
	var waiting, done sync.WaitGroup
	waiting.Add(2)
	for i := 1; i <= 2; i++ {
		done.Go(func() {
			cond.L.Lock()
			defer cond.L.Unlock()
			waiting.Done()
			for !ready {
				// Wait 释放锁并等待通知。返回前会重新获得锁，再检查条件。
				cond.Wait()
			}
			fmt.Println("读者", i, "得到", data)
		})
	}
	waiting.Wait()
	cond.L.Lock()
	data = "第一版配置"
	ready = true
	cond.Broadcast() // 唤醒全部等待者，Signal 则只唤醒一个
	cond.L.Unlock()
	done.Wait()
}
