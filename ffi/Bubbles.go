package bubbles

import (
	"reflect"

	"github.com/charmbracelet/bubbles/v2/spinner"
	tea "github.com/charmbracelet/bubbletea/v2"
	"github.com/charmbracelet/lipgloss/v2"
	bt "github.com/i-am-the-slime/purescript-bubbletea/ffi"
	. "github.com/purescript-native/go-runtime"
)

// wrap re-routes a bubbles-native tea.Cmd so its emitted tea.Msg gets boxed
// in bt.UserMsg{Msg: native} — that's the contract our bubbletea runtime
// uses to distinguish user-side msgs from built-in system events.
//
// tea.Batch / tea.Sequence are passed through structurally: each inner cmd
// is wrapped individually so the runtime still expands the batch/sequence
// natively (otherwise the whole batch arrives as one opaque UserMsg and the
// per-tick cmds inside never fire — that breaks stopwatch.Start etc.).
func wrap(cmd tea.Cmd) tea.Cmd {
	if cmd == nil {
		return nil
	}
	return tea.Cmd(func() tea.Msg {
		m := cmd()
		if m == nil {
			return nil
		}
		if b, ok := m.(tea.BatchMsg); ok {
			out := make(tea.BatchMsg, len(b))
			for i, c := range b {
				out[i] = wrap(c)
			}
			return out
		}
		if cmds, ok := asSequenceMsg(m); ok {
			out := make([]tea.Cmd, len(cmds))
			for i, c := range cmds {
				out[i] = wrap(c)
			}
			return tea.Sequence(out...)()
		}
		return bt.UserMsg{Msg: m}
	})
}

// asSequenceMsg detects tea's unexported sequenceMsg (a []tea.Cmd slice) via
// reflection. Returns the inner cmds when matched.
func asSequenceMsg(m tea.Msg) ([]tea.Cmd, bool) {
	t := reflect.TypeOf(m)
	if t == nil || t.Kind() != reflect.Slice || t.Name() != "sequenceMsg" {
		return nil, false
	}
	rv := reflect.ValueOf(m)
	out := make([]tea.Cmd, rv.Len())
	for i := 0; i < rv.Len(); i++ {
		c, ok := rv.Index(i).Interface().(tea.Cmd)
		if !ok {
			return nil, false
		}
		out[i] = c
	}
	return out, true
}

func init() {
	exports := Foreign("Bubbles.Spinner")

	exports["line"] = spinner.Line
	exports["dot"] = spinner.Dot
	exports["miniDot"] = spinner.MiniDot
	exports["jump"] = spinner.Jump
	exports["pulse"] = spinner.Pulse
	exports["points"] = spinner.Points
	exports["globe"] = spinner.Globe
	exports["moon"] = spinner.Moon
	exports["monkey"] = spinner.Monkey
	exports["meter"] = spinner.Meter
	exports["hamburger"] = spinner.Hamburger
	exports["ellipsis"] = spinner.Ellipsis

	exports["newImpl"] = func(opts_ Any) Any {
		opts := opts_.(Dict)
		s := spinner.New()
		if d := opts["spinner"]; d != nil {
			s.Spinner = d.(spinner.Spinner)
		}
		if st := opts["style"]; st != nil {
			s.Style = st.(lipgloss.Style)
		}
		return s
	}

	exports["tick"] = func(s_ Any) Any {
		return wrap(s_.(spinner.Model).Tick)
	}

	exports["updateImpl"] = func(msg_, s_ Any) Any {
		s := s_.(spinner.Model)
		newS, cmd := s.Update(msg_.(tea.Msg))
		return Dict{"Tuple": true, "value0": newS, "value1": wrap(cmd)}
	}

	exports["view"] = func(s_ Any) Any {
		return s_.(spinner.Model).View()
	}
}
