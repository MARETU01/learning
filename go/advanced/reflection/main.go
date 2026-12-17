package main

import (
	"fmt"
	"reflect"
	"slices"
	"strconv"
	"strings"
)

type Years int

type User struct {
	Name string `json:"name" validate:"required"`
	Age  int    `json:"age" validate:"min=18"`
}

func (u User) Greet(prefix string) string {
	return prefix + "，" + u.Name
}

func exampleTypeAndValue(u User) {
	fmt.Println("1) 从接口值获取类型和值")
	var x any = u
	t, v := reflect.TypeOf(x), reflect.ValueOf(x)
	fmt.Printf("动态类型=%v, 字段数=%d, 值=%+v\n", t, t.NumField(), v)
}

func exampleTypeAndKind() {
	fmt.Println("2) 不同类型可以有相同的 Kind")
	for _, x := range []any{18, Years(18), User{}, &User{}} {
		t := reflect.TypeOf(x)
		fmt.Printf("Type=%v, Name=%q, Kind=%v\n", t, t.Name(), t.Kind())
	}
}

func exampleInterface(u User) {
	fmt.Println("3) 从反射值取回接口值")
	v := reflect.ValueOf(u)
	// Interface 保留动态类型，再用类型断言取回具体值。
	x := v.Interface()
	user, ok := x.(User)
	fmt.Printf("断言为 User 成功=%t, 姓名=%s\n", ok, user.Name)
}

func exampleStructFields(u User) {
	fmt.Println("4) 遍历字段，读取标签和值")
	v := reflect.ValueOf(u)
	for i := range v.NumField() {
		// Type.Field 返回字段的定义，Value.Field 返回这个实例里的字段值。
		field := v.Type().Field(i)
		fmt.Printf("%s (%s), json=%q, 值=%v\n", field.Name, field.Type, field.Tag.Get("json"), v.Field(i))
	}
}

func exampleSetValue(u User) {
	fmt.Println("5) 比较可寻址和可修改")
	// 传值拿到的是副本。传入指针并取 Elem，才能修改原对象的导出字段。
	copied := reflect.ValueOf(u).FieldByName("Age")
	p := reflect.ValueOf(&u)
	age := p.Elem().FieldByName("Age")
	fmt.Printf("副本的 Age: CanAddr=%t, CanSet=%t\n", copied.CanAddr(), copied.CanSet())
	fmt.Printf("解引用前后: %v -> %v\n", p.Kind(), p.Elem().Kind())
	fmt.Printf("变量的 Age: CanAddr=%t, CanSet=%t\n", age.CanAddr(), age.CanSet())
	if age.CanSet() && age.Kind() == reflect.Int {
		age.SetInt(19)
	}
	fmt.Printf("修改后: u.Age=%d, 副本的 Age=%v\n", u.Age, copied)
}

func exampleSafety() {
	fmt.Println("6) 缺失字段、未导出字段和空指针")
	record := struct{ secret string }{secret: "内部数据"}
	v := reflect.ValueOf(&record).Elem()
	// 缺失字段返回无效 Value，直接调用 Type 或 Interface 会 panic。
	fmt.Println("缺失字段 IsValid:", v.FieldByName("Missing").IsValid())
	field := v.FieldByName("secret")
	fmt.Printf("未导出字段: CanAddr=%t, CanSet=%t, CanInterface=%t\n",
		field.CanAddr(), field.CanSet(), field.CanInterface())

	// IsNil 只适用于可为 nil 的种类，如指针、切片和 map。
	var p *User
	ptr := reflect.ValueOf(p)
	fmt.Println("nil 接口 IsValid:", reflect.ValueOf(nil).IsValid())
	fmt.Printf("空指针: IsValid=%t, IsNil=%t, Elem().IsValid=%t\n",
		ptr.IsValid(), ptr.IsNil(), ptr.Elem().IsValid())
}

func exampleCallMethod(u User) {
	fmt.Println("7) 按名称调用方法")
	for _, name := range []string{"Greet", "Missing"} {
		method := reflect.ValueOf(u).MethodByName(name)
		if !method.IsValid() {
			fmt.Println("找不到方法:", name)
			continue
		}
		// 接收者已经绑定，Call 只需传入 prefix。参数不匹配会 panic。
		if method.Type() != reflect.TypeFor[func(string) string]() {
			fmt.Println("方法签名不匹配:", name)
			continue
		}
		results := method.Call([]reflect.Value{reflect.ValueOf("你好")})
		fmt.Println(name, "返回:", results[0].String())
	}
}

