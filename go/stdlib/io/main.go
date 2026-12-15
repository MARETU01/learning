package main

import (
	"bytes"
	"fmt"
	"io"
	"log"
	"strings"
)

func main() {
	// Reader 可以组合成一个连续的数据源，Writer 可以同时写入多个目标。
	src := io.MultiReader(strings.NewReader("Hello, "), strings.NewReader("Go!"))
	var dst, backup bytes.Buffer
	n, err := io.Copy(io.MultiWriter(&dst, &backup), src)
	if err != nil {
		log.Fatal(err)
	}
	fmt.Printf("复制 %d 字节，正文=%q，备份=%q\n", n, dst.String(), backup.String())

	var header [5]byte
	if _, err := io.ReadFull(&dst, header[:]); err != nil {
		log.Fatal(err)
	}
	fmt.Printf("读取固定长度的头部=%q，剩余=%q\n", header, dst.String())
}
