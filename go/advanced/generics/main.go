package main

import "fmt"

// T 由调用方决定。Stack[int] 和 Stack[string] 共用同一份实现。
type Stack[T any] struct {
	items []T
}

func (s *Stack[T]) Push(v T) { s.items = append(s.items, v) }

func (s *Stack[T]) Pop() (T, bool) {
	var zero T
	if len(s.items) == 0 {
		return zero, false
	}
	i := len(s.items) - 1
	v := s.items[i]
	s.items[i] = zero // 避免底层数组继续持有已弹出的指针
	s.items = s.items[:i]
	return v, true
}

// 编译器可以从参数推断 T。
func reverse[T any](values []T) []T {
	var stack Stack[T]
	for _, v := range values {
		stack.Push(v)
	}
	out := make([]T, len(values))
	for i := range out {
		out[i], _ = stack.Pop()
	}
	return out
}

func main() {
	fmt.Println("=== 泛型栈与泛型函数 ===")
	fmt.Println(reverse([]int{1, 2, 3}))
	fmt.Println(reverse([]string{"甲", "乙", "丙"}))
	var empty Stack[int]
	fmt.Println(empty.Pop()) // 0 false，区别于弹出有效值 0
}
