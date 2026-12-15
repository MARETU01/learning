package main

import "testing"

func TestRefill(t *testing.T) {
	tokens := make(chan struct{}, 2)
	if allow(tokens) {
		t.Fatal("空桶不应放行")
	}

	refill(tokens)
	refill(tokens)
	refill(tokens) // 多余的令牌不会累积
	if !allow(tokens) || !allow(tokens) || allow(tokens) {
		t.Fatal("容量为 2 的桶应恰好放行两次")
	}
}
