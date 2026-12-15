package main

import (
	"context"
	"fmt"
	"os"
	"os/signal"
	"sync"
	"time"
)

func main() {
	// Ctrl+C 或演示计时结束后，停止接单，处理完已经接收的任务。
	signalCtx, stop := signal.NotifyContext(context.Background(), os.Interrupt)
	defer stop()
	ctx, cancel := context.WithTimeout(signalCtx, 220*time.Millisecond)
	defer cancel()

	jobs := make(chan int, 2)
	var wg sync.WaitGroup
	wg.Go(func() {
		for id := range jobs {
			time.Sleep(60 * time.Millisecond)
			fmt.Println("完成任务", id)
		}
	})
	ticker := time.NewTicker(40 * time.Millisecond)
	defer ticker.Stop()
	for id := 1; ctx.Err() == nil; id++ {
		select {
		case <-ticker.C:
			select {
			case jobs <- id:
				fmt.Println("接收任务", id)
			case <-ctx.Done():
			}
		case <-ctx.Done():
		}
	}
	fmt.Println("停止接单，等待剩余任务")
	close(jobs) // 由唯一发送方关闭，工作协程会读完缓冲区再退出
	wg.Wait()
	fmt.Println("安全退出")
}
