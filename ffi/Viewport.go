package bubbles

import (
	"github.com/charmbracelet/bubbles/v2/viewport"
	tea "github.com/charmbracelet/bubbletea/v2"
	bt "github.com/i-am-the-slime/purescript-bubbletea/ffi"
	. "github.com/purescript-native/go-runtime"
)

func init() {
	exports := Foreign("Bubbles.Viewport")

	exports["newImpl"] = func(opts_ Any) Any {
		opts := opts_.(Dict)
		var v viewport.Model
		if w := opts["width"]; w != nil {
			v.SetWidth(w.(int))
		}
		if h := opts["height"]; h != nil {
			v.SetHeight(h.(int))
		}
		if s := opts["softWrap"]; s != nil {
			v.SoftWrap = s.(bool)
		}
		if f := opts["fillHeight"]; f != nil {
			v.FillHeight = f.(bool)
		}
		if m := opts["mouseWheelEnabled"]; m != nil {
			v.MouseWheelEnabled = m.(bool)
		}
		if d := opts["mouseWheelDelta"]; d != nil {
			v.MouseWheelDelta = d.(int)
		}
		if c := opts["content"]; c != nil {
			v.SetContent(c.(string))
		}
		return v
	}

	exports["updateImpl"] = func(msg_, v_ Any) Any {
		v := v_.(viewport.Model)
		newV, cmd := v.Update(msg_.(tea.Msg))
		return Dict{"Tuple": true, "value0": newV, "value1": wrap(cmd)}
	}

	exports["handleSystemImpl"] = func(sys_, v_ Any) Any {
		v := v_.(viewport.Model)
		raw := bt.SysMsgRaw(sys_)
		if raw == nil {
			return Dict{"Tuple": true, "value0": v, "value1": tea.Cmd(nil)}
		}
		newV, cmd := v.Update(raw)
		return Dict{"Tuple": true, "value0": newV, "value1": wrap(cmd)}
	}

	exports["view"] = func(v_ Any) Any {
		return v_.(viewport.Model).View()
	}

	exports["width"] = func(v_ Any) Any {
		return v_.(viewport.Model).Width()
	}

	exports["height"] = func(v_ Any) Any {
		return v_.(viewport.Model).Height()
	}

	exports["yOffset"] = func(v_ Any) Any {
		return v_.(viewport.Model).YOffset
	}

	exports["atTop"] = func(v_ Any) Any {
		return v_.(viewport.Model).AtTop()
	}

	exports["atBottom"] = func(v_ Any) Any {
		return v_.(viewport.Model).AtBottom()
	}

	exports["scrollPercent"] = func(v_ Any) Any {
		return v_.(viewport.Model).ScrollPercent()
	}

	exports["horizontalScrollPercent"] = func(v_ Any) Any {
		return v_.(viewport.Model).HorizontalScrollPercent()
	}

	exports["totalLineCount"] = func(v_ Any) Any {
		return v_.(viewport.Model).TotalLineCount()
	}

	exports["visibleLineCount"] = func(v_ Any) Any {
		return v_.(viewport.Model).VisibleLineCount()
	}

	exports["setContentImpl"] = func(s_, v_ Any) Any {
		v := v_.(viewport.Model)
		v.SetContent(s_.(string))
		return v
	}

	exports["setWidthImpl"] = func(w_, v_ Any) Any {
		v := v_.(viewport.Model)
		v.SetWidth(w_.(int))
		return v
	}

	exports["setHeightImpl"] = func(h_, v_ Any) Any {
		v := v_.(viewport.Model)
		v.SetHeight(h_.(int))
		return v
	}

	exports["setYOffsetImpl"] = func(n_, v_ Any) Any {
		v := v_.(viewport.Model)
		v.SetYOffset(n_.(int))
		return v
	}

	exports["setXOffsetImpl"] = func(n_, v_ Any) Any {
		v := v_.(viewport.Model)
		v.SetXOffset(n_.(int))
		return v
	}

	exports["gotoTopImpl"] = func(v_ Any) Any {
		v := v_.(viewport.Model)
		v.GotoTop()
		return v
	}

	exports["gotoBottomImpl"] = func(v_ Any) Any {
		v := v_.(viewport.Model)
		v.GotoBottom()
		return v
	}

	exports["lineUpImpl"] = func(n_, v_ Any) Any {
		v := v_.(viewport.Model)
		v.LineUp(n_.(int))
		return v
	}

	exports["lineDownImpl"] = func(n_, v_ Any) Any {
		v := v_.(viewport.Model)
		v.LineDown(n_.(int))
		return v
	}

	exports["halfViewUpImpl"] = func(v_ Any) Any {
		v := v_.(viewport.Model)
		v.HalfViewUp()
		return v
	}

	exports["halfViewDownImpl"] = func(v_ Any) Any {
		v := v_.(viewport.Model)
		v.HalfViewDown()
		return v
	}

	exports["viewUpImpl"] = func(v_ Any) Any {
		v := v_.(viewport.Model)
		v.ViewUp()
		return v
	}

	exports["viewDownImpl"] = func(v_ Any) Any {
		v := v_.(viewport.Model)
		v.ViewDown()
		return v
	}

	exports["moveLeftImpl"] = func(n_, v_ Any) Any {
		v := v_.(viewport.Model)
		v.MoveLeft(n_.(int))
		return v
	}

	exports["moveRightImpl"] = func(n_, v_ Any) Any {
		v := v_.(viewport.Model)
		v.MoveRight(n_.(int))
		return v
	}
}
