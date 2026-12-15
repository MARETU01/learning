package main

import "fmt"

// 简化模型：标记期间对象之间的引用保持不变，省略并发标记和写屏障。
type object struct {
	name  string
	refs  []*object
	color string // 空字符串表示白色（尚未发现）
}

func mark(roots ...*object) {
	var queue []*object
	// 第一次发现对象时就标灰，避免重复入队，也能处理循环引用。
	visit := func(obj *object) {
		if obj.color == "" {
			obj.color = "灰"
			queue = append(queue, obj)
			fmt.Printf("发现 %s，白 -> 灰\n", obj.name)
		}
	}

	for _, root := range roots {
		visit(root)
	}
	for len(queue) > 0 {
		obj := queue[0]
		queue = queue[1:]
		for _, ref := range obj.refs {
			visit(ref)
		}
		obj.color = "黑"
		fmt.Printf("扫描完 %s 的引用，灰 -> 黑\n", obj.name)
	}
}

func main() {
	fmt.Println("=== 三色标记模拟 ===")
	a, b, c := &object{name: "A"}, &object{name: "B"}, &object{name: "C"}
	d, e := &object{name: "D"}, &object{name: "E"}
	a.refs = []*object{b, c}
	b.refs = []*object{a}
	d.refs = []*object{e}
	e.refs = []*object{d}

	fmt.Println("1) 根指向 A，A 和 B 互相引用，A 还指向 C，D 和 E 互相引用")
	mark(a)

	fmt.Println("2) 标记结束，检查所有对象")
	for _, obj := range []*object{a, b, c, d, e} {
		if obj.color == "" {
			fmt.Println(obj.name, "白色，从根不可达，可以回收")
		} else {
			fmt.Println(obj.name, "黑色，保留")
		}
	}
}
