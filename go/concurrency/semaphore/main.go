package main

import (
	"context"
	"fmt"
	"sync"
	"time"

	"golang.org/x/sync/semaphore"
)

func main() {
	fmt.Println("=== 总容量为 3，每个任务按需申请 1 或 2 个名额 ===")
	sem := semaphore.NewWeighted(3)
	ctx, cancel := context.WithTimeout(context.Background(), time.Second)
	defer cancel()
	var wg sync.WaitGroup
	for i, weight := range []int64{2, 1, 2, 2, 1} {
		// 在创建 goroutine 之前申请，满载时提交方会等待，超时则停止提交。
		if err := sem.Acquire(ctx, weight); err != nil {
			fmt.Println("申请失败:", err)
			break
		}
		wg.Go(func() {
			defer sem.Release(weight)
			fmt.Printf("任务 %d 开始，占用 %d\n", i+1, weight)
			time.Sleep(30 * time.Millisecond)
			fmt.Printf("任务 %d 完成，释放 %d\n", i+1, weight)
		})
	}
	wg.Wait()
}
