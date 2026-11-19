// Command stewards-fixture is a deliberately tiny Go program: it exists so the
// fixture repository has a manifest, a test command and something to build.
package main

import "fmt"

// Greeting is the one behaviour the fixture's test covers.
func Greeting() string {
	return "hello from the stewards fixture"
}

func main() {
	fmt.Println(Greeting())
}
