package main

import (
    "fmt"
    "log"
    "net"
		"strconv"
)

func main() {
    // 建立TCP连接
    conn, err := net.Dial("tcp", "localhost:8080")
    if err != nil {
        log.Fatal(err)
    }
		var i int
		for {
				if i > 10 {
						break
				}
				i++

				// 发送固定长度的数据
				message := "Hello, Server!" + strconv.Itoa(i)
				fmt.Println(message)
				fixedLength := 21 // 假设要发送的数据固定长度为20字节

				// 如果消息长度小于固定长度，则使用空字符填充
				if len(message) < fixedLength {
						padding := make([]byte, fixedLength-len(message))
						message += string(padding)
				}

				_, err = conn.Write([]byte(message))
				if err != nil {
						log.Fatal(err)
				}
		}

    fmt.Println("Data sent successfully!")
}