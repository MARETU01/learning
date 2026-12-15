package main

import (
	"slices"
	"testing"
)

func TestStack(t *testing.T) {
	var s Stack[int]
	s.Push(0)
	if got, ok := s.Pop(); got != 0 || !ok {
		t.Fatal("0 是有效元素")
	}
	if _, ok := s.Pop(); ok {
		t.Fatal("空栈应返回 false")
	}

	got := reverse([]string{"Go", "SQL", "HTTP"})
	if !slices.Equal(got, []string{"HTTP", "SQL", "Go"}) {
		t.Fatal(got)
	}
}
