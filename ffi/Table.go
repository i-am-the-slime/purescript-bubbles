package bubbles

import (
	"github.com/charmbracelet/bubbles/v2/table"
	tea "github.com/charmbracelet/bubbletea/v2"
	bt "github.com/i-am-the-slime/purescript-bubbletea/ffi"
	. "github.com/purescript-native/go-runtime"
)

func init() {
	exports := Foreign("Bubbles.Table")

	exports["newImpl"] = func(opts_ Any) Any {
		opts := opts_.(Dict)
		var optsList []table.Option
		if c := opts["columns"]; c != nil {
			optsList = append(optsList, table.WithColumns(toColumns(c)))
		}
		if r := opts["rows"]; r != nil {
			optsList = append(optsList, table.WithRows(toRows(r)))
		}
		if w := opts["width"]; w != nil {
			optsList = append(optsList, table.WithWidth(w.(int)))
		}
		if h := opts["height"]; h != nil {
			optsList = append(optsList, table.WithHeight(h.(int)))
		}
		if f := opts["focus"]; f != nil {
			optsList = append(optsList, table.WithFocused(f.(bool)))
		}
		return table.New(optsList...)
	}

	exports["updateImpl"] = func(msg_, t_ Any) Any {
		t := t_.(table.Model)
		newT, cmd := t.Update(msg_.(tea.Msg))
		return Dict{"Tuple": true, "value0": newT, "value1": wrap(cmd)}
	}

	exports["handleSystemImpl"] = func(sys_, t_ Any) Any {
		t := t_.(table.Model)
		raw := bt.SysMsgRaw(sys_)
		if raw == nil {
			return Dict{"Tuple": true, "value0": t, "value1": tea.Cmd(nil)}
		}
		newT, cmd := t.Update(raw)
		return Dict{"Tuple": true, "value0": newT, "value1": wrap(cmd)}
	}

	exports["view"] = func(t_ Any) Any {
		return t_.(table.Model).View()
	}

	exports["helpView"] = func(t_ Any) Any {
		return t_.(table.Model).HelpView()
	}

	exports["focused"] = func(t_ Any) Any {
		return t_.(table.Model).Focused()
	}

	exports["focusImpl"] = func(t_ Any) Any {
		t := t_.(table.Model)
		t.Focus()
		return t
	}

	exports["blurImpl"] = func(t_ Any) Any {
		t := t_.(table.Model)
		t.Blur()
		return t
	}

	exports["width"] = func(t_ Any) Any {
		return t_.(table.Model).Width()
	}

	exports["height"] = func(t_ Any) Any {
		return t_.(table.Model).Height()
	}

	exports["cursor"] = func(t_ Any) Any {
		return t_.(table.Model).Cursor()
	}

	exports["selectedRowImpl"] = func(t_ Any) Any {
		r := t_.(table.Model).SelectedRow()
		if r == nil {
			return Dict{"hasRow": false, "row": []Any{}}
		}
		out := make([]Any, len(r))
		for i, s := range r {
			out[i] = s
		}
		return Dict{"hasRow": true, "row": out}
	}

	exports["rows"] = func(t_ Any) Any {
		rs := t_.(table.Model).Rows()
		return rowsToAny(rs)
	}

	exports["columns"] = func(t_ Any) Any {
		cs := t_.(table.Model).Columns()
		out := make([]Any, len(cs))
		for i, c := range cs {
			out[i] = Dict{"title": c.Title, "width": c.Width}
		}
		return out
	}

	exports["setRowsImpl"] = func(rs_, t_ Any) Any {
		t := t_.(table.Model)
		t.SetRows(toRows(rs_))
		return t
	}

	exports["setColumnsImpl"] = func(cs_, t_ Any) Any {
		t := t_.(table.Model)
		t.SetColumns(toColumns(cs_))
		return t
	}

	exports["setWidthImpl"] = func(w_, t_ Any) Any {
		t := t_.(table.Model)
		t.SetWidth(w_.(int))
		return t
	}

	exports["setHeightImpl"] = func(h_, t_ Any) Any {
		t := t_.(table.Model)
		t.SetHeight(h_.(int))
		return t
	}

	exports["setCursorImpl"] = func(n_, t_ Any) Any {
		t := t_.(table.Model)
		t.SetCursor(n_.(int))
		return t
	}

	exports["moveUpImpl"] = func(n_, t_ Any) Any {
		t := t_.(table.Model)
		t.MoveUp(n_.(int))
		return t
	}

	exports["moveDownImpl"] = func(n_, t_ Any) Any {
		t := t_.(table.Model)
		t.MoveDown(n_.(int))
		return t
	}

	exports["gotoTopImpl"] = func(t_ Any) Any {
		t := t_.(table.Model)
		t.GotoTop()
		return t
	}

	exports["gotoBottomImpl"] = func(t_ Any) Any {
		t := t_.(table.Model)
		t.GotoBottom()
		return t
	}

	exports["fromValuesImpl"] = func(v_, sep_, t_ Any) Any {
		t := t_.(table.Model)
		t.FromValues(v_.(string), sep_.(string))
		return t
	}
}

func toColumns(v Any) []table.Column {
	raw := v.([]Any)
	out := make([]table.Column, len(raw))
	for i, c := range raw {
		d := c.(Dict)
		out[i] = table.Column{
			Title: d["title"].(string),
			Width: d["width"].(int),
		}
	}
	return out
}

func toRows(v Any) []table.Row {
	raw := v.([]Any)
	out := make([]table.Row, len(raw))
	for i, r := range raw {
		cells := r.([]Any)
		row := make(table.Row, len(cells))
		for j, s := range cells {
			row[j] = s.(string)
		}
		out[i] = row
	}
	return out
}

func rowsToAny(rs []table.Row) []Any {
	out := make([]Any, len(rs))
	for i, r := range rs {
		cells := make([]Any, len(r))
		for j, s := range r {
			cells[j] = s
		}
		out[i] = cells
	}
	return out
}
