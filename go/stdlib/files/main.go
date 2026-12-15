package main

import (
	"bufio"
	"fmt"
	"log"
	"os"
	"path/filepath"
)

func run() error {
	// 在独立的临时目录中操作，退出时先关闭文件，再清理目录。
	dir, err := os.MkdirTemp("", "go-files-*")
	if err != nil {
		return err
	}
	defer os.RemoveAll(dir)
	path := filepath.Join(dir, "notes.txt")
	if err := os.WriteFile(path, []byte("学习 Go\n练习文件读写\n"), 0600); err != nil {
		return err
	}
	fmt.Println("临时文件:", path)

	f, err := os.Open(path)
	if err != nil {
		return err
	}
	defer f.Close()
	scanner := bufio.NewScanner(f)
	for i := 1; scanner.Scan(); i++ {
		fmt.Printf("第 %d 行: %s\n", i, scanner.Text())
	}
	return scanner.Err() // Scan 返回 false 可能是 EOF，也可能是读取失败
}

func main() {
	if err := run(); err != nil {
		log.Fatal(err)
	}
}
