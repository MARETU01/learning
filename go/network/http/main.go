package main

import (
	"encoding/json"
	"fmt"
	"log"
	"net/http"
	"net/http/httptest"
	"time"
)

func handler() http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("GET /users/{name}", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		if err := json.NewEncoder(w).Encode(map[string]string{"name": r.PathValue("name")}); err != nil {
			log.Println(err)
		}
	})
	return mux
}

func run() error {
	// httptest 在本机选择空闲端口，客户端仍会发起真实 HTTP 请求。
	server := httptest.NewServer(handler())
	defer server.Close()
	client := server.Client()
	client.Timeout = 3 * time.Second
	resp, err := client.Get(server.URL + "/users/alice")
	if err != nil {
		return err
	}
	defer resp.Body.Close()
	if resp.StatusCode != http.StatusOK {
		return fmt.Errorf("请求失败: %s", resp.Status)
	}
	var user struct{ Name string }
	if err := json.NewDecoder(resp.Body).Decode(&user); err != nil {
		return err
	}
	fmt.Println(resp.Status, "用户名:", user.Name)
	return nil
}

func main() {
	if err := run(); err != nil {
		log.Fatal(err)
	}
}
