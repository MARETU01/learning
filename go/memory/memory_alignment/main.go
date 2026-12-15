package main

import (
	"fmt"
	"unsafe"
)

// 字段相同，排列顺序不同。编译器会插入填充字节来满足对齐要求。
type record struct {
	active bool
	id     int64
	level  byte
}

type compactRecord struct {
	id     int64
	active bool
	level  byte
}

func main() {
	fmt.Println("=== 结构体内存对齐（单位：字节）===")
	var a record
	var b compactRecord

	// Offsetof 是字段相对结构体起始地址的偏移量。
	fmt.Printf("1) 原顺序: active=%d, id=%d, level=%d\n",
		unsafe.Offsetof(a.active), unsafe.Offsetof(a.id), unsafe.Offsetof(a.level))
	fmt.Printf("   大小=%d, 对齐=%d\n", unsafe.Sizeof(a), unsafe.Alignof(a))

	fmt.Printf("2) 调整后: id=%d, active=%d, level=%d\n",
		unsafe.Offsetof(b.id), unsafe.Offsetof(b.active), unsafe.Offsetof(b.level))
	fmt.Printf("   大小=%d, 对齐=%d\n", unsafe.Sizeof(b), unsafe.Alignof(b))

	// 结构体尾部也可能有填充，以便数组里的下一个元素满足对齐要求。
	fmt.Printf("3) 1000 个元素的数组: %d -> %d\n",
		unsafe.Sizeof([1000]record{}), unsafe.Sizeof([1000]compactRecord{}))
}
