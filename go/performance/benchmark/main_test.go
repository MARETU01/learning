package main

import (
	"slices"
	"testing"
)

func TestSquares(t *testing.T) {
	want := []int{0, 1, 4, 9, 16}
	for _, f := range []func(int) []int{grow, prealloc} {
		if got := f(len(want)); !slices.Equal(got, want) {
			t.Errorf("得到 %v，期望 %v", got, want)
		}
	}
}

// 让两组测试的结果都逃逸到堆上，模拟调用者保存切片的场景。
var result []int

// b.Loop 自动控制运行次数。两组测试每次都生成 1000 个元素。
func BenchmarkGrow(b *testing.B) {
	for b.Loop() {
		result = grow(1000)
	}
}

func BenchmarkPrealloc(b *testing.B) {
	for b.Loop() {
		result = prealloc(1000)
	}
}
