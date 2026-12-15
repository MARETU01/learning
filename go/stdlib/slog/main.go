package main

import (
	"log/slog"
	"os"
)

func main() {
	// 使用同一个 LevelVar 在运行中改变日志级别。
	var level slog.LevelVar
	handler := slog.NewJSONHandler(os.Stdout, &slog.HandlerOptions{Level: &level})
	logger := slog.New(handler).With("request_id", "req-42")
	logger.Debug("默认级别为 INFO，这条不会输出")
	logger.Info("收到请求", slog.Group("http", "method", "GET", "path", "/users"))
	level.Set(slog.LevelDebug)
	logger.Debug("开始查询", "user_id", 42)
	logger.Warn("缓存未命中", "elapsed_ms", 12)
}
