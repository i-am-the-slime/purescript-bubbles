package ffi

import (
	"os"
	"path/filepath"
)

func TempDir(files []string) string {
	dir, err := os.MkdirTemp("", "bubbles-filepicker-*")
	if err != nil {
		panic(err)
	}
	for _, name := range files {
		path := filepath.Join(dir, name)
		if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
			panic(err)
		}
		if err := os.WriteFile(path, []byte(name), 0o644); err != nil {
			panic(err)
		}
	}
	return dir
}
