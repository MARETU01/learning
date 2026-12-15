package main

import (
	"fmt"
	"time"
)

type Client struct {
	Timeout time.Duration
	Retries int
}

// 每个选项只修改一个配置项，未指定的字段沿用默认值。
type Option func(*Client)

func WithTimeout(d time.Duration) Option {
	return func(c *Client) { c.Timeout = d }
}

func WithRetries(n int) Option {
	return func(c *Client) { c.Retries = n }
}

func NewClient(opts ...Option) *Client {
	c := &Client{Timeout: 3 * time.Second, Retries: 1}
	for _, apply := range opts {
		apply(c)
	}
	return c
}

func main() {
	fmt.Printf("默认配置: %+v\n", NewClient())
	fmt.Printf("自定义配置: %+v\n", NewClient(WithRetries(2), WithTimeout(500*time.Millisecond)))
	fmt.Printf("按顺序应用，后面的值覆盖前面: %+v\n", NewClient(WithRetries(2), WithRetries(0)))
}
