package main

import "fmt"

// 简化为一次指针覆盖。标记器已经扫描 A（黑），尚未扫描 B（灰）。
// B 原来指向白色对象 C，程序把这个引用移到 A，随后清空 B 的引用。
type node struct {
	name, color string
	ref         *node
}

func run(barrier bool) {
	c := &node{name: "C", color: "白"}
	a := &node{name: "A", color: "黑"}
	b := &node{name: "B", color: "灰", ref: c}
	fmt.Println("开启写屏障:", barrier)
	shade := func(n *node) {
		if n != nil && n.color == "白" {
			n.color = "灰"
			fmt.Println("  发现", n.name, "加入待扫描集合")
		}
	}
	store := func(dst, target *node) {
		// 教学模型保守地标记旧、新指针，省略真实写屏障的缓冲和批处理。
		if barrier {
			shade(dst.ref)
			shade(target)
		}
		dst.ref = target
	}
	store(a, b.ref)
	store(b, nil)
	shade(b.ref) // 扫描 B 时已看不到 C，也不会重新扫描 A
	b.color = "黑"
	if c.color == "灰" {
		c.color = "黑"
	}
	fmt.Printf("  A 仍指向 %s，标记结束时 C 为%s色，漏标=%t\n", a.ref.name, c.color, c.color == "白")
}

func main() {
	run(false)
	run(true)
}
