package main

import (
	"fmt"
	"sync/atomic"

	"golang.org/x/sync/singleflight"
)

func main() {
	fmt.Println("=== singleflight 合并相同 key 的并发请求 ===")
	var group singleflight.Group
	var calls atomic.Int32
	ready := make(chan struct{})
	query := func() (any, error) {
		calls.Add(1)
		<-ready // 模拟数据库还没返回，保证下面的请求有重叠
		return "Alice", nil
	}

	// DoChan 立即返回结果通道。相同 key 的查询正在执行时，后续请求共享结果。
	var results [5]<-chan singleflight.Result
	for i := range results {
		results[i] = group.DoChan("user:1", query)
	}
	close(ready)
	for i, ch := range results {
		r := <-ch
		fmt.Printf("请求 %d: 结果=%v, 错误=%v, 共享=%t\n", i+1, r.Val, r.Err, r.Shared)
	}
	fmt.Println("5 个并发请求，实际查询次数:", calls.Load())

	// 任务结束后再查同一个 key 会重新执行。singleflight 只合并进行中的请求。
	value, err, shared := group.Do("user:1", query)
	fmt.Printf("再次请求: 结果=%v, 错误=%v, 共享=%t, 累计查询=%d\n", value, err, shared, calls.Load())
}
