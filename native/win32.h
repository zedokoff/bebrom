#ifndef WIN32_UI_H
#define WIN32_UI_H
#include <windows.h>
#include <wchar.h>

typedef struct Form Form;

typedef void (*FormCommand)(Form *f, int id, int code);
typedef void (*FormNotify)(Form *f, NMHDR *nh);
typedef void (*FormResize)(Form *f, int w, int h);

struct Form {
    HWND hwnd;
    int  done;
    int  result;
    int  is_modal;
    FormCommand on_command;
    FormNotify  on_notify;
    FormResize  on_resize;
};

typedef struct {
    FormCommand on_command;
    FormNotify  on_notify;
    FormResize  on_resize;
} FormHandlers;

void ui_init(HINSTANCE hInst);
void ui_create_owner(void);
void ui_register_form_class(void);
void ui_message_loop(void);
HFONT ui_font(void);
int   ui_new_id(void);
const wchar_t *ui_exe_dir(void);

void ui_label(HWND parent, const wchar_t *text, int x, int y, int w, int h);
void ui_edit(HWND parent, int id, const wchar_t *text, int x, int y, int w, int h, int multiline);
void ui_edit_num(HWND parent, int id, const wchar_t *text, int x, int y, int w, int h);
void ui_button(HWND parent, int id, const wchar_t *text, int x, int y, int w, int h);
void ui_check(HWND parent, int id, const wchar_t *text, int x, int y, int w, int h);
void ui_combo(HWND parent, int id, int x, int y, int w, int h);
void ui_listview(HWND parent, int id, int x, int y, int w, int h);

void lv_add_column(HWND lv, int idx, const wchar_t *title, int width);
void lv_clear(HWND lv);
int  lv_count(HWND lv);
void lv_add_row(HWND lv, int row, const wchar_t **cells, int n);
int  lv_selected(HWND lv);
void lv_select(HWND lv, int row);

void ui_get_text(HWND parent, int id, wchar_t *buf, int cch);
void ui_set_text(HWND parent, int id, const wchar_t *text);
int  ui_get_check(HWND parent, int id);
void ui_set_check(HWND parent, int id, int v);
void ui_combo_reset(HWND parent, int id);
void ui_combo_add(HWND parent, int id, const wchar_t *text);
void ui_combo_set(HWND parent, int id, int idx);
int  ui_combo_get(HWND parent, int id);
void ui_enable(HWND parent, int id, int en);
void ui_msg(HWND parent, const wchar_t *text, const wchar_t *title, UINT flags);
int  ui_confirm(HWND parent, const wchar_t *text);

Form *ui_form_new(const wchar_t *title, int w, int h, FormHandlers handlers);
void  ui_form_center(Form *f);
HWND  ui_form_hwnd(Form *f);
void  ui_form_show(Form *f);
void  ui_form_hide(Form *f);
void  ui_form_close(Form *f);
int   ui_form_modal(Form *f);
void  ui_form_done(Form *f, int result);

#endif
