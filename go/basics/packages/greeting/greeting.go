// Package greeting 生成问候语。它只依赖标准库，供其他包调用。
package greeting

import "strings"

// Hello 返回问候语，空白姓名按访客处理。
func Hello(name string) string {
	return "你好，" + normalize(name) + "！"
}

func normalize(name string) string {
	name = strings.TrimSpace(name)
	if name == "" {
		return "访客"
	}
	return name
}
