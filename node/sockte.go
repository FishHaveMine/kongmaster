package main

import (
    "fmt"
    "net/http"
    "github.com/gorilla/websocket"
)

var upgrader = websocket.Upgrader{
    ReadBufferSize:  1024,
    WriteBufferSize: 1024,
    CheckOrigin: func(r *http.Request) bool {
        // 允许跨域访问
        return true
    },
}

func main() {
    http.HandleFunc("/", handler)
    fmt.Println("Listening on localhost:8888")
    err := http.ListenAndServe(":8888", nil)
    if err != nil {
        fmt.Println("Error listening:", err.Error())
    }
}

func handler(w http.ResponseWriter, r *http.Request) {
    // 升级HTTP连接为WebSocket连接
    conn, err := upgrader.Upgrade(w, r, nil)
    if err != nil {
        fmt.Println("Error upgrading:", err.Error())
        return
    }

    for {
        // 读取客户端发送的消息
        messageType, p, err := conn.ReadMessage()
        if err != nil {
            fmt.Println("Error reading:", err.Error())
            return
        }

        // 处理客户端发送的消息
        message := string(p) + " (processed)"

        // 发送处理后的消息给客户端
        err = conn.WriteMessage(messageType, []byte(message))
        if err != nil {
            fmt.Println("Error sending:", err.Error())
            return
        }
    }
}