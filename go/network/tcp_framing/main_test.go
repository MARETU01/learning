package main

import (
	"bytes"
	"encoding/binary"
	"errors"
	"io"
	"testing"
	"testing/iotest"
)

func TestReadFrames(t *testing.T) {
	var stream bytes.Buffer
	messages := []string{"中文", "", "Go"}
	for _, msg := range messages {
		b, err := frame(msg)
		if err != nil {
			t.Fatal(err)
		}
		stream.Write(b)
	}
	// 强制每次 Read 只返回一个字节，避免依赖操作系统实际如何拆包。
	r := iotest.OneByteReader(&stream)
	for _, want := range messages {
		got, err := readFrame(r)
		if err != nil || got != want {
			t.Fatalf("得到 %q, %v，期望 %q", got, err, want)
		}
	}
	if _, err := readFrame(r); !errors.Is(err, io.EOF) {
		t.Fatal("应到达流末尾", err)
	}
}

func TestInvalidFrame(t *testing.T) {
	for _, b := range [][]byte{{0, 0}, {0, 0, 0, 2, 'a'}} {
		if _, err := readFrame(bytes.NewReader(b)); !errors.Is(err, io.ErrUnexpectedEOF) {
			t.Fatal("应报告截断", err)
		}
	}
	header := binary.BigEndian.AppendUint32(nil, maxSize+1)
	if _, err := readFrame(bytes.NewReader(header)); err == nil || errors.Is(err, io.EOF) {
		t.Fatal("应在读取正文前拒绝超长帧")
	}
}
