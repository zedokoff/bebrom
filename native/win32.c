/* Minimal Win32 layer: window creation, widgets, message loop.
   Target: Windows x86 (Zig cross-compiled). No external deps besides comctl32/ole32/oleaut32. */
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#include <ole2.h>
#include <shellapi.h>
#include <commctrl.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>

#include "win32.h"

static HINSTANCE g_hInst;
static HFONT     g_font;
static HWND      g_owner;   /* hidden top-level owner */
static int       g_next_id = 1000;

void ui_init(HINSTANCE hInst) {
    g_hInst = hInst;
    INITCOMMONCONTROLSEX icc = { sizeof(icc), ICC_WIN95_CLASSES | ICC_STANDARD_CLASSES };
    InitCommonControlsEx(&icc);
    OleInitialize(NULL);
    NONCLIENTMETRICSW ncm; ncm.cbSize = sizeof(ncm);
    SystemParametersInfoW(SPI_GETNONCLIENTMETRICS, sizeof(ncm), &ncm, 0);
    g_font = CreateFontIndirectW(&ncm.lfMessageFont);
}

HFONT ui_font(void) { return g_font; }

static LRESULT CALLBACK owner_proc(HWND h, UINT m, WPARAM w, LPARAM l) {
    return DefWindowProcW(h, m, w, l);
}

void ui_create_owner(void) {
    WNDCLASSW wc; memset(&wc, 0, sizeof(wc));
    wc.lpfnWndProc = owner_proc; wc.hInstance = g_hInst;
    wc.lpszClassName = L"UchetOwnerWnd";
    RegisterClassW(&wc);
    g_owner = CreateWindowExW(0, wc.lpszClassName, L"", 0, 0, 0, 0, 0,
                              HWND_MESSAGE, NULL, g_hInst, NULL);
}

/* ---------- widgets ---------- */

void ui_label(HWND parent, const wchar_t *text, int x, int y, int w, int h) {
    HWND hw = CreateWindowExW(0, L"STATIC", text, WS_CHILD | WS_VISIBLE | SS_LEFT | SS_CENTERIMAGE,
                              x, y, w, h, parent, NULL, g_hInst, NULL);
    SendMessageW(hw, WM_SETFONT, (WPARAM)g_font, TRUE);
}

void ui_edit(HWND parent, int id, const wchar_t *text, int x, int y, int w, int h, int multiline) {
    DWORD st = WS_CHILD | WS_VISIBLE | WS_BORDER | ES_LEFT | ES_AUTOHSCROLL;
    if (multiline) st = WS_CHILD | WS_VISIBLE | WS_BORDER | ES_LEFT | ES_MULTILINE |
                        ES_AUTOVSCROLL | WS_VSCROLL | ES_WANTRETURN;
    HWND hw = CreateWindowExW(WS_EX_CLIENTEDGE, L"EDIT", text, st, x, y, w, h,
                              parent, (HMENU)(INT_PTR)id, g_hInst, NULL);
    SendMessageW(hw, WM_SETFONT, (WPARAM)g_font, TRUE);
}

/* Поле, в которое можно вводить только цифры (ES_NUMBER) - для целочисленных
   колонок базы (Номер поля, Площадь и т.п.), чтобы опечатка не ломала SQL. */
void ui_edit_num(HWND parent, int id, const wchar_t *text, int x, int y, int w, int h) {
    HWND hw = CreateWindowExW(WS_EX_CLIENTEDGE, L"EDIT", text,
                              WS_CHILD | WS_VISIBLE | ES_LEFT | ES_NUMBER,
                              x, y, w, h, parent, (HMENU)(INT_PTR)id, g_hInst, NULL);
    SendMessageW(hw, WM_SETFONT, (WPARAM)g_font, TRUE);
}

void ui_button(HWND parent, int id, const wchar_t *text, int x, int y, int w, int h) {
    HWND hw = CreateWindowExW(0, L"BUTTON", text, WS_CHILD | WS_VISIBLE | WS_TABSTOP | BS_PUSHBUTTON,
                              x, y, w, h, parent, (HMENU)(INT_PTR)id, g_hInst, NULL);
    SendMessageW(hw, WM_SETFONT, (WPARAM)g_font, TRUE);
}

void ui_check(HWND parent, int id, const wchar_t *text, int x, int y, int w, int h) {
    HWND hw = CreateWindowExW(0, L"BUTTON", text, WS_CHILD | WS_VISIBLE | WS_TABSTOP | BS_AUTOCHECKBOX,
                              x, y, w, h, parent, (HMENU)(INT_PTR)id, g_hInst, NULL);
    SendMessageW(hw, WM_SETFONT, (WPARAM)g_font, TRUE);
}

