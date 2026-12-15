package main

import (
	"bytes"
	"fmt"
	"sync"
)

// 复用临时缓冲区。池中没有可用对象时，Get 会调用 New。
var buffers = sync.Pool{
	New: func() any {
		fmt.Println("  创建新缓冲区")
		return new(bytes.Buffer)
	},
}

func message(name string) string {
	buf := buffers.Get().(*bytes.Buffer)
	buf.Reset() // 清空上一次写入的内容，保留容量
	buf.WriteString("Hello, ")
	buf.WriteString(name)

	// 先取得独立的字符串，再归还缓冲区。Put 后不能继续读写 buf 或它的 Bytes()。
	result := buf.String()
	buffers.Put(buf)
	return result
}

func main() {
	fmt.Println("=== sync.Pool 复用缓冲区 ===")
	for _, name := range []string{"Go", "Alice", "Bob"} {
		fmt.Println(message(name))
	}
	fmt.Println("观察 New 被调用了几次。池中的对象随时可能被清除，不能依赖每次都复用。")
}
