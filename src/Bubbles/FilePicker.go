package ffi

import (
	"strings"

	"charm.land/bubbles/v2/filepicker"
	tea "charm.land/bubbletea/v2"
)

type FilePicker = filepicker.Model

func NewImpl(currentDirectory string, allowedTypes []string, fileAllowed, dirAllowed, showHidden, showPermissions, showSize bool, height int32, cursor string) filepicker.Model {
	p := filepicker.New()
	p.CurrentDirectory = currentDirectory
	p.AllowedTypes = allowedTypes
	p.FileAllowed = fileAllowed
	p.DirAllowed = dirAllowed
	p.ShowHidden = showHidden
	p.ShowPermissions = showPermissions
	p.ShowSize = showSize
	p.Cursor = cursor
	if height > 0 {
		p.AutoHeight = false
		p.SetHeight(int(height))
	}
	return p
}

func InitImpl(p filepicker.Model) tea.Cmd { return p.Init() }

type Stepped struct {
	Model filepicker.Model
	Cmd   tea.Cmd
}

func UpdateImpl(msg tea.Msg, p filepicker.Model) Stepped {
	if msg == nil {
		return Stepped{Model: p}
	}
	next, cmd := p.Update(msg)
	return Stepped{Model: next, Cmd: cmd}
}

func ViewImpl(p filepicker.Model) string { return p.View() }

func DidSelectFileImpl[R any](nothing R, just func(string) R, msg tea.Msg, p filepicker.Model) R {
	if msg == nil {
		return nothing
	}
	if ok, path := p.DidSelectFile(msg); ok {
		return just(path)
	}
	return nothing
}

func DidSelectDisabledFileImpl[R any](nothing R, just func(string) R, msg tea.Msg, p filepicker.Model) R {
	if msg == nil {
		return nothing
	}
	if ok, path := p.DidSelectDisabledFile(msg); ok {
		return just(path)
	}
	return nothing
}

func PathImpl[R any](nothing R, just func(string) R, p filepicker.Model) R {
	if p.Path == "" || !allowed(p.AllowedTypes, p.Path) {
		return nothing
	}
	return just(p.Path)
}

func allowed(types []string, path string) bool {
	if len(types) == 0 {
		return true
	}
	for _, ext := range types {
		if strings.HasSuffix(path, ext) {
			return true
		}
	}
	return false
}

func CurrentDirectoryImpl(p filepicker.Model) string { return p.CurrentDirectory }
func HighlightedPathImpl(p filepicker.Model) string  { return p.HighlightedPath() }
func HeightImpl(p filepicker.Model) int32            { return int32(p.Height()) }

func SetHeightImpl(height int32, p filepicker.Model) filepicker.Model {
	p.AutoHeight = false
	p.SetHeight(int(height))
	return p
}