void ui_combo(HWND parent, int id, int x, int y, int w, int h) {
    HWND hw = CreateWindowExW(0, L"COMBOBOX", L"",
                              WS_CHILD | WS_VISIBLE | WS_TABSTOP | WS_VSCROLL | CBS_DROPDOWNLIST,
                              x, y, w, h, parent, (HMENU)(INT_PTR)id, g_hInst, NULL);
    SendMessageW(hw, WM_SETFONT, (WPARAM)g_font, TRUE);
}

void ui_listview(HWND parent, int id, int x, int y, int w, int h) {
    HWND hw = CreateWindowExW(WS_EX_CLIENTEDGE, WC_LISTVIEWW, L"",
                              WS_CHILD | WS_VISIBLE | WS_TABSTOP | LVS_REPORT | LVS_SINGLESEL |
                              LVS_SHOWSELALWAYS, x, y, w, h, parent, (HMENU)(INT_PTR)id, g_hInst, NULL);
    ListView_SetExtendedListViewStyle(hw, LVS_EX_FULLROWSELECT | LVS_EX_GRIDLINES);
    SendMessageW(hw, WM_SETFONT, (WPARAM)g_font, TRUE);
}

void lv_add_column(HWND lv, int idx, const wchar_t *title, int width) {
    LVCOLUMNW c; memset(&c, 0, sizeof(c));
    c.mask = LVCF_TEXT | LVCF_WIDTH | LVCF_SUBITEM;
    c.pszText = (LPWSTR)title; c.cx = width; c.iSubItem = idx;
    ListView_InsertColumn(lv, idx, &c);
}

void lv_clear(HWND lv) { ListView_DeleteAllItems(lv); }

int lv_count(HWND lv) { return ListView_GetItemCount(lv); }

void lv_add_row(HWND lv, int row, const wchar_t **cells, int n) {
    LVITEMW it; memset(&it, 0, sizeof(it));
    it.mask = LVIF_TEXT; it.iItem = row;
    it.pszText = (LPWSTR)(n > 0 ? cells[0] : L"");
    ListView_InsertItem(lv, &it);
    for (int i = 1; i < n; i++) {
        ListView_SetItemText(lv, row, i, (LPWSTR)cells[i]);
    }
}

int lv_selected(HWND lv) {
    return ListView_GetNextItem(lv, -1, LVNI_SELECTED);
}

void lv_select(HWND lv, int row) {
    ListView_SetItemState(lv, row, LVIS_SELECTED | LVIS_FOCUSED, LVIS_SELECTED | LVIS_FOCUSED);
    ListView_EnsureVisible(lv, row, FALSE);
}

void ui_get_text(HWND parent, int id, wchar_t *buf, int cch) {
    GetDlgItemTextW(parent, id, buf, cch);
}

void ui_set_text(HWND parent, int id, const wchar_t *text) {
    SetDlgItemTextW(parent, id, text);
}

int ui_get_check(HWND parent, int id) {
    return (int)SendDlgItemMessageW(parent, id, BM_GETCHECK, 0, 0);
}

void ui_set_check(HWND parent, int id, int v) {
    SendDlgItemMessageW(parent, id, BM_SETCHECK, v ? BST_CHECKED : BST_UNCHECKED, 0);
}

void ui_combo_reset(HWND parent, int id) {
    SendDlgItemMessageW(parent, id, CB_RESETCONTENT, 0, 0);
}

void ui_combo_add(HWND parent, int id, const wchar_t *text) {
    SendDlgItemMessageW(parent, id, CB_ADDSTRING, 0, (LPARAM)text);
}

void ui_combo_set(HWND parent, int id, int idx) {
    SendDlgItemMessageW(parent, id, CB_SETCURSEL, idx, 0);
}

int ui_combo_get(HWND parent, int id) {
    return (int)SendDlgItemMessageW(parent, id, CB_GETCURSEL, 0, 0);
}

void ui_enable(HWND parent, int id, int en) {
    EnableWindow(GetDlgItem(parent, id), en ? TRUE : FALSE);
}

void ui_msg(HWND parent, const wchar_t *text, const wchar_t *title, UINT flags) {
    MessageBoxW(parent ? parent : g_owner, text, title, flags);
}

int ui_confirm(HWND parent, const wchar_t *text) {
    return MessageBoxW(parent, text, L"Подтверждение",
                       MB_ICONQUESTION | MB_YESNO | MB_DEFBUTTON2) == IDYES;
}

/* ---------- modal form ---------- */

