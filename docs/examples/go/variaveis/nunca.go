package main

import (
	"bufio"
	"fmt"
	"os"
)

func main() {
	fmt.Print("Qual seu nome? ")
	var reader *bufio.Reader = bufio.NewReader(os.Stdin)
	var name string
	var err error
	name, err = reader.ReadString('\n')
	if err != nil {
		return
	}
	fmt.Println(name)
}
