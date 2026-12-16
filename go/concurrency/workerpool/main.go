package main

import (
	"fmt"
	"sync"
	"time"
)

// 两个通道都不带缓冲。投递任务、计算和收集结果可以同时进行。
func squares(inputs []int) <-chan int {
	jobs := make(chan int)
	results := make(chan int)

	go func() {
		defer close(jobs)
		for _, n := range inputs {
			jobs <- n
		}
	}()

	var wg sync.WaitGroup
	for id := 1; id <= 3; id++ {
		wg.Go(func() {
			for n := range jobs {
				fmt.Printf("worker %d 处理 %d\n", id, n)
				time.Sleep(500 * time.Millisecond) // 模拟计算耗时
				results <- n * n
			}
		})
	}

	// 若在返回前同步等待，worker 会阻塞在发送结果这一步。
	go func() {
		wg.Wait()
		close(results)
	}()
	return results
}

func main() {
	start := time.Now()
	for result := range squares([]int{1, 2, 3, 4, 5}) {
		fmt.Println("平方为", result)
	}
	fmt.Println("耗时", time.Since(start))
}
