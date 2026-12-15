package main

import (
	"cmp"
	"fmt"
	"slices"
)

type student struct {
	name  string
	score int
}

func main() {
	nums := []int{7, 2, 5, 5, 1}
	slices.Sort(nums)
	fmt.Println("升序:", nums)
	// 二分查找要求输入已按同样的顺序排好。
	index, found := slices.BinarySearch(nums, 5)
	fmt.Println("第一个 5 的位置:", index, "找到:", found)

	students := []student{{"甲", 85}, {"乙", 90}, {"丙", 85}}
	slices.SortStableFunc(students, func(a, b student) int {
		return cmp.Compare(b.score, a.score)
	})
	fmt.Println("按成绩降序，同分保留原顺序:", students)
}
