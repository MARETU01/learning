package main

import "fmt"

// 单线程演示锁交接，省略原子操作、自旋、信号量和模式切换条件。
// 普通模式中，被唤醒的等待者还要竞争锁。饥饿模式下，所有权直接交给队首。
type lock struct {
	owner   string
	waiters []string
}

func (m *lock) unlock(handoff bool) {
	next := m.waiters[0] // 模拟场景中始终有等待者
	m.waiters = m.waiters[1:]
	if handoff {
		m.owner = next
		fmt.Println("直接交给", next)
	} else {
		m.owner = ""
		fmt.Println("唤醒", next, "等待调度")
	}
}

func main() {
	for _, handoff := range []bool{false, true} {
		m := lock{owner: "A", waiters: []string{"B", "C"}}
		fmt.Printf("A 释放锁，直接交接=%t\n", handoff)
		m.unlock(handoff)
		// 假设新来的 D 正在 CPU 上运行，B 还未恢复执行。
		if m.owner == "" {
			m.owner = "D"
		}
		fmt.Println("D 尝试抢锁后，当前持有者:", m.owner)
	}
}
