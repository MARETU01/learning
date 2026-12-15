package main

import (
	"fmt"
	"reflect"
)

type User struct {
	Name string `json:"name"`
	Age  int    `json:"age"`
}

func main() {
	u := User{Name: "小林", Age: 18}
	fmt.Println("1) 遍历字段，读取标签和值")
	v := reflect.ValueOf(u)
	for i := range v.NumField() {
		field := v.Type().Field(i)
		fmt.Printf("%s (%s), json=%q, 值=%v\n", field.Name, field.Type, field.Tag.Get("json"), v.Field(i))
	}

	// 传值拿到的是副本。传入指针并取 Elem，才能修改原对象的导出字段。
	fmt.Println("2) 副本中的 Age 可修改吗？", v.FieldByName("Age").CanSet())
	age := reflect.ValueOf(&u).Elem().FieldByName("Age")
	if age.CanSet() && age.Kind() == reflect.Int {
		age.SetInt(19)
	}
	fmt.Printf("修改后: %+v\n", u)
}
