package main

import "fmt"

// 单线程模拟带缓冲 channel 的环形队列，省略锁和 goroutine 的挂起、唤醒。
// 返回 false 对应非阻塞 select 走 default 分支。
type ring struct {
	buf               [3]int
	send, recv, count int
}

func (q *ring) trySend(v int) bool {
	if q.count == len(q.buf) {
		return false
	}
	q.buf[q.send] = v
	q.send = (q.send + 1) % len(q.buf)
	q.count++
	return true
}

func (q *ring) tryRecv() (int, bool) {
	if q.count == 0 {
		return 0, false
	}
	v := q.buf[q.recv]
	q.buf[q.recv] = 0
	q.recv = (q.recv + 1) % len(q.buf)
	q.count--
	return v, true
}

func main() {
	var q ring
	for i := 1; i <= 4; i++ {
		ok := q.trySend(i)
		fmt.Printf("发送 %d，成功=%t，状态=%+v\n", i, ok, q)
	}
	fmt.Println(q.tryRecv())
	q.trySend(4)
	fmt.Printf("写指针绕回开头: %+v\n", q)
	for q.count > 0 {
		fmt.Println(q.tryRecv())
	}
	fmt.Println("空队列再次接收:")
	fmt.Println(q.tryRecv())
}
