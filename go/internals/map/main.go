package main

import "fmt"

// Swiss Table 单组查找模型：每组 8 个槽，控制字节记录哈希低 7 位或空槽标记。
// 这里直接给出哈希值，逐槽比较，省略真实哈希、跨组探测和扩容。
type group struct {
	ctrl   [8]byte
	keys   [8]string
	values [8]int
}

func (g *group) lookup(key string, hash uint64) (int, bool) {
	h2 := byte(hash & 0x7f)
	for i, tag := range g.ctrl {
		if tag != h2 {
			continue
		}
		fmt.Printf("  槽 %d 的指纹匹配，再比较 %q 与 %q\n", i, key, g.keys[i])
		if g.keys[i] == key {
			return g.values[i], true
		}
	}
	return 0, false
}

func main() {
	g := group{
		ctrl:   [8]byte{5, 9, 5, 0x80, 0x80, 0x80, 0x80, 0x80},
		keys:   [8]string{"甲", "乙", "丙"},
		values: [8]int{10, 20, 30},
	}
	fmt.Println("1) 指纹相同的两个键")
	fmt.Println(g.lookup("丙", 133))
	fmt.Println("2) 指纹匹配，完整键不匹配")
	fmt.Println(g.lookup("丁", 261))
}
