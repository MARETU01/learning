package main

import (
	"context"
	"fmt"
	"time"
)

// 模拟等待下游响应。等待过程中也要监听取消信号。
func request(ctx context.Context, delay time.Duration) error {
	timer := time.NewTimer(delay)
	defer timer.Stop()
	select {
	case <-timer.C:
		return nil
	case <-ctx.Done():
		return ctx.Err()
	}
}

func main() {
	fmt.Println("=== context 超时与取消 ===")

	fmt.Println("1) 正常完成:", request(context.Background(), 20*time.Millisecond))

	ctx, cancel := context.WithTimeout(context.Background(), 50*time.Millisecond)
	defer cancel()
	fmt.Println("2) 只等 50ms，下游需要 1s:", request(ctx, time.Second))

	// 即使子任务还有剩余时间，取消父 context 也会通知子任务。
	parent, stop := context.WithCancel(context.Background())
	child, release := context.WithTimeout(parent, time.Minute)
	defer release()
	result := make(chan error)
	go func() {
		result <- request(child, time.Minute)
	}()
	stop()
	fmt.Println("3) 主动取消父任务，子任务返回:", <-result)
}
