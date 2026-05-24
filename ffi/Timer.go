package bubbles

import (
	"time"

	"github.com/charmbracelet/bubbles/v2/timer"
	tea "github.com/charmbracelet/bubbletea/v2"
	bt "github.com/i-am-the-slime/purescript-bubbletea/ffi"
	. "github.com/purescript-native/go-runtime"
)

func init() {
	exports := Foreign("Bubbles.Timer")

	exports["newImpl"] = func(timeout_, opts_ Any) Any {
		opts := opts_.(Dict)
		var options []timer.Option
		if v := opts["intervalMs"]; v != nil {
			options = append(options, timer.WithInterval(time.Duration(v.(int))*time.Millisecond))
		}
		return timer.New(time.Duration(timeout_.(int))*time.Millisecond, options...)
	}

	exports["updateImpl"] = func(msg_, t_ Any) Any {
		t := t_.(timer.Model)
		newT, cmd := t.Update(msg_.(tea.Msg))
		return Dict{"Tuple": true, "value0": newT, "value1": wrap(cmd)}
	}

	exports["handleSystemImpl"] = func(sys_, t_ Any) Any {
		t := t_.(timer.Model)
		raw := bt.SysMsgRaw(sys_)
		if raw == nil {
			return Dict{"Tuple": true, "value0": t, "value1": tea.Cmd(nil)}
		}
		newT, cmd := t.Update(raw)
		return Dict{"Tuple": true, "value0": newT, "value1": wrap(cmd)}
	}

	exports["view"] = func(t_ Any) Any { return t_.(timer.Model).View() }
	exports["id"] = func(t_ Any) Any { return t_.(timer.Model).ID() }
	exports["running"] = func(t_ Any) Any { return t_.(timer.Model).Running() }
	exports["timedout"] = func(t_ Any) Any { return t_.(timer.Model).Timedout() }

	exports["init"] = func(t_ Any) Any { return wrap(t_.(timer.Model).Init()) }
	exports["start"] = func(t_ Any) Any { t := t_.(timer.Model); return wrap(t.Start()) }
	exports["stop"] = func(t_ Any) Any { t := t_.(timer.Model); return wrap(t.Stop()) }
	exports["toggle"] = func(t_ Any) Any { t := t_.(timer.Model); return wrap(t.Toggle()) }
}
