package bubbles

import (
	"time"

	"github.com/charmbracelet/bubbles/v2/stopwatch"
	tea "github.com/charmbracelet/bubbletea/v2"
	bt "github.com/i-am-the-slime/purescript-bubbletea/ffi"
	. "github.com/purescript-native/go-runtime"
)

func init() {
	exports := Foreign("Bubbles.Stopwatch")

	exports["newImpl"] = func(opts_ Any) Any {
		opts := opts_.(Dict)
		var options []stopwatch.Option
		if v := opts["intervalMs"]; v != nil {
			options = append(options, stopwatch.WithInterval(time.Duration(v.(int))*time.Millisecond))
		}
		return stopwatch.New(options...)
	}

	exports["updateImpl"] = func(msg_, s_ Any) Any {
		s := s_.(stopwatch.Model)
		newS, cmd := s.Update(msg_.(tea.Msg))
		return Dict{"Tuple": true, "value0": newS, "value1": wrap(cmd)}
	}

	exports["handleSystemImpl"] = func(sys_, s_ Any) Any {
		s := s_.(stopwatch.Model)
		raw := bt.SysMsgRaw(sys_)
		if raw == nil {
			return Dict{"Tuple": true, "value0": s, "value1": tea.Cmd(nil)}
		}
		newS, cmd := s.Update(raw)
		return Dict{"Tuple": true, "value0": newS, "value1": wrap(cmd)}
	}

	exports["view"] = func(s_ Any) Any { return s_.(stopwatch.Model).View() }
	exports["id"] = func(s_ Any) Any { return s_.(stopwatch.Model).ID() }
	exports["running"] = func(s_ Any) Any { return s_.(stopwatch.Model).Running() }
	exports["elapsedMs"] = func(s_ Any) Any {
		return int(s_.(stopwatch.Model).Elapsed() / time.Millisecond)
	}

	exports["init"] = func(s_ Any) Any { return wrap(s_.(stopwatch.Model).Init()) }
	exports["start"] = func(s_ Any) Any { return wrap(s_.(stopwatch.Model).Start()) }
	exports["stop"] = func(s_ Any) Any { return wrap(s_.(stopwatch.Model).Stop()) }
	exports["toggle"] = func(s_ Any) Any { return wrap(s_.(stopwatch.Model).Toggle()) }
	exports["reset"] = func(s_ Any) Any { return wrap(s_.(stopwatch.Model).Reset()) }
}
