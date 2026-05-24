package bubbles

import (
	"github.com/charmbracelet/bubbles/v2/textinput"
	tea "github.com/charmbracelet/bubbletea/v2"
	bt "github.com/i-am-the-slime/purescript-bubbletea/ffi"
	. "github.com/purescript-native/go-runtime"
)

func init() {
	exports := Foreign("Bubbles.TextInput")

	exports["newImpl"] = func(opts_ Any) Any {
		opts := opts_.(Dict)
		t := textinput.New()
		if v := opts["placeholder"]; v != nil {
			t.Placeholder = v.(string)
		}
		if v := opts["prompt"]; v != nil {
			t.Prompt = v.(string)
		}
		if v := opts["charLimit"]; v != nil {
			t.CharLimit = v.(int)
		}
		if v := opts["width"]; v != nil {
			t.SetWidth(v.(int))
		}
		if v := opts["showSuggestions"]; v != nil {
			t.ShowSuggestions = v.(bool)
		}
		if v := opts["suggestions"]; v != nil {
			raw := v.([]Any)
			out := make([]string, len(raw))
			for i, s := range raw {
				out[i] = s.(string)
			}
			t.SetSuggestions(out)
		}
		if v := opts["autofocus"]; v != nil && v.(bool) {
			t.Focus()
		}
		return t
	}

	exports["updateImpl"] = func(msg_, t_ Any) Any {
		t := t_.(textinput.Model)
		newT, cmd := t.Update(msg_.(tea.Msg))
		return Dict{"Tuple": true, "value0": newT, "value1": wrap(cmd)}
	}

	exports["handleSystemImpl"] = func(sys_, t_ Any) Any {
		t := t_.(textinput.Model)
		raw := bt.SysMsgRaw(sys_)
		if raw == nil {
			return Dict{"Tuple": true, "value0": t, "value1": tea.Cmd(nil)}
		}
		newT, cmd := t.Update(raw)
		return Dict{"Tuple": true, "value0": newT, "value1": wrap(cmd)}
	}

	exports["view"] = func(t_ Any) Any {
		return t_.(textinput.Model).View()
	}

	exports["value"] = func(t_ Any) Any {
		return t_.(textinput.Model).Value()
	}

	exports["focused"] = func(t_ Any) Any {
		return t_.(textinput.Model).Focused()
	}

	exports["position"] = func(t_ Any) Any {
		return t_.(textinput.Model).Position()
	}

	exports["currentSuggestion"] = func(t_ Any) Any {
		t := t_.(textinput.Model)
		return t.CurrentSuggestion()
	}

	exports["availableSuggestions"] = func(t_ Any) Any {
		t := t_.(textinput.Model)
		sugs := t.AvailableSuggestions()
		out := make([]Any, len(sugs))
		for i, s := range sugs {
			out[i] = s
		}
		return out
	}

	exports["focusImpl"] = func(t_ Any) Any {
		t := t_.(textinput.Model)
		cmd := t.Focus()
		return Dict{"Tuple": true, "value0": t, "value1": wrap(cmd)}
	}

	exports["blurImpl"] = func(t_ Any) Any {
		t := t_.(textinput.Model)
		t.Blur()
		return t
	}

	exports["resetImpl"] = func(t_ Any) Any {
		t := t_.(textinput.Model)
		t.Reset()
		return t
	}

	exports["setValueImpl"] = func(s_, t_ Any) Any {
		t := t_.(textinput.Model)
		t.SetValue(s_.(string))
		return t
	}

	exports["setWidthImpl"] = func(w_, t_ Any) Any {
		t := t_.(textinput.Model)
		t.SetWidth(w_.(int))
		return t
	}

	exports["setCursorImpl"] = func(p_, t_ Any) Any {
		t := t_.(textinput.Model)
		t.SetCursor(p_.(int))
		return t
	}

	exports["cursorStartImpl"] = func(t_ Any) Any {
		t := t_.(textinput.Model)
		t.CursorStart()
		return t
	}

	exports["cursorEndImpl"] = func(t_ Any) Any {
		t := t_.(textinput.Model)
		t.CursorEnd()
		return t
	}

	exports["setSuggestionsImpl"] = func(s_, t_ Any) Any {
		raw := s_.([]Any)
		out := make([]string, len(raw))
		for i, s := range raw {
			out[i] = s.(string)
		}
		t := t_.(textinput.Model)
		t.SetSuggestions(out)
		return t
	}

	exports["blink"] = wrap(tea.Cmd(textinput.Blink))
}
