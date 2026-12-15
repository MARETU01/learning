package main

import (
	"context"
	"fmt"
	"log"
	"net"
	"time"

	"google.golang.org/grpc"
	"google.golang.org/grpc/credentials/insecure"
	"google.golang.org/grpc/health"
	pb "google.golang.org/grpc/health/grpc_health_v1"
)

func run() error {
	// 使用 gRPC 已生成的健康检查协议，运行示例无需安装 protoc。
	ln, err := net.Listen("tcp4", "127.0.0.1:0")
	if err != nil {
		return err
	}
	defer ln.Close()
	server := grpc.NewServer()
	defer server.Stop()
	status := health.NewServer()
	pb.RegisterHealthServer(server, status)
	go func() {
		if err := server.Serve(ln); err != nil {
			log.Println(err)
		}
	}()

	// 仅在回环地址演示明文连接。通过客户端代理发起真实的 unary RPC。
	conn, err := grpc.NewClient("passthrough:///"+ln.Addr().String(), grpc.WithTransportCredentials(insecure.NewCredentials()))
	if err != nil {
		return err
	}
	defer conn.Close()
	client := pb.NewHealthClient(conn)
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	req := &pb.HealthCheckRequest{Service: "orders"}
	for _, state := range []pb.HealthCheckResponse_ServingStatus{pb.HealthCheckResponse_SERVING, pb.HealthCheckResponse_NOT_SERVING} {
		status.SetServingStatus(req.Service, state)
		reply, err := client.Check(ctx, req)
		if err != nil {
			return err
		}
		fmt.Printf("查询 %s，响应 %s\n", req.Service, reply.Status)
		if reply.Status != state {
			return fmt.Errorf("期望状态 %s", state)
		}
	}
	return nil
}

func main() {
	if err := run(); err != nil {
		log.Fatal(err)
	}
}
