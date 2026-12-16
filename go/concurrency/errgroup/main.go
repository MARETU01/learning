package main

import (
	"context"
	"errors"
	"fmt"
	"time"

	"golang.org/x/sync/errgroup"
)

var errWorker3 = errors.New("worker 3 遇到错误")

// 只在开始时检查一次 ctx，随后调用 time.Sleep，就会错过等待期间的取消信号。
func work(ctx context.Context, id int, delay time.Duration) error {
	select {
	case <-ctx.Done():
		fmt.Printf("worker %d 退出，原因是 %v\n", id, ctx.Err())
		return ctx.Err()
	case <-time.After(delay):
		return nil
	}
}

func runWithFailure() error {
	g, ctx := errgroup.WithContext(context.Background())
	for id := 1; id <= 5; id++ {
		g.Go(func() error {
			if err := work(ctx, id, time.Duration(id)*100*time.Millisecond); err != nil {
				return err
			}
			if id == 3 {
				return errWorker3
			}
			fmt.Printf("worker %d 完成\n", id)
			return nil
		})
	}
	// 首个错误取消派生的 ctx。Wait 等所有任务退出后返回该错误。
	return g.Wait()
}

func runLimited() error {
	var g errgroup.Group
	g.SetLimit(2) // 满员时，下一次 g.Go 会等待空位。
	for id := 1; id <= 10; id++ {
		g.Go(func() error {
			time.Sleep(200 * time.Millisecond) // 模拟固定耗时的任务
			fmt.Printf("worker %d 完成\n", id)
			return nil
		})
	}
	return g.Wait()
}

func runWithTimeout(parent context.Context) error {
	ctx, cancel := context.WithTimeout(parent, 100*time.Millisecond)
	defer cancel()

	g, groupCtx := errgroup.WithContext(ctx)
	for id := 1; id <= 5; id++ {
		g.Go(func() error {
			return work(groupCtx, id, 200*time.Millisecond)
		})
	}
	return g.Wait()
}

func main() {
	fmt.Println("=== 演示 1：worker 3 失败，其他未完成的任务响应取消 ===")
	start := time.Now()
	if err := runWithFailure(); err != nil {
		fmt.Println("首个错误为", err)
	}
	fmt.Printf("耗时 %v\n\n", time.Since(start))

	fmt.Println("=== 演示 2：10 个任务，最多同时运行 2 个 ===")
	start = time.Now()
	if err := runLimited(); err != nil {
		fmt.Println("任务失败", err)
	}
	fmt.Printf("耗时 %v\n\n", time.Since(start))

	fmt.Println("=== 演示 3：任务需要 200 ms，超时设为 100 ms ===")
	start = time.Now()
	if err := runWithTimeout(context.Background()); err != nil {
		fmt.Println("任务组返回", err)
	}
	fmt.Printf("耗时 %v\n", time.Since(start))
}
