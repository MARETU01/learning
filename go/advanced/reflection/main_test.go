package main

import (
	"reflect"
	"strings"
	"testing"
)

func TestValidate(t *testing.T) {
	tests := []struct {
		name    string
		input   any
		wantErr string
	}{
		{"等于下限", User{Name: "小林", Age: 18}, ""},
		{"结构体指针", &User{Name: "小林", Age: 19}, ""},
		{"缺少姓名", User{Age: 18}, "Name 不能为零值"},
		{"低于下限", User{Name: "小林", Age: 17}, "Age 不能小于 18"},
		{"空接口", nil, "需要结构体"},
		{"空指针", (*User)(nil), "需要结构体"},
		{"非结构体", 18, "需要结构体"},
		{"忽略无标签和未导出字段", struct {
			Name   string
			secret string `validate:"required"`
		}{}, ""},
		{"自定义整数类型", struct {
			Age Years `validate:"min=21"`
		}{20}, "Age 不能小于 21"},
		{"错误的字段类型", struct {
			Name string `validate:"min=1"`
		}{}, "只支持有符号整数"},
		{"无效下限", struct {
			Age int `validate:"min=abc"`
		}{}, "最小值无效"},
		{"未知规则", struct {
			Age int `validate:"max=100"`
		}{}, "校验规则未知"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			err := validate(tt.input)
			if tt.wantErr == "" {
				if err != nil {
					t.Fatal(err)
				}
				return
			}
			if err == nil || !strings.Contains(err.Error(), tt.wantErr) {
				t.Fatalf("期望错误包含 %q，得到 %v", tt.wantErr, err)
			}
		})
	}
}

var ageResult int

// 三组都反复读取同一个字段，反射值和缓存索引的准备工作不计入循环。
func BenchmarkReadAge(b *testing.B) {
	u := User{Name: "小林", Age: 18}
	v := reflect.ValueOf(u)
	field, ok := v.Type().FieldByName("Age")
	if !ok {
		b.Fatal("找不到 Age 字段")
	}
	b.Run("Direct", func(b *testing.B) {
		for b.Loop() {
			ageResult = u.Age
		}
	})
	b.Run("FieldByName", func(b *testing.B) {
		for b.Loop() {
			ageResult = int(v.FieldByName("Age").Int())
		}
	})
	b.Run("CachedIndex", func(b *testing.B) {
		for b.Loop() {
			ageResult = int(v.FieldByIndex(field.Index).Int())
		}
	})
}
