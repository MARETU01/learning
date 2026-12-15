package main

import (
	"fmt"
	"reflect"
)

type note struct{ text string }

func (n *note) String() string {
	if n == nil {
		return "空指针接收者"
	}
	return n.text
}

// 用反射观察动态类型和数据，不依赖指针布局。
// 非空接口还需要知道如何调用具体类型的方法，运行时通过方法表完成分派。
func inspect(s fmt.Stringer) {
	fmt.Printf("动态类型=%T, 接口为 nil=%t\n", s, s == nil)
	if s == nil {
		return
	}
	v := reflect.ValueOf(s)
	if v.Kind() == reflect.Pointer {
		fmt.Println("  指针为 nil:", v.IsNil())
	}
	fmt.Println("  调用 String:", s.String())
}

func main() {
	var s fmt.Stringer
	inspect(s)
	var p *note
	s = p // 指针为空，动态类型仍是 *note
	inspect(s)
	inspect(&note{"Go"})
}
