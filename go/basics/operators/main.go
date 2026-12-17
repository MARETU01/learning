package main

import "fmt"

func main() {
	fmt.Println("1) 整数除法与取余")
	total, size := 7, 2
	fmt.Printf("7 / 2 = %d，7 %% 2 = %d\n", total/size, total%size)
	fmt.Printf("先转换再除=%.1f，先除再转换=%.1f\n",
		float64(total)/float64(size), float64(total/size))

	fmt.Println("2) 逻辑运算的短路求值")
	// && 左边为假、|| 左边为真时，右边的表达式不会执行。
	for _, s := range []string{"", "/home", "home"} {
		absolute := len(s) > 0 && s[0] == '/'
		fmt.Printf("路径=%q，以 / 开头=%t\n", s, absolute)
	}

	fmt.Println("3) 位运算")
	a, b := uint8(0b1100), uint8(0b1010)
	fmt.Printf("a=%08b，b=%08b\n", a, b)
	fmt.Printf("按位与 a & b  = %08b\n", a&b)
	fmt.Printf("按位或 a | b  = %08b\n", a|b)
	fmt.Printf("异或   a ^ b  = %08b\n", a^b)
	fmt.Printf("取反   ^a     = %08b\n", ^a)
	fmt.Printf("清位   a &^ b = %08b（将 b 中为 1 的对应位清零）\n", a&^b)
	fmt.Printf("左移一位=%08b，右移一位=%08b\n", a<<1, a>>1)

	fmt.Println("4) 优先级")
	// Go 中 << 与 * 同级，比 + 优先。混用时加括号更容易读。
	fmt.Println("1 + 2 << 3 =", 1+2<<3)
	fmt.Println("(1 + 2) << 3 =", (1+2)<<3)
}
