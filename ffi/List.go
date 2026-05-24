package bubbles

import (
	"github.com/charmbracelet/bubbles/v2/list"
	tea "github.com/charmbracelet/bubbletea/v2"
	bt "github.com/i-am-the-slime/purescript-bubbletea/ffi"
	. "github.com/purescript-native/go-runtime"
)

// pursItem satisfies list.DefaultItem (Title/Description/FilterValue).
type pursItem struct {
	title       string
	description string
	filterValue string
}

func (p pursItem) Title() string       { return p.title }
func (p pursItem) Description() string { return p.description }
func (p pursItem) FilterValue() string { return p.filterValue }

func itemFromDict(d_ Any) pursItem {
	d := d_.(Dict)
	return pursItem{
		title:       d["title"].(string),
		description: d["description"].(string),
		filterValue: d["filterValue"].(string),
	}
}

func itemToDict(it list.Item) Any {
	if pi, ok := it.(pursItem); ok {
		return Dict{
			"title":       pi.title,
			"description": pi.description,
			"filterValue": pi.filterValue,
		}
	}
	// Fallback for non-pursItem items (shouldn't happen via our API).
	return Dict{
		"title":       "",
		"description": "",
		"filterValue": it.FilterValue(),
	}
}

func itemsFromArray(arr_ Any) []list.Item {
	arr := arr_.([]Any)
	out := make([]list.Item, len(arr))
	for i, v := range arr {
		out[i] = itemFromDict(v)
	}
	return out
}

func itemsToArray(its []list.Item) Any {
	out := make([]Any, len(its))
	for i, it := range its {
		out[i] = itemToDict(it)
	}
	return out
}

