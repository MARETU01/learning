package main

import (
	"context"
	"testing"
	"testing/synctest"
	"time"
)

// synctest 在隔离的测试环境中推进虚拟时间，无需真的等一分钟。
func TestRequest(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		ctx, cancel := context.WithTimeout(context.Background(), time.Minute)
		defer cancel()
		if err := request(ctx, time.Second); err != nil {
			t.Fatal(err)
		}
		if err := request(ctx, time.Hour); err != context.DeadlineExceeded {
			t.Fatalf("期望超时，得到 %v", err)
		}

		parent, stop := context.WithCancel(context.Background())
		child, release := context.WithTimeout(parent, time.Minute)
		defer release()
		stop()
		if err := request(child, time.Hour); err != context.Canceled {
			t.Fatalf("期望取消，得到 %v", err)
		}
	})
}
