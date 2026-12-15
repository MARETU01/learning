package main

import (
	"fmt"
	"time"
)

// 用有缓冲的 channel 存令牌，容量决定最多能积攒多少个令牌。
func refill(tokens chan<- struct{}) {
	select {
	case tokens <- struct{}{}:
	default:
		// 桶满了，丢掉多余的令牌。
	}
}

func allow(tokens <-chan struct{}) bool {
	select {
	case <-tokens:
		return true
	default:
		return false
	}
}

func main() {
	fmt.Println("=== 令牌桶限流 ===")
	tokens := make(chan struct{}, 3)
	for range cap(tokens) {
		refill(tokens)
	}

	fmt.Println("1) 突发 5 个请求，拿不到令牌就拒绝")
	for i := 1; i <= 5; i++ {
		fmt.Printf("请求 %d: 放行=%t\n", i, allow(tokens))
	}

	fmt.Println("2) 每 100ms 补一个令牌，后续请求排队等待")
	ticker := time.NewTicker(100 * time.Millisecond)
	defer ticker.Stop()
	stop := make(chan struct{})
	done := make(chan struct{})
	go func() {
		defer close(done)
		for {
			select {
			case <-ticker.C:
				refill(tokens)
			case <-stop:
				return
			}
		}
	}()

	start := time.Now()
	for i := 6; i <= 8; i++ {
		<-tokens
		fmt.Printf("请求 %d: 放行，距开始 %v\n", i, time.Since(start).Round(time.Millisecond))
	}
	close(stop)
	<-done
}