func init() {
	exports := Foreign("Bubbles.List")

	exports["newImpl"] = func(items_, w_, h_ Any) Any {
		return list.New(itemsFromArray(items_), list.NewDefaultDelegate(), w_.(int), h_.(int))
	}

	exports["updateImpl"] = func(msg_, l_ Any) Any {
		l := l_.(list.Model)
		newL, cmd := l.Update(msg_.(tea.Msg))
		return Dict{"Tuple": true, "value0": newL, "value1": wrap(cmd)}
	}

	exports["handleSystemImpl"] = func(sys_, l_ Any) Any {
		l := l_.(list.Model)
		raw := bt.SysMsgRaw(sys_)
		if raw == nil {
			return Dict{"Tuple": true, "value0": l, "value1": tea.Cmd(nil)}
		}
		newL, cmd := l.Update(raw)
		return Dict{"Tuple": true, "value0": newL, "value1": wrap(cmd)}
	}

	exports["view"] = func(l_ Any) Any { return l_.(list.Model).View() }
	exports["items"] = func(l_ Any) Any { return itemsToArray(l_.(list.Model).Items()) }

	exports["selectedItemImpl"] = func(l_ Any) Any {
		l := l_.(list.Model)
		it := l.SelectedItem()
		if it == nil {
			return Dict{"hasItem": false, "item": Dict{"title": "", "description": "", "filterValue": ""}}
		}
		return Dict{"hasItem": true, "item": itemToDict(it)}
	}

	exports["index"] = func(l_ Any) Any { return l_.(list.Model).Index() }
	exports["cursor"] = func(l_ Any) Any { return l_.(list.Model).Cursor() }
	exports["filterValue"] = func(l_ Any) Any { return l_.(list.Model).FilterValue() }
	exports["isFiltered"] = func(l_ Any) Any { return l_.(list.Model).IsFiltered() }
	exports["settingFilter"] = func(l_ Any) Any { return l_.(list.Model).SettingFilter() }
	exports["width"] = func(l_ Any) Any { return l_.(list.Model).Width() }
	exports["height"] = func(l_ Any) Any { return l_.(list.Model).Height() }

	exports["setItemsImpl"] = func(items_, l_ Any) Any {
		l := l_.(list.Model)
		cmd := l.SetItems(itemsFromArray(items_))
		return Dict{"Tuple": true, "value0": l, "value1": wrap(cmd)}
	}

	exports["insertItemImpl"] = func(idx_, item_, l_ Any) Any {
		l := l_.(list.Model)
		cmd := l.InsertItem(idx_.(int), itemFromDict(item_))
		return Dict{"Tuple": true, "value0": l, "value1": wrap(cmd)}
	}

	exports["removeItemImpl"] = func(idx_, l_ Any) Any {
		l := l_.(list.Model)
		l.RemoveItem(idx_.(int))
		return l
	}

	exports["selectImpl"] = func(idx_, l_ Any) Any {
		l := l_.(list.Model)
		l.Select(idx_.(int))
		return l
	}

	exports["resetSelectedImpl"] = func(l_ Any) Any {
		l := l_.(list.Model)
		l.ResetSelected()
		return l
	}

	exports["resetFilterImpl"] = func(l_ Any) Any {
		l := l_.(list.Model)
		l.ResetFilter()
		return l
	}

	exports["cursorUpImpl"] = func(l_ Any) Any {
		l := l_.(list.Model)
		l.CursorUp()
		return l
	}

	exports["cursorDownImpl"] = func(l_ Any) Any {
		l := l_.(list.Model)
		l.CursorDown()
		return l
	}

	exports["prevPageImpl"] = func(l_ Any) Any {
		l := l_.(list.Model)
		l.PrevPage()
		return l
	}

	exports["nextPageImpl"] = func(l_ Any) Any {
		l := l_.(list.Model)
		l.NextPage()
		return l
	}

	exports["setWidthImpl"] = func(w_, l_ Any) Any {
		l := l_.(list.Model)
		l.SetWidth(w_.(int))
		return l
	}

	exports["setHeightImpl"] = func(h_, l_ Any) Any {
		l := l_.(list.Model)
		l.SetHeight(h_.(int))
		return l
	}

	exports["setSizeImpl"] = func(w_, h_, l_ Any) Any {
		l := l_.(list.Model)
		l.SetSize(w_.(int), h_.(int))
		return l
	}

	exports["setShowTitleImpl"] = func(v_, l_ Any) Any {
		l := l_.(list.Model)
		l.SetShowTitle(v_.(bool))
		return l
	}

	exports["setShowFilterImpl"] = func(v_, l_ Any) Any {
		l := l_.(list.Model)
		l.SetShowFilter(v_.(bool))
		return l
	}

	exports["setShowStatusBarImpl"] = func(v_, l_ Any) Any {
		l := l_.(list.Model)
		l.SetShowStatusBar(v_.(bool))
		return l
	}

	exports["setShowPaginationImpl"] = func(v_, l_ Any) Any {
		l := l_.(list.Model)
		l.SetShowPagination(v_.(bool))
		return l
	}

	exports["setShowHelpImpl"] = func(v_, l_ Any) Any {
		l := l_.(list.Model)
		l.SetShowHelp(v_.(bool))
		return l
	}

	exports["setFilteringEnabledImpl"] = func(v_, l_ Any) Any {
		l := l_.(list.Model)
		l.SetFilteringEnabled(v_.(bool))
		return l
	}

	exports["setTitleImpl"] = func(t_, l_ Any) Any {
		l := l_.(list.Model)
		l.Title = t_.(string)
		return l
	}

	exports["newStatusMessageImpl"] = func(s_, l_ Any) Any {
		l := l_.(list.Model)
		cmd := l.NewStatusMessage(s_.(string))
		return Dict{"Tuple": true, "value0": l, "value1": wrap(cmd)}
	}

	exports["startSpinnerImpl"] = func(l_ Any) Any {
		l := l_.(list.Model)
		cmd := l.StartSpinner()
		return Dict{"Tuple": true, "value0": l, "value1": wrap(cmd)}
	}

	exports["stopSpinnerImpl"] = func(l_ Any) Any {
		l := l_.(list.Model)
		l.StopSpinner()
		return l
	}

	exports["toggleSpinnerImpl"] = func(l_ Any) Any {
		l := l_.(list.Model)
		cmd := l.ToggleSpinner()
		return Dict{"Tuple": true, "value0": l, "value1": wrap(cmd)}
	}
}