static LRESULT CALLBACK form_proc(HWND h, UINT m, WPARAM w, LPARAM l) {
    Form *f = (Form *)GetWindowLongPtrW(h, GWLP_USERDATA);
    switch (m) {
    case WM_CLOSE:
        if (f && f->is_modal) { f->done = 1; f->result = 0; return 0; }
        if (f) { f->done = 1; f->result = 0; return 0; }
        DestroyWindow(h);
        return 0;
    case WM_COMMAND: {
        int id = LOWORD(w);
        int code = HIWORD(w);
        if (f && f->on_command) f->on_command(f, id, code);
        return 0;
    }
    case WM_NOTIFY: {
        NMHDR *nh = (NMHDR *)l;
        if (f && f->on_notify) f->on_notify(f, nh);
        return 0;
    }
    case WM_SIZE:
        if (f && f->on_resize) f->on_resize(f, LOWORD(l), HIWORD(l));
        return 0;
    }
    return DefWindowProcW(h, m, w, l);
}

void ui_register_form_class(void) {
    WNDCLASSW wc; memset(&wc, 0, sizeof(wc));
    wc.style = CS_HREDRAW | CS_VREDRAW;
    wc.lpfnWndProc = form_proc;
    wc.hInstance = g_hInst;
    wc.hCursor = LoadCursorW(NULL, (LPCWSTR)IDC_ARROW);
    wc.hbrBackground = (HBRUSH)(COLOR_BTNFACE + 1);
    wc.lpszClassName = L"UchetForm";
    RegisterClassW(&wc);
}

Form *ui_form_new(const wchar_t *title, int w, int h, FormHandlers handlers) {
    Form *f = (Form *)calloc(1, sizeof(Form));
    f->is_modal = 0;
    f->on_command = handlers.on_command;
    f->on_notify = handlers.on_notify;
    f->on_resize = handlers.on_resize;
    f->hwnd = CreateWindowExW(0, L"UchetForm", title,
                              WS_OVERLAPPEDWINDOW | WS_CLIPCHILDREN,
                              CW_USEDEFAULT, CW_USEDEFAULT, w, h, NULL, NULL, g_hInst, NULL);
    SetWindowLongPtrW(f->hwnd, GWLP_USERDATA, (LONG_PTR)f);
    return f;
}

void ui_form_center(Form *f) {
    RECT r; GetWindowRect(f->hwnd, &r);
    int w = r.right - r.left, h = r.bottom - r.top;
    int sw = GetSystemMetrics(SM_CXSCREEN), sh = GetSystemMetrics(SM_CYSCREEN);
    SetWindowPos(f->hwnd, NULL, (sw - w) / 2, (sh - h) / 2, 0, 0, SWP_NOSIZE | SWP_NOZORDER);
}

HWND ui_form_hwnd(Form *f) { return f->hwnd; }

void ui_form_show(Form *f) {
    ShowWindow(f->hwnd, SW_SHOW);
    SetForegroundWindow(f->hwnd);
}

void ui_form_hide(Form *f) { ShowWindow(f->hwnd, SW_HIDE); }

void ui_form_close(Form *f) {
    if (f->is_modal) { f->done = 1; f->result = 0; }
    else { DestroyWindow(f->hwnd); f->hwnd = NULL; }
}

/* Модальное окно: собственная очередь сообщений, после закрытия прячем
   (не уничтожаем), чтобы форму можно было открыть снова. */
int ui_form_modal(Form *f) {
    f->is_modal = 1;
    f->done = 0; f->result = 0;
    ShowWindow(f->hwnd, SW_SHOW);
    SetForegroundWindow(f->hwnd);
    MSG msg;
    while (!f->done && GetMessageW(&msg, NULL, 0, 0) > 0) {
        if (!IsDialogMessageW(f->hwnd, &msg)) {
            TranslateMessage(&msg);
            DispatchMessageW(&msg);
        }
    }
    ShowWindow(f->hwnd, SW_HIDE);
    f->is_modal = 0;
    return f->result;
}

void ui_form_done(Form *f, int result) {
    f->done = 1;
    f->result = result;
}

/* ---------- app ---------- */

void ui_message_loop(void) {
    MSG msg;
    while (GetMessageW(&msg, NULL, 0, 0) > 0) {
        TranslateMessage(&msg);
        DispatchMessageW(&msg);
    }
}

int ui_new_id(void) { return g_next_id++; }

const wchar_t *ui_exe_dir(void) {
    static wchar_t buf[MAX_PATH];
    GetModuleFileNameW(NULL, buf, MAX_PATH);
    wchar_t *p = wcsrchr(buf, L'\\');
    if (p) *p = 0;
    return buf;
}
