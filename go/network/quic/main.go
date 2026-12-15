package main

import (
	"context"
	"fmt"
	"io"
	"log"
	"time"

	"github.com/quic-go/quic-go"
)

// Close 只关闭当前流的发送方向。对端读到 EOF 后，仍可以在同一条流上回复。
func send(s *quic.Stream, msg string) error {
	if _, err := io.WriteString(s, msg); err != nil {
		return err
	}
	return s.Close()
}

func run() error {
	serverTLS, clientTLS, err := localTLS()
	if err != nil {
		return err
	}
	listener, err := quic.ListenAddr("127.0.0.1:0", serverTLS, nil)
	if err != nil {
		return err
	}
	defer listener.Close()
	end := time.Now().Add(5 * time.Second)
	ctx, cancel := context.WithDeadline(context.Background(), end)
	defer cancel()

	// quic-go 在后台处理握手。这里按客户端发送、服务端接收和回复的顺序演示。
	client, err := quic.DialAddr(ctx, listener.Addr().String(), clientTLS, nil)
	if err != nil {
		return err
	}
	defer client.CloseWithError(0, "结束")
	server, err := listener.Accept(ctx)
	if err != nil {
		return err
	}
	defer server.CloseWithError(0, "结束")

	for _, msg := range []string{"你好", "第二条流"} {
		out, err := client.OpenStreamSync(ctx)
		if err != nil {
			return err
		}
		if err := out.SetDeadline(end); err != nil {
			return err
		}
		// 写入数据后，对端才能感知这条新流。
		if err := send(out, msg); err != nil {
			return err
		}
		in, err := server.AcceptStream(ctx)
		if err != nil {
			return err
		}
		if err := in.SetDeadline(end); err != nil {
			return err
		}
		body, err := io.ReadAll(in)
		if err != nil {
			return err
		}
		if err := send(in, string(body)); err != nil {
			return err
		}
		reply, err := io.ReadAll(out)
		if err != nil {
			return err
		}
		if string(reply) != msg {
			return fmt.Errorf("回声不匹配: %q", reply)
		}
		fmt.Printf("同一条 QUIC 连接，流 ID=%d，回复=%s\n", out.StreamID(), reply)
	}
	return nil
}

func main() {
	if err := run(); err != nil {
		log.Fatal(err)
	}
}
