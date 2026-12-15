package main

import (
	"fmt"
	"log"
	"time"
)

func main() {
	// 参考时间布局决定解析方式。RFC3339 中包含时区偏移。
	t, err := time.Parse(time.RFC3339, "2026-01-01T08:00:00+08:00")
	if err != nil {
		log.Fatal(err)
	}
	fmt.Println("当地时间:", t.Format("2006-01-02 15:04:05 -0700"))
	fmt.Println("同一时刻的 UTC:", t.UTC().Format(time.RFC3339))
	fmt.Println("90 分钟后:", t.Add(90*time.Minute).Format(time.RFC3339))

	timer := time.NewTimer(100 * time.Millisecond)
	defer timer.Stop()
	ticker := time.NewTicker(30 * time.Millisecond)
	defer ticker.Stop()
	start := time.Now()
	for {
		select {
		case <-ticker.C:
			fmt.Println("周期触发:", time.Since(start).Round(time.Millisecond))
		case <-timer.C:
			fmt.Println("一次性计时结束")
			return
		}
	}
}
