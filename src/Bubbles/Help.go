package ffi

import (
	"charm.land/bubbles/v2/help"
	"charm.land/bubbles/v2/key"
	tea "charm.land/bubbletea/v2"
)

type Help = help.Model

func NewImpl(width int32, showAll bool, shortSeparator, fullSeparator, ellipsis string) help.Model {
	h := help.New()
	h.SetWidth(int(width))
	h.ShowAll = showAll
	h.ShortSeparator = shortSeparator
	h.FullSeparator = fullSeparator
	h.Ellipsis = ellipsis
	return h
}

type Stepped struct {
	Model help.Model
	Cmd   tea.Cmd
}

func UpdateImpl(msg tea.Msg, h help.Model) Stepped {
	if msg == nil {
		return Stepped{Model: h}
	}
	next, cmd := h.Update(msg)
	return Stepped{Model: next, Cmd: cmd}
}

func ShortViewImpl(keys [][]string, helpKeys, descs []string, h help.Model) string {
	return h.ShortHelpView(bindings(keys, helpKeys, descs))
}

func FullViewImpl(keys [][][]string, helpKeys, descs [][]string, h help.Model) string {
	groups := make([][]key.Binding, len(keys))
	for i := range keys {
		groups[i] = bindings(keys[i], helpKeys[i], descs[i])
	}
	return h.FullHelpView(groups)
}

func bindings(keys [][]string, helpKeys, descs []string) []key.Binding {
	out := make([]key.Binding, len(keys))
	for i := range keys {
		out[i] = key.NewBinding(key.WithKeys(keys[i]...), key.WithHelp(helpKeys[i], descs[i]))
	}
	return out
}

func ShowAllImpl(h help.Model) bool { return h.ShowAll }

func SetShowAllImpl(showAll bool, h help.Model) help.Model {
	h.ShowAll = showAll
	return h
}

func WidthImpl(h help.Model) int32 { return int32(h.Width()) }

func SetWidthImpl(width int32, h help.Model) help.Model {
	h.SetWidth(int(width))
	return h
}
