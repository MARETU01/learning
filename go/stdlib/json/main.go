package main

import (
	"encoding/json"
	"fmt"
	"log"
	"strings"
)

type User struct {
	Name     string `json:"name"`
	Nickname string `json:"nickname,omitempty"`
	Password string `json:"-"`
}

func main() {
	// omitempty 忽略空昵称，- 让密码字段不参与编码和解码。
	data, err := json.Marshal(User{Name: "小明", Password: "示例"})
	if err != nil {
		log.Fatal(err)
	}
	fmt.Println("编码:", string(data))
	var user User
	if err := json.Unmarshal(data, &user); err != nil {
		log.Fatal(err)
	}
	fmt.Printf("解码: %+v\n", user)

	// 需要严格检查输入字段时，使用 Decoder 拒绝拼写错误。
	dec := json.NewDecoder(strings.NewReader(`{"nmae":"小明"}`))
	dec.DisallowUnknownFields()
	fmt.Println("未知字段:", dec.Decode(&user))
}
