package main

import (
	"context"
	"fmt"
	"log"
	"os"
	"runtime/trace"
	"sync"
	"time"
)

func main() {
	f, err := os.CreateTemp("", "go-trace-*.out")
	if err != nil {
		log.Fatal(err)
	}
	if err := trace.Start(f); err != nil {
		log.Fatal(err)
	}

	// 同一个任务的 context 可以跨 goroutine 关联多个执行区间。
	ctx, task := trace.NewTask(context.Background(), "处理订单")
	var wg sync.WaitGroup
	for _, name := range []string{"查库存", "查价格"} {
		wg.Go(func() {
			trace.WithRegion(ctx, name, func() {
				time.Sleep(20 * time.Millisecond)
				trace.Log(ctx, "结果", name+"完成")
			})
		})
	}
	wg.Wait()
	task.End()
	trace.Stop() // 等待跟踪数据写入文件
	if err := f.Close(); err != nil {
		log.Fatal(err)
	}
	fmt.Printf("查看任务和执行区间: go tool trace \"%s\"\n", f.Name())
}
