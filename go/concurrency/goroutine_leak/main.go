package main

import (
	"context"
	"fmt"
	"runtime"
)

func main() {
	fmt.Println("=== 消费者提前退出，生产者怎么办？===")
	fmt.Println("初始 goroutine 数量:", runtime.NumGoroutine())

	fmt.Println("1) 无缓冲 channel 没有接收者时，发送方无法退出")
	values := make(chan int)
	ready := make(chan struct{})
	done := make(chan struct{})
	go func() {
		defer close(done)
		close(ready)
		values <- 42
	}()
	<-ready
	fmt.Println("发送尚未完成，goroutine 数量:", runtime.NumGoroutine())

	// 如果消费者永远不再接收，这个 goroutine 就泄漏了。这里主动接收，让它退出。
	fmt.Println("补一次接收:", <-values)
	<-done

	fmt.Println("2) 给发送方增加取消分支")
	ctx, cancel := context.WithCancel(context.Background())
	stopped := make(chan struct{})
	go func() {
		defer close(stopped)
		select {
		case values <- 42:
			fmt.Println("发送成功")
		case <-ctx.Done():
			fmt.Println("没有接收者，取消发送:", ctx.Err())
		}
	}()
	cancel()
	<-stopped // 等待退出信号，不靠 Sleep 猜测任务是否完成
	fmt.Println("两个发送任务都已结束")
}
