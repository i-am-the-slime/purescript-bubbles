package ffi

import (
	"charm.land/bubbles/v2/list"
	tea "charm.land/bubbletea/v2"
)

type List = list.Model

type item struct{ title, description string }

func (i item) Title() string       { return i.title }
func (i item) Description() string { return i.description }
func (i item) FilterValue() string { return i.title }

func toItems(titles, descriptions []string) []list.Item {
	out := make([]list.Item, len(titles))
	for i := range titles {
		out[i] = item{titles[i], descriptions[i]}
	}
	return out
}

func NewImpl(titles, descriptions []string, title string, width, height int32, showDescription, filtering, showTitle, showStatusBar, showPagination, showHelp, quitKeys bool) list.Model {
	delegate := list.NewDefaultDelegate()
	delegate.ShowDescription = showDescription
	if !showDescription {
		delegate.SetSpacing(0)
	}
	l := list.New(toItems(titles, descriptions), delegate, int(width), int(height))
	l.Title = title
	l.SetFilteringEnabled(filtering)
	l.SetShowTitle(showTitle)
	l.SetShowStatusBar(showStatusBar)
	l.SetShowPagination(showPagination)
	l.SetShowHelp(showHelp)
	if !quitKeys {
		l.DisableQuitKeybindings()
	}
	return l
}

func UpdateImpl[R any](answer func(list.Model) func(tea.Cmd) R, msg tea.Msg, l list.Model) R {
	if msg == nil {
		return answer(l)(nil)
	}
	next, cmd := l.Update(msg)
	return answer(next)(cmd)
}

func ViewImpl(l list.Model) string { return l.View() }

func SelectedItemImpl[R any](nothing R, just func(string) func(string) R, l list.Model) R {
	selected, ok := l.SelectedItem().(item)
	if !ok {
		return nothing
	}
	return just(selected.title)(selected.description)
}

func IndexImpl(l list.Model) int32 { return int32(l.GlobalIndex()) }

func SelectImpl(index int32, l list.Model) list.Model {
	l.Select(int(index))
	return l
}

func CursorUpImpl(l list.Model) list.Model {
	l.CursorUp()
	return l
}

func CursorDownImpl(l list.Model) list.Model {
	l.CursorDown()
	return l
}

func NextPageImpl(l list.Model) list.Model {
	l.NextPage()
	return l
}

func PrevPageImpl(l list.Model) list.Model {
	l.PrevPage()
	return l
}

func titlesOf(items []list.Item) []string {
	out := make([]string, 0, len(items))
	for _, i := range items {
		if it, ok := i.(item); ok {
			out = append(out, it.title)
		}
	}
	return out
}

func descriptionsOf(items []list.Item) []string {
	out := make([]string, 0, len(items))
	for _, i := range items {
		if it, ok := i.(item); ok {
			out = append(out, it.description)
		}
	}
	return out
}

func ItemTitlesImpl(l list.Model) []string          { return titlesOf(l.Items()) }
func ItemDescriptionsImpl(l list.Model) []string    { return descriptionsOf(l.Items()) }
func VisibleTitlesImpl(l list.Model) []string       { return titlesOf(l.VisibleItems()) }
func VisibleDescriptionsImpl(l list.Model) []string { return descriptionsOf(l.VisibleItems()) }

func SetItemsImpl[R any](answer func(list.Model) func(tea.Cmd) R, titles, descriptions []string, l list.Model) R {
	cmd := l.SetItems(toItems(titles, descriptions))
	return answer(l)(cmd)
}

func InsertItemImpl[R any](answer func(list.Model) func(tea.Cmd) R, index int32, title, description string, l list.Model) R {
	cmd := l.InsertItem(int(index), item{title, description})
	return answer(l)(cmd)
}

func RemoveItemImpl(index int32, l list.Model) list.Model {
	l.RemoveItem(int(index))
	return l
}

func TitleImpl(l list.Model) string { return l.Title }

func SetTitleImpl(title string, l list.Model) list.Model {
	l.Title = title
	return l
}

func SettingFilterImpl(l list.Model) bool { return l.SettingFilter() }
func IsFilteredImpl(l list.Model) bool    { return l.IsFiltered() }
func FilterValueImpl(l list.Model) string { return l.FilterValue() }

func ResetFilterImpl(l list.Model) list.Model {
	l.ResetFilter()
	return l
}

func NewStatusMessageImpl[R any](answer func(list.Model) func(tea.Cmd) R, message string, l list.Model) R {
	cmd := l.NewStatusMessage(message)
	return answer(l)(cmd)
}

func StartSpinnerImpl[R any](answer func(list.Model) func(tea.Cmd) R, l list.Model) R {
	cmd := l.StartSpinner()
	return answer(l)(cmd)
}

func StopSpinnerImpl(l list.Model) list.Model {
	l.StopSpinner()
	return l
}

func WidthImpl(l list.Model) int32  { return int32(l.Width()) }
func HeightImpl(l list.Model) int32 { return int32(l.Height()) }

func SetSizeImpl(width, height int32, l list.Model) list.Model {
	l.SetSize(int(width), int(height))
	return l
}
