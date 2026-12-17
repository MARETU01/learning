package main

import "fmt"

func main() {
	fmt.Println("1) new 与 make")
	// new(T) 返回 *T，指向 T 的零值。make 用于初始化切片、map 和 channel。
	p := new([]int)
	s := make([]int, 3, 5)
	fmt.Printf("new([]int) 类型=%T，p == nil 为 %t，*p == nil 为 %t\n", p, p == nil, *p == nil)
	fmt.Printf("make 返回 %T，len=%d，cap=%d，内容=%v\n", s, len(s), cap(s), s)

	fmt.Println("2) copy 看长度，clear 将元素置零")
	src := []int{10, 20, 30, 40}
	empty := s[:0]
	fmt.Printf("目标 len=%d，cap=%d，复制了 %d 个元素\n", len(empty), cap(empty), copy(empty, src))
	n := copy(s, src)
	fmt.Printf("复制了 %d 个元素，min(len(s), len(src))=%d，结果=%v\n",
		n, min(len(s), len(src)), s)
	// clear 只处理传入切片长度范围内的元素。子切片与 s 共享底层数组。
	clear(s[1:])
	fmt.Printf("clear(s[1:]) 后=%v，len=%d，cap=%d\n", s, len(s), cap(s))

	fmt.Println("3) delete 删除一个键，clear 删除所有键")
	scores := make(map[string]int)
	scores["小王"], scores["小林"] = 80, 95
	delete(scores, "小王")
	fmt.Println("删除小王后：", scores)
	clear(scores)
	fmt.Printf("清空后 len=%d，是否为 nil=%t\n", len(scores), scores == nil)

	fmt.Println("4) 用 min 和 max 把分数限制在 0 到 100 之间")
	for _, score := range []int{-5, 85, 120} {
		fmt.Printf("%d → %d\n", score, min(100, max(0, score)))
	}
}
