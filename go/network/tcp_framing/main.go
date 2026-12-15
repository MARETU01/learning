package main

import (
	"encoding/binary"
	"fmt"
	"io"
	"log"
	"net"
	"time"
)

// 协议约定：4 字节大端长度 + 正文。长度按字节计算。
const maxSize = 64 << 10

func frame(msg string) ([]byte, error) {
	if len(msg) > maxSize {
		return nil, fmt.Errorf("正文过长: %d", len(msg))
	}
	buf := binary.BigEndian.AppendUint32(nil, uint32(len(msg)))
	return append(buf, msg...), nil
}

func readFrame(r io.Reader) (string, error) {
	var header [4]byte
	if _, err := io.ReadFull(r, header[:]); err != nil {
		return "", err
	}
	n := binary.BigEndian.Uint32(header[:])
	// 检查长度后再分配，避免错误的报头触发超大分配。
	if n > maxSize {
		return "", fmt.Errorf("长度超限: %d", n)
	}
	body := make([]byte, n)
	if _, err := io.ReadFull(r, body); err != nil {
		return "", err
	}
	return string(body), nil
}

func run() error {
	ln, err := net.ListenTCP("tcp4", &net.TCPAddr{IP: net.IPv4(127, 0, 0, 1)})
	if err != nil {
		return err
	}
	defer ln.Close()
	end := time.Now().Add(3 * time.Second)
	if err := ln.SetDeadline(end); err != nil {
		return err
	}
	client, err := net.DialTimeout("tcp4", ln.Addr().String(), time.Second)
	if err != nil {
		return err
	}
	defer client.Close()
	server, err := ln.Accept()
	if err != nil {
		return err
	}
	defer server.Close()
	if err := client.SetDeadline(end); err != nil {
		return err
	}
	if err := server.SetDeadline(end); err != nil {
		return err
	}

	first, err := frame("你好")
	if err != nil {
		return err
	}
	second, err := frame("Go")
	if err != nil {
		return err
	}
	// 故意把第一条的头拆开，再把剩余部分和第二条合并写入。
	// TCP 只提供字节流，接收方每次 Read 的边界与 Write 无关。
	for _, chunk := range [][]byte{first[:2], append(first[2:], second...)} {
		if _, err := client.Write(chunk); err != nil {
			return err
		}
	}
	for i := 1; i <= 2; i++ {
		msg, err := readFrame(server)
		if err != nil {
			return err
		}
		fmt.Printf("第 %d 帧: %q\n", i, msg)
	}
	return nil
}

func main() {
	if err := run(); err != nil {
		log.Fatal(err)
	}
}
