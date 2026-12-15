package main

import (
	"fmt"
	"log"
	"net"
	"time"
)

func run() error {
	server, err := net.ListenUDP("udp4", &net.UDPAddr{IP: net.IPv4(127, 0, 0, 1)})
	if err != nil {
		return err
	}
	defer server.Close()
	client, err := net.DialUDP("udp4", nil, server.LocalAddr().(*net.UDPAddr))
	if err != nil {
		return err
	}
	defer client.Close()
	end := time.Now().Add(3 * time.Second)
	if err := client.SetDeadline(end); err != nil {
		return err
	}
	if err := server.SetDeadline(end); err != nil {
		return err
	}

	// 每次 Write 发送一个数据报。接收缓冲区太小时，超出的部分会被丢弃。
	for _, msg := range []string{"第一条", "第二条"} {
		if _, err := client.Write([]byte(msg)); err != nil {
			return err
		}
	}
	var buf [128]byte
	for range 2 {
		n, peer, err := server.ReadFromUDP(buf[:])
		if err != nil {
			return err
		}
		fmt.Printf("收到来自 %v 的独立数据报: %s\n", peer, buf[:n])
		if _, err := server.WriteToUDP(buf[:n], peer); err != nil {
			return err
		}
		n, err = client.Read(buf[:])
		if err != nil {
			return err
		}
		fmt.Printf("客户端收到回声: %s\n", buf[:n])
	}
	return nil
}

func main() {
	if err := run(); err != nil {
		log.Fatal(err)
	}
}
