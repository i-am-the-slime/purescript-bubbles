package bubbles

import (
	"github.com/charmbracelet/bubbles/v2/spinner"
	tea "github.com/charmbracelet/bubbletea/v2"
	"github.com/charmbracelet/lipgloss/v2"
	bt "github.com/i-am-the-slime/purescript-bubbletea/ffi"
	. "github.com/purescript-native/go-runtime"
)

// wrap re-routes a bubbles-native tea.Cmd so its emitted tea.Msg gets boxed
// in bt.UserMsg{Msg: native} — that's the contract our bubbletea runtime
// uses to distinguish user-side msgs from built-in system events.
func wrap(cmd tea.Cmd) tea.Cmd {
	if cmd == nil {
		return nil
	}
	return tea.Cmd(func() tea.Msg {
		m := cmd()
		if m == nil {
			return nil
		}
		return bt.UserMsg{Msg: m}
	})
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
