package main

import (
	"fmt"
	"log"
	"os"
	"os/exec"
	"runtime"
)

// 在子进程启动前设置 GODEBUG，只输出本程序的 GC 日志，避开 go run 编译阶段的噪声。
func main() {
	if len(os.Args) > 1 && os.Args[1] == "-child" {
		data := make([]byte, 16<<20)
		runtime.GC()
		runtime.KeepAlive(data)
		runtime.GC()
		return
	}
	fmt.Println("关注两条 (forced) 日志的 A->B->C MB：开始时的堆、结束时的堆、存活堆。")
	fmt.Println("第一次仍引用 16 MiB 数据，第二次已不需要。MB goal 是目标堆大小。")
	exe, err := os.Executable()
	if err != nil {
		log.Fatal(err)
	}
	cmd := exec.Command(exe, "-child")
	cmd.Env = append(os.Environ(), "GODEBUG=gctrace=1")
	cmd.Stderr = os.Stderr
	if err := cmd.Run(); err != nil {
		log.Fatal(err)
	}
}
