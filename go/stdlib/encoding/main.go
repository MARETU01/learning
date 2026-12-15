package main

import (
	"encoding/base64"
	"encoding/binary"
	"encoding/hex"
	"fmt"
	"log"
)

func main() {
	// 同一个整数在不同字节序下，对应的字节排列不同。
	var data [4]byte
	binary.BigEndian.PutUint32(data[:], 0x01020304)
	fmt.Println("大端字节的十六进制:", hex.EncodeToString(data[:]))
	fmt.Printf("按小端读取: 0x%08x\n", binary.LittleEndian.Uint32(data[:]))

	// Base64 把字节表示成文本，任何人都能解码。
	text := base64.StdEncoding.EncodeToString(data[:])
	raw, err := base64.StdEncoding.DecodeString(text)
	if err != nil {
		log.Fatal(err)
	}
	fmt.Printf("Base64=%s，按大端还原=0x%08x\n", text, binary.BigEndian.Uint32(raw))
}
