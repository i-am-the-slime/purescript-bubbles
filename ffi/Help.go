package bubbles

import (
	"github.com/charmbracelet/bubbles/v2/help"
	"github.com/charmbracelet/bubbles/v2/key"
	tea "github.com/charmbracelet/bubbletea/v2"
	. "github.com/purescript-native/go-runtime"
)

// pursBindingToKeyBinding converts a PS-side `Bubbletea.Key.Binding` (a
// newtype around `{ runes, texts, help, disabled }`) into bubbles' own
// `key.Binding`. Only `texts` are forwarded as triggers — special Rune
// codepoints (esc, arrows…) aren't named keys here, but help.View only
// renders the `help.key` label anyway.
func pursBindingToKeyBinding(b_ Any) key.Binding {
	b := b_.(Dict)
	var keys []string
	if v, ok := b["texts"].([]Any); ok {
		for _, t := range v {
			keys = append(keys, t.(string))
		}
	}
	opts := []key.BindingOpt{key.WithKeys(keys...)}
	if h, ok := b["help"].(Dict); ok {
		if h["value0"] != nil {
			hh := h["value0"].(Dict)
			opts = append(opts, key.WithHelp(hh["key"].(string), hh["desc"].(string)))
		}
	}
	kb := key.NewBinding(opts...)
	if d, ok := b["disabled"].(bool); ok && d {
		kb.SetEnabled(false)
	}
	return kb
}

func toBindingArray(arr_ Any) []key.Binding {
	arr := arr_.([]Any)
	out := make([]key.Binding, len(arr))
	for i, b := range arr {
		out[i] = pursBindingToKeyBinding(b)
	}
	return out
}

func init() {
	exports := Foreign("Bubbles.Help")

	exports["newImpl"] = func(opts_ Any) Any {
		opts := opts_.(Dict)
		h := help.New()
		if v := opts["width"]; v != nil {
			h.Width = v.(int)
		}
		if v := opts["showAll"]; v != nil {
			h.ShowAll = v.(bool)
		}
		if v := opts["shortSeparator"]; v != nil {
			h.ShortSeparator = v.(string)
		}
		if v := opts["fullSeparator"]; v != nil {
			h.FullSeparator = v.(string)
		}
		if v := opts["ellipsis"]; v != nil {
			h.Ellipsis = v.(string)
		}
		return h
	}

	exports["updateImpl"] = func(_msg, h_ Any) Any {
		return Dict{"Tuple": true, "value0": h_, "value1": tea.Cmd(nil)}
	}

	exports["handleSystemImpl"] = func(_sys, h_ Any) Any {
		return Dict{"Tuple": true, "value0": h_, "value1": tea.Cmd(nil)}
	}

	exports["shortHelpViewImpl"] = func(bindings_, h_ Any) Any {
		h := h_.(help.Model)
		return h.ShortHelpView(toBindingArray(bindings_))
	}

	exports["fullHelpViewImpl"] = func(groups_, h_ Any) Any {
		h := h_.(help.Model)
		raw := groups_.([]Any)
		groups := make([][]key.Binding, len(raw))
		for i, g := range raw {
			groups[i] = toBindingArray(g)
		}
		return h.FullHelpView(groups)
	}

	exports["width"] = func(h_ Any) Any { return h_.(help.Model).Width }
	exports["showAll"] = func(h_ Any) Any { return h_.(help.Model).ShowAll }

	exports["setWidthImpl"] = func(w_, h_ Any) Any {
		h := h_.(help.Model)
		h.Width = w_.(int)
		return h
	}

	exports["setShowAllImpl"] = func(b_, h_ Any) Any {
		h := h_.(help.Model)
		h.ShowAll = b_.(bool)
		return h
	}
}
