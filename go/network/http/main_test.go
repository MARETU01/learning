package main

import (
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestUsers(t *testing.T) {
	h := handler()
	for _, tc := range []struct {
		method, path string
		status       int
	}{
		{"GET", "/users/alice", http.StatusOK},
		{"GET", "/users/", http.StatusNotFound},
		{"POST", "/users/alice", http.StatusMethodNotAllowed},
	} {
		t.Run(tc.method+" "+tc.path, func(t *testing.T) {
			// 直接调用处理器，ResponseRecorder 记录响应，无需监听端口。
			w := httptest.NewRecorder()
			h.ServeHTTP(w, httptest.NewRequest(tc.method, tc.path, nil))
			if w.Code != tc.status {
				t.Fatalf("状态码 %d，期望 %d", w.Code, tc.status)
			}
			if tc.status == http.StatusOK {
				var user map[string]string
				if err := json.Unmarshal(w.Body.Bytes(), &user); err != nil {
					t.Fatal(err)
				}
				if user["name"] != "alice" {
					t.Fatalf("用户名错误: %v", user)
				}
			}
		})
	}
}
