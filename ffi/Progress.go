package bubbles

import (
	"github.com/charmbracelet/bubbles/v2/progress"
	tea "github.com/charmbracelet/bubbletea/v2"
	"github.com/charmbracelet/lipgloss/v2"
	bt "github.com/i-am-the-slime/purescript-bubbletea/ffi"
	. "github.com/purescript-native/go-runtime"
)

func init() {
	exports := Foreign("Bubbles.Progress")

	exports["newImpl"] = func(opts_ Any) Any {
		opts := opts_.(Dict)
		var options []progress.Option
		if v := opts["width"]; v != nil {
			options = append(options, progress.WithWidth(v.(int)))
		}
		if v := opts["solidFill"]; v != nil {
			s := v.(string)
			if s != "" {
				options = append(options, progress.WithSolidFill(lipgloss.Color(s)))
			}
		}
		gA, _ := opts["gradientA"].(string)
		gB, _ := opts["gradientB"].(string)
		if gA != "" && gB != "" {
			if scaled, _ := opts["scaledGradient"].(bool); scaled {
				options = append(options, progress.WithScaledGradient(gA, gB))
			} else {
				options = append(options, progress.WithGradient(gA, gB))
			}
		}
		if v := opts["withoutPercentage"]; v != nil && v.(bool) {
			options = append(options, progress.WithoutPercentage())
		}
		if fA, ok := opts["fullChar"].(string); ok && fA != "" {
			if eA, ok2 := opts["emptyChar"].(string); ok2 && eA != "" {
				fr := []rune(fA)
				er := []rune(eA)
				if len(fr) > 0 && len(er) > 0 {
					options = append(options, progress.WithFillCharacters(fr[0], er[0]))
				}
			}
		}
		p := progress.New(options...)
		return p
	}

	exports["updateImpl"] = func(msg_, p_ Any) Any {
		p := p_.(progress.Model)
		newP, cmd := p.Update(msg_.(tea.Msg))
		return Dict{"Tuple": true, "value0": newP, "value1": wrap(cmd)}
	}

	exports["handleSystemImpl"] = func(sys_, p_ Any) Any {
		p := p_.(progress.Model)
		raw := bt.SysMsgRaw(sys_)
		if raw == nil {
			return Dict{"Tuple": true, "value0": p, "value1": tea.Cmd(nil)}
		}
		newP, cmd := p.Update(raw)
		return Dict{"Tuple": true, "value0": newP, "value1": wrap(cmd)}
	}

	exports["view"] = func(p_ Any) Any { return p_.(progress.Model).View() }

	exports["viewAsImpl"] = func(pct_, p_ Any) Any {
		return p_.(progress.Model).ViewAs(pct_.(float64))
	}

	exports["percent"] = func(p_ Any) Any { return p_.(progress.Model).Percent() }
	exports["width"] = func(p_ Any) Any { return p_.(progress.Model).Width() }
	exports["isAnimating"] = func(p_ Any) Any { p := p_.(progress.Model); return p.IsAnimating() }

	exports["setPercentImpl"] = func(pct_, p_ Any) Any {
		p := p_.(progress.Model)
		cmd := p.SetPercent(pct_.(float64))
		return Dict{"Tuple": true, "value0": p, "value1": wrap(cmd)}
	}

	exports["incrPercentImpl"] = func(pct_, p_ Any) Any {
		p := p_.(progress.Model)
		cmd := p.IncrPercent(pct_.(float64))
		return Dict{"Tuple": true, "value0": p, "value1": wrap(cmd)}
	}

	exports["decrPercentImpl"] = func(pct_, p_ Any) Any {
		p := p_.(progress.Model)
		cmd := p.DecrPercent(pct_.(float64))
		return Dict{"Tuple": true, "value0": p, "value1": wrap(cmd)}
	}

	exports["setWidthImpl"] = func(w_, p_ Any) Any {
		p := p_.(progress.Model)
		p.SetWidth(w_.(int))
		return p
	}

	exports["setSpringOptionsImpl"] = func(freq_, damp_, p_ Any) Any {
		p := p_.(progress.Model)
		p.SetSpringOptions(freq_.(float64), damp_.(float64))
		return p
	}
}
