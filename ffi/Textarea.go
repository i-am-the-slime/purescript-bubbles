package bubbles

import (
	"github.com/charmbracelet/bubbles/v2/textarea"
	tea "github.com/charmbracelet/bubbletea/v2"
	bt "github.com/i-am-the-slime/purescript-bubbletea/ffi"
	. "github.com/purescript-native/go-runtime"
)

func init() {
	exports := Foreign("Bubbles.Textarea")

	exports["newImpl"] = func(opts_ Any) Any {
		opts := opts_.(Dict)
		t := textarea.New()
		if v := opts["placeholder"]; v != nil {
			t.Placeholder = v.(string)
		}
		if v := opts["prompt"]; v != nil {
			t.Prompt = v.(string)
		}
		if v := opts["charLimit"]; v != nil {
			t.CharLimit = v.(int)
		}
		if v := opts["maxHeight"]; v != nil {
			t.MaxHeight = v.(int)
		}
		if v := opts["maxWidth"]; v != nil {
			t.MaxWidth = v.(int)
		}
		if v := opts["showLineNumbers"]; v != nil {
			t.ShowLineNumbers = v.(bool)
		}
		if v := opts["virtualCursor"]; v != nil {
			t.VirtualCursor = v.(bool)
		}
		if v := opts["width"]; v != nil {
			t.SetWidth(v.(int))
		}
		if v := opts["height"]; v != nil {
			t.SetHeight(v.(int))
		}
		if v := opts["autofocus"]; v != nil && v.(bool) {
			t.Focus()
		}
		return t
	}

	exports["updateImpl"] = func(msg_, t_ Any) Any {
		t := t_.(textarea.Model)
		newT, cmd := t.Update(msg_.(tea.Msg))
		return Dict{"Tuple": true, "value0": newT, "value1": wrap(cmd)}
	}

	exports["handleSystemImpl"] = func(sys_, t_ Any) Any {
		t := t_.(textarea.Model)
		raw := bt.SysMsgRaw(sys_)
		if raw == nil {
			return Dict{"Tuple": true, "value0": t, "value1": tea.Cmd(nil)}
		}
		newT, cmd := t.Update(raw)
		return Dict{"Tuple": true, "value0": newT, "value1": wrap(cmd)}
	}

	exports["view"] = func(t_ Any) Any { return t_.(textarea.Model).View() }
	exports["value"] = func(t_ Any) Any { return t_.(textarea.Model).Value() }
	exports["focused"] = func(t_ Any) Any { return t_.(textarea.Model).Focused() }
	exports["length"] = func(t_ Any) Any { t := t_.(textarea.Model); return t.Length() }
	exports["lineCount"] = func(t_ Any) Any { t := t_.(textarea.Model); return t.LineCount() }
	exports["line"] = func(t_ Any) Any { return t_.(textarea.Model).Line() }
	exports["width"] = func(t_ Any) Any { return t_.(textarea.Model).Width() }
	exports["height"] = func(t_ Any) Any { return t_.(textarea.Model).Height() }

	exports["focusImpl"] = func(t_ Any) Any {
		t := t_.(textarea.Model)
		cmd := t.Focus()
		return Dict{"Tuple": true, "value0": t, "value1": wrap(cmd)}
	}

	exports["blurImpl"] = func(t_ Any) Any {
		t := t_.(textarea.Model)
		t.Blur()
		return t
	}

	exports["resetImpl"] = func(t_ Any) Any {
		t := t_.(textarea.Model)
		t.Reset()
		return t
	}

	exports["setValueImpl"] = func(s_, t_ Any) Any {
		t := t_.(textarea.Model)
		t.SetValue(s_.(string))
		return t
	}

	exports["setWidthImpl"] = func(w_, t_ Any) Any {
		t := t_.(textarea.Model)
		t.SetWidth(w_.(int))
		return t
	}

	exports["setHeightImpl"] = func(h_, t_ Any) Any {
		t := t_.(textarea.Model)
		t.SetHeight(h_.(int))
		return t
	}

	exports["setCursorColumnImpl"] = func(c_, t_ Any) Any {
		t := t_.(textarea.Model)
		t.SetCursorColumn(c_.(int))
		return t
	}

	exports["cursorStartImpl"] = func(t_ Any) Any {
		t := t_.(textarea.Model)
		t.CursorStart()
		return t
	}

	exports["cursorEndImpl"] = func(t_ Any) Any {
		t := t_.(textarea.Model)
		t.CursorEnd()
		return t
	}

	exports["cursorUpImpl"] = func(t_ Any) Any {
		t := t_.(textarea.Model)
		t.CursorUp()
		return t
	}

	exports["cursorDownImpl"] = func(t_ Any) Any {
		t := t_.(textarea.Model)
		t.CursorDown()
		return t
	}

	exports["insertStringImpl"] = func(s_, t_ Any) Any {
		t := t_.(textarea.Model)
		t.InsertString(s_.(string))
		return t
	}

	exports["blink"] = wrap(tea.Cmd(textarea.Blink))
	exports["paste"] = wrap(tea.Cmd(textarea.Paste))
}
