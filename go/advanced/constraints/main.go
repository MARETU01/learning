package main

import "fmt"

// ~int 允许底层类型是 int 的自定义类型。联合类型中的每种类型都支持加法。
type Number interface {
	~int | ~int64 | ~float64
}

func sum[T Number](values ...T) T {
	var total T
	for _, v := range values {
		total += v
	}
	return total
}

// map 的键必须可以比较，any 无法保证这一点。
func counts[K comparable](keys ...K) map[K]int {
	m := make(map[K]int)
	for _, k := range keys {
		m[k]++
	}
	return m
}

func main() {
	type Points int
	total := sum(Points(10), Points(20))
	fmt.Printf("积分合计=%v，保留类型 %T\n", total, total)
	fmt.Println("浮点数求和:", sum(1.5, 2.25))
	fmt.Println("出现次数:", counts("Go", "SQL", "Go"))
}
