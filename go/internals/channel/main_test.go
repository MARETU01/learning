package main

import "testing"

func TestRingWrap(t *testing.T) {
	var q ring
	if _, ok := q.tryRecv(); ok {
		t.Fatal("空队列不应读出元素")
	}
	// 连续填满、取出一个、再填满，验证回绕后仍保持先进先出。
	for i := 1; i <= 3; i++ {
		if !q.trySend(i) {
			t.Fatalf("发送 %d 失败", i)
		}
	}
	for i := 1; i <= 10; i++ {
		if q.trySend(0) {
			t.Fatal("满队列不应覆盖旧数据")
		}
		if got, ok := q.tryRecv(); !ok || got != i {
			t.Fatalf("得到 %d, %t，期望 %d", got, ok, i)
		}
		if !q.trySend(i + 3) {
			t.Fatal("空位未复用")
		}
	}
}
