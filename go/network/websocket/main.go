package main

import (
	"context"
	"fmt"
	"log"
	"net/http"
	"net/http/httptest"
	"time"

	"github.com/coder/websocket"
)

func echo(w http.ResponseWriter, r *http.Request) {
	// 先完成 HTTP 升级，再通过同一个连接读写消息。
	conn, err := websocket.Accept(w, r, nil)
	if err != nil {
		log.Println(err)
		return
	}
	defer conn.CloseNow()
	ctx, cancel := context.WithTimeout(r.Context(), 5*time.Second)
	defer cancel()
	for {
		kind, data, err := conn.Read(ctx)
		if err != nil {
			if websocket.CloseStatus(err) != websocket.StatusNormalClosure {
				log.Println(err)
			}
			return
		}
		if err := conn.Write(ctx, kind, data); err != nil {
			log.Println(err)
			return
		}
	}
}

func run() error {
	server := httptest.NewServer(http.HandlerFunc(echo))
	defer server.Close()
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	conn, _, err := websocket.Dial(ctx, server.URL, nil)
	if err != nil {
		return err
	}
	defer conn.CloseNow()
	for _, msg := range []string{"你好", "同一条连接上的第二条消息"} {
		if err := conn.Write(ctx, websocket.MessageText, []byte(msg)); err != nil {
			return err
		}
		kind, data, err := conn.Read(ctx)
		if err != nil {
			return err
		}
		if kind != websocket.MessageText || string(data) != msg {
			return fmt.Errorf("回声不匹配: %q", data)
		}
		fmt.Println("收到回声:", string(data))
	}
	return conn.Close(websocket.StatusNormalClosure, "演示结束")
}

func main() {
	if err := run(); err != nil {
		log.Fatal(err)
	}
}
