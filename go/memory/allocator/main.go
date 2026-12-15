package main

import "fmt"

// 模拟同一大小等级的小对象分配。每个 P 的 mcache 向 mcentral 获取 span，
// mcentral 缺少可用 span 时向 mheap 申请页。这里忽略并发、清扫和大对象路径。
type span struct {
	id, free int
}

type central struct {
	partial []span
	pages   int
}

func (c *central) refill() span {
	if len(c.partial) > 0 {
		s := c.partial[0]
		c.partial = c.partial[1:]
		fmt.Println("mcentral 提供未满的 span", s.id)
		return s
	}
	c.pages++
	fmt.Println("mcentral 向 mheap 申请新页，建立 span", c.pages)
	return span{id: c.pages, free: 4} // 教学模型每页只放 4 个对象
}

func main() {
	c := central{pages: 1, partial: []span{{id: 1, free: 2}}}
	var cache span
	for i := 1; i <= 7; i++ {
		if cache.free == 0 {
			cache = c.refill()
		}
		cache.free--
		fmt.Printf("mcache 分配对象 %d，span %d 还剩 %d 个槽\n", i, cache.id, cache.free)
	}
}
