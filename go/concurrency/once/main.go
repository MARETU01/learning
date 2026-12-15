package main

import (
	"fmt"
	"sync"
)

func main() {
	var once sync.Once
	var settings string
	var wg sync.WaitGroup
	for i := 1; i <= 5; i++ {
		wg.Go(func() {
			once.Do(func() {
				fmt.Println("只有一个 goroutine 负责加载配置")
				settings = "端口 8080"
			})
			// Do 返回后，其他调用者也能看到初始化完成的结果。
			fmt.Printf("请求 %d 读取配置: %s\n", i, settings)
		})
	}
	wg.Wait()
}