func exampleNewValue() {
	fmt.Println("8) 根据类型创建对象")
	t := reflect.TypeFor[User]()
	zero := reflect.Zero(t)
	p := reflect.New(t) // 等价于 new(User)，返回表示 *User 的反射值。
	p.Elem().FieldByName("Name").SetString("小林")
	fmt.Printf("Zero: 类型=%v, 可修改=%t, 值=%#v\n", zero.Type(), zero.CanSet(), zero)
	fmt.Printf("New: 类型=%v, 解引用后可修改=%t, 值=%+v\n", p.Type(), p.Elem().CanSet(), p)
}

func exampleSliceAndMap() {
	fmt.Println("9) 创建切片和 map")
	names := reflect.MakeSlice(reflect.TypeFor[[]string](), 0, 1)
	names = reflect.Append(names, reflect.ValueOf("小林"))
	ages := reflect.MakeMap(reflect.TypeFor[map[string]int]())
	ages.SetMapIndex(names.Index(0), reflect.ValueOf(18))
	iter := ages.MapRange()
	for iter.Next() {
		fmt.Printf("%s 的年龄是 %d\n", iter.Key().String(), iter.Value().Int())
	}

	// DeepEqual 区分 nil 切片和非 nil 的空切片，slices.Equal 只比较元素。
	var a []string
	b := []string{}
	fmt.Printf("nil 切片与空切片: DeepEqual=%t, slices.Equal=%t\n",
		reflect.DeepEqual(a, b), slices.Equal(a, b))
}

func exampleConvert() {
	fmt.Println("10) 直接赋值与显式转换")
	v := reflect.ValueOf(Years(18))
	target := reflect.TypeFor[int]()
	fmt.Printf("%v -> %v: AssignableTo=%t, ConvertibleTo=%t\n",
		v.Type(), target, v.Type().AssignableTo(target), v.Type().ConvertibleTo(target))
	// CanConvert 还会检查当前值是否满足转换条件，例如切片转数组时长度是否足够。
	if v.CanConvert(target) {
		n := v.Convert(target)
		fmt.Printf("转换后: 类型=%v, 值=%v\n", n.Type(), n)
	}
}

// validate 只检查顶层导出字段，每个字段最多一条规则。
// required 拒绝零值，min=N 限制有符号整数的最小值。
func validate(input any) error {
	v := reflect.ValueOf(input)
	if v.Kind() == reflect.Pointer {
		v = v.Elem()
	}
	if v.Kind() != reflect.Struct {
		return fmt.Errorf("需要结构体或指向结构体的非空指针")
	}
	for i := range v.NumField() {
		field := v.Type().Field(i)
		rule := field.Tag.Get("validate")
		if !field.IsExported() || rule == "" {
			continue
		}
		value := v.Field(i)
		switch {
		case rule == "required":
			if value.IsZero() {
				return fmt.Errorf("%s 不能为零值", field.Name)
			}
		case strings.HasPrefix(rule, "min="):
			minimum, err := strconv.ParseInt(strings.TrimPrefix(rule, "min="), 10, 64)
			if err != nil {
				return fmt.Errorf("%s 的最小值无效: %w", field.Name, err)
			}
			if !value.CanInt() {
				return fmt.Errorf("%s 的 min 规则只支持有符号整数", field.Name)
			}
			if value.Int() < minimum {
				return fmt.Errorf("%s 不能小于 %d", field.Name, minimum)
			}
		default:
			return fmt.Errorf("%s 的校验规则未知: %s", field.Name, rule)
		}
	}
	return nil
}

func exampleValidate() {
	fmt.Println("11) 用 validate 标签校验结构体")
	for _, u := range []User{{Age: 18}, {Name: "小林", Age: 17}, {Name: "小林", Age: 18}} {
		if err := validate(u); err != nil {
			fmt.Printf("%+v 校验失败: %v\n", u, err)
		} else {
			fmt.Printf("%+v 校验通过\n", u)
		}
	}
}

func main() {
	u := User{Name: "小林", Age: 18}
	exampleTypeAndValue(u)
	exampleTypeAndKind()
	exampleInterface(u)
	exampleStructFields(u)
	exampleSetValue(u)
	exampleSafety()
	exampleCallMethod(u)
	exampleNewValue()
	exampleSliceAndMap()
	exampleConvert()
	exampleValidate()
}
