---
name: cx
description: Write, run and fix programs in the CX language, and run CX agents. Use when the user asks for CX code, a .cx file, cxos tasks or cx-agent.
---

# CX

Write CX programs, not Go, and run them with the cxos tool `task_run`
(pass the CX source text in `source`). Compile errors come back in stderr:
read them, fix the program and run it again.

## CX in brief

CX looks like Go with these differences:

- Integer literals are i32. Other types need a suffix: `7L` is i64, `1.5D`
  is f64, `1.5` is f32, `3U` is ui32.
- The types are i8 to i64, ui8 to ui64, f32, f64, bool and str.
- Print with `printf("%d %s %v\n", ...)`, with no width or precision (`%4d`
  prints a literal d). `sprintf` returns a str. There is no fmt package.
- A function names its results, and assigning them returns them. There is
  no `return value`:
  `func add(a i32, b i32) (sum i32) { sum = a + b }`
- `str + str` is refused. Use `string.Concatenation(a, b)` with
  `import "sys/string"`.
- Built-in packages are imported with a `sys/` path: `sys/string`, `sys/os`,
  `sys/time`. Some are off unless enabled (`enable` of task_run, such as
  `clock` or `random`), see the error text.
- Slices: `var list []i32`, `list = append(list, 10)`, `len(list)`.
  Arrays: `var words [3]str`.
- Structs, `for i := 0; i < 3; i++ { }`, `for true { }`, if and else, and
  `:=` work as in Go.

A program that runs:

```cx
package main

import "sys/string"

type Point struct {
	x i32
	y i32
}

func add(a i32, b i32) (sum i32) {
	sum = a + b
}

func pointSum(p Point) (total i32) {
	total = p.x + p.y
}

func main() {
	var count i32 = 3
	name := "cx"
	printf("hello %s %d\n", name, count)
	for i := 0; i < 3; i++ {
		if i == 1 {
			printf("one\n")
		} else {
			printf("i=%d\n", i)
		}
	}
	var list []i32
	list = append(list, 10)
	list = append(list, 20)
	printf("len %d first %d\n", len(list), list[0])
	var p Point
	p.x = 2
	p.y = 5
	printf("add %d point %d\n", add(4, 5), pointSum(p))
	var f f64 = 1.5D
	var big i64 = 7L
	printf("f %v big %v\n", f, big)
	text := sprintf("%d-%d", 1, 2)
	printf("%s\n", string.Concatenation(text, "!"))
	var words [3]str
	words[0] = "a"
	printf("array %s len %d\n", words[0], len(words))
}
```

## CX agents

The `cx-agent-server` tools run CX agents (cx-agent by default) in
sandboxes of an agent server. Create a sandbox with `sandbox_create`, give
the agent a task with `run_start`, and continue with `run_send`. The agent
writes files under /spiffs and runs CX with its own `run_cx` tool. It does
not know CX syntax on its own, so put the rules of "CX in brief" into the
task message. Read its files with `file_read` and its changes with
`run_diff`. `backend_list` names the model backends.
