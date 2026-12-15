package main

import (
	"fmt"
	"log"
	"os"
	"os/exec"
	"sync"
	"time"
)

func main() {
	if len(os.Args) > 1 && os.Args[1] == "-child" {
		var wg sync.WaitGroup
		end := time.Now().Add(220 * time.Millisecond)
		for range 8 {
			wg.Go(func() {
				for time.Now().Before(end) {
				} // 模拟可运行的计算任务
			})
		}
		wg.Wait()
		time.Sleep(120 * time.Millisecond) // 观察空闲阶段
		return
	}

	fmt.Println("2 个 P 运行 8 个任务。观察 idleprocs（空闲 P）、runqueue（全局队列）与各 P 的队列。")
	exe, err := os.Executable()
	if err != nil {
		log.Fatal(err)
	}
	cmd := exec.Command(exe, "-child")
	cmd.Env = append(os.Environ(), "GOMAXPROCS=2", "GODEBUG=schedtrace=50")
	cmd.Stderr = os.Stderr
	if err := cmd.Run(); err != nil {
		log.Fatal(err)
	}
}
