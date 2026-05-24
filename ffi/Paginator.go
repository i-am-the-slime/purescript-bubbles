package bubbles

import (
	"github.com/charmbracelet/bubbles/v2/paginator"
	tea "github.com/charmbracelet/bubbletea/v2"
	bt "github.com/i-am-the-slime/purescript-bubbletea/ffi"
	. "github.com/purescript-native/go-runtime"
)

func init() {
	exports := Foreign("Bubbles.Paginator")

	exports["newImpl"] = func(opts_ Any) Any {
		opts := opts_.(Dict)
		var options []paginator.Option
		if v := opts["totalPages"]; v != nil {
			options = append(options, paginator.WithTotalPages(v.(int)))
		}
		if v := opts["perPage"]; v != nil {
			options = append(options, paginator.WithPerPage(v.(int)))
		}
		p := paginator.New(options...)
		if v := opts["page"]; v != nil {
			p.Page = v.(int)
		}
		if v := opts["activeDot"]; v != nil {
			p.ActiveDot = v.(string)
		}
		if v := opts["inactiveDot"]; v != nil {
			p.InactiveDot = v.(string)
		}
		if v := opts["arabicFormat"]; v != nil {
			p.ArabicFormat = v.(string)
		}
		return p
	}

	exports["setTypeImpl"] = func(t_, p_ Any) Any {
		p := p_.(paginator.Model)
		p.Type = paginator.Type(t_.(int))
		return p
	}

	exports["updateImpl"] = func(msg_, p_ Any) Any {
		p := p_.(paginator.Model)
		newP, cmd := p.Update(msg_.(tea.Msg))
		return Dict{"Tuple": true, "value0": newP, "value1": wrap(cmd)}
	}

	exports["handleSystemImpl"] = func(sys_, p_ Any) Any {
		p := p_.(paginator.Model)
		raw := bt.SysMsgRaw(sys_)
		if raw == nil {
			return Dict{"Tuple": true, "value0": p, "value1": tea.Cmd(nil)}
		}
		newP, cmd := p.Update(raw)
		return Dict{"Tuple": true, "value0": newP, "value1": wrap(cmd)}
	}

	exports["view"] = func(p_ Any) Any { return p_.(paginator.Model).View() }
	exports["page"] = func(p_ Any) Any { return p_.(paginator.Model).Page }
	exports["perPage"] = func(p_ Any) Any { return p_.(paginator.Model).PerPage }
	exports["totalPages"] = func(p_ Any) Any { return p_.(paginator.Model).TotalPages }
	exports["onFirstPage"] = func(p_ Any) Any { return p_.(paginator.Model).OnFirstPage() }
	exports["onLastPage"] = func(p_ Any) Any { return p_.(paginator.Model).OnLastPage() }

	exports["setTotalPagesImpl"] = func(n_, p_ Any) Any {
		p := p_.(paginator.Model)
		p.SetTotalPages(n_.(int))
		return p
	}

	exports["itemsOnPageImpl"] = func(n_, p_ Any) Any {
		return p_.(paginator.Model).ItemsOnPage(n_.(int))
	}

	exports["getSliceBoundsImpl"] = func(n_, p_ Any) Any {
		p := p_.(paginator.Model)
		s, e := p.GetSliceBounds(n_.(int))
		return Dict{"start": s, "end": e}
	}

	exports["nextPageImpl"] = func(p_ Any) Any {
		p := p_.(paginator.Model)
		p.NextPage()
		return p
	}

	exports["prevPageImpl"] = func(p_ Any) Any {
		p := p_.(paginator.Model)
		p.PrevPage()
		return p
	}

	exports["setPageImpl"] = func(n_, p_ Any) Any {
		p := p_.(paginator.Model)
		p.Page = n_.(int)
		return p
	}
}
