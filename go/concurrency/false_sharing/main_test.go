package main

import "testing"

// 每次用两个 goroutine 各写 10 万次，减少启动成本对比较的影响。
func BenchmarkAdjacent(b *testing.B) {
	var pair adjacent
	for b.Loop() {
		increment(&pair.a, &pair.b, 100000)
	}
}

func BenchmarkPadded(b *testing.B) {
	var pair padded
	for b.Loop() {
		increment(&pair.a, &pair.b, 100000)
	}
}
