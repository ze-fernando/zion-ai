package main

import (
	"bufio"
	"fmt"
	"os"
)

func main() {
	fmt.Print("Qual seu nome? ")
	reader := bufio.NewReader(os.Stdin)
	name, err := reader.ReadString('\n')
	if err != nil {
		return
	}
	fmt.Println(name)
}
