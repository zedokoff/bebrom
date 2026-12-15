/* Учет и контроль земельных участков — Win32-версия.
   Повторяет окна и кнопки Delphi-проекта, работает с тем же .mdb через ADO. */
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <commctrl.h>
#include <shellapi.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <wchar.h>

#include "win32.h"
#include "db.h"

/* ---------- идентификаторы ---------- */
enum {
    ID_DISTRICT_FIRST = 2000,       /* +0..+4 */
    ID_BACK = 2100,
    ID_SEARCH_EDIT = 2200, ID_SEARCH_GO, ID_ADD, ID_EDIT, ID_DEL, ID_ALL,
    ID_MENU_RAION = 2300, ID_MENU_HIM, ID_MENU_USERS, ID_MENU_ABOUT, ID_MENU_EXIT,
    ID_FIELDS_BASE = 2400,          /* 300..304 тексты, 310 сохранить, 311 отмена */
    ID_C_KUL = 2500, ID_C_SOST, ID_C_SOBST, ID_C_RAION, ID_ZANYATO,
    ID_GRID = 2600,
    ID_SB_FIELDS = 2700,            /* 500..504 */
    ID_HM_FIELDS = 2800,            /* 600..603 */
};

static Form *fMain, *fDistrict, *fPole, *fAdd, *fHim, *fSobst, *fHimEdit;

static wchar_t g_raion[256] = L"Опытное Поле";
static Rows   *g_rows;      /* текущий список участков */
static Rows   *g_him;
static Rows   *g_sobst;
static int     g_edit_id;   /* 0 = новая запись */

/* ---------- утилиты ---------- */

static const wchar_t *district_key(void) {
    static wchar_t key[128];
    wcsncpy(key, g_raion, 127); key[127] = 0;
    for (wchar_t *p = key; *p; p++)
        if (*p == L'-' || *p == L' ') { *p = 0; break; }
    return key;
}

static void fill_combo(Form *f, int id, int table, int namecol) {
    HWND h = ui_form_hwnd(f);
    ui_combo_reset(h, id);
    int n = db_count(table);
    if (n == 0) { ui_combo_add(h, id, L"(справочник пуст)"); return; }
    for (int i = 0; i < n; i++) {
        const wchar_t *v = db_val(table, i, namecol);
        wchar_t buf[512];
        swprintf(buf, 512, L"%ls", (v && *v) ? v : L"(не задано)");
        ui_combo_add(h, id, buf);
    }
}

static int combo_id(Form *f, int id, int table) {
    int sel = ui_combo_get(ui_form_hwnd(f), id);
    if (sel < 0) return 0;
    return db_id_at(table, sel);
}

static void combo_set_id(Form *f, int id, int table, int value) {
    int n = db_count(table);
    for (int i = 0; i < n; i++)
        if (db_id_at(table, i) == value) { ui_combo_set(ui_form_hwnd(f), id, i); return; }
    if (n > 0) ui_combo_set(ui_form_hwnd(f), id, 0);
}

/* ================= главное окно ================= */

static void menu_raion(void) {
    ui_form_show(fDistrict);
    ui_form_hide(fMain);
}

static void main_cmd(Form *f, int id, int code) {
    (void)code;
    switch (id) {
    case ID_MENU_RAION: menu_raion(); break;
    case ID_MENU_HIM:   ui_form_show(fHim);   ui_form_hide(f); break;
    case ID_MENU_USERS: ui_form_show(fSobst); ui_form_hide(f); break;
    case ID_MENU_ABOUT:
        ui_msg(ui_form_hwnd(f),
               L"Программа \"Учет и контроль земельных участков\".\n\n"
               L"Учет земельных участков, их собственников, культур,\n"
               L"состояния полей и результатов химического анализа.\n\n"
               L"Данные: файл \"Учет и контроль земельных участков.mdb\"\n"
               L"рядом с программой.",
               L"О программе", MB_ICONINFORMATION | MB_OK);
        break;
    case ID_MENU_EXIT: PostQuitMessage(0); break;
    }
}

/* ================= выбор района ================= */

static const wchar_t *g_districts[5] = {
    L"Бирофельд-Александровка", L"Опытное Поле", L"Головино-Надежденское",
    L"Степановка", L"Деметровое-Красивое"
};

static void pole_fill_list(const wchar_t *filter);

static void district_cmd(Form *f, int id, int code) {
    (void)code;
    if (id == ID_BACK) { ui_form_hide(f); ui_form_show(fMain); return; }
    int idx = id - ID_DISTRICT_FIRST;
    if (idx < 0 || idx > 4) return;
    wcsncpy(g_raion, g_districts[idx], 255);
    pole_fill_list(district_key());
    ui_form_hide(f);
    ui_form_show(fPole);
}

/* ================= список участков ================= */

static const wchar_t *COLUMNS[9] = {
    L"Кадастровый номер", L"Номер поля", L"Площадь, кв.м", L"Площадь, га",
    L"Занято", L"Культура", L"Собственник КФХ", L"Состояние", L"Район"
};

static void pole_fill_list(const wchar_t *filter) {
    if (!fPole) return;
    HWND lv = GetDlgItem(ui_form_hwnd(fPole), ID_GRID);
    lv_clear(lv);
    if (g_rows) { rows_free(g_rows); g_rows = NULL; }
    g_rows = db_query_pole(filter);
    if (!g_rows) {
        ui_msg(ui_form_hwnd(fPole), db_error(), L"Ошибка базы", MB_ICONERROR | MB_OK);
        return;
    }
    for (int i = 0; i < rows_count(g_rows); i++) {
        const wchar_t *cells[9];
        for (int c = 0; c < 9; c++) cells[c] = rows_cell(g_rows, i, c + 1);
        lv_add_row(lv, i, cells, 9);
    }
    wchar_t title[512];
    swprintf(title, 512, L"Земельные участки — %ls  (записей: %d)",
             (filter && *filter) ? g_raion : L"все районы", rows_count(g_rows));
    SetWindowTextW(ui_form_hwnd(fPole), title);
}

static void pole_reload(void) { pole_fill_list(district_key()); }

static void open_editor(int is_new);

static void pole_cmd(Form *f, int id, int code) {
    (void)code;
    HWND h = ui_form_hwnd(f);
    switch (id) {
    case ID_BACK: ui_form_hide(f); ui_form_show(fDistrict); return;
    case ID_ALL:  pole_fill_list(L""); return;
    case ID_ADD:  g_edit_id = 0; open_editor(1); return;
    case ID_EDIT: {
        int sel = lv_selected(GetDlgItem(h, ID_GRID));
        if (sel < 0 || !g_rows) { ui_msg(h, L"Выберите запись в списке.", L"Изменение", MB_ICONINFORMATION | MB_OK); return; }
        g_edit_id = _wtoi(rows_cell(g_rows, sel, 0));
        open_editor(0);
        return;
    }
    case ID_DEL: {
        int sel = lv_selected(GetDlgItem(h, ID_GRID));
        if (sel < 0 || !g_rows) { ui_msg(h, L"Выберите запись для удаления.", L"Удаление", MB_ICONINFORMATION | MB_OK); return; }
        if (!ui_confirm(h, L"Удалить выбранную запись?")) return;
        if (db_pole_delete(_wtoi(rows_cell(g_rows, sel, 0)))) pole_reload();
        else ui_msg(h, db_error(), L"Ошибка удаления", MB_ICONERROR | MB_OK);
        return;
    }
    case ID_SEARCH_GO: {
        wchar_t q[256];
        ui_get_text(h, ID_SEARCH_EDIT, q, 256);
        if (!q[0]) { pole_reload(); return; }
        HWND lv = GetDlgItem(h, ID_GRID);
        _wcslwr(q);
        for (int i = 0; i < lv_count(lv); i++) {
            wchar_t buf[512]; buf[0] = 0;
            LVITEMW gi; memset(&gi, 0, sizeof(gi));
            gi.iSubItem = 0; gi.pszText = buf; gi.cchTextMax = 512;
            SendMessageW(lv, LVM_GETITEMTEXTW, (WPARAM)i, (LPARAM)&gi);
            wchar_t low[512]; wcsncpy(low, buf, 511); low[511] = 0; _wcslwr(low);
            if (wcsstr(low, q)) { lv_select(lv, i); return; }
        }
        /* в выбранном районе не нашли - ищем по всем */
        pole_fill_list(L"");
        for (int i = 0; i < lv_count(GetDlgItem(h, ID_GRID)); i++) {
            wchar_t buf[512]; buf[0] = 0;
            LVITEMW gi; memset(&gi, 0, sizeof(gi));
            gi.iSubItem = 0; gi.pszText = buf; gi.cchTextMax = 512;
            SendMessageW(GetDlgItem(h, ID_GRID), LVM_GETITEMTEXTW, (WPARAM)i, (LPARAM)&gi);
            wchar_t low[512]; wcsncpy(low, buf, 511); low[511] = 0; _wcslwr(low);
            if (wcsstr(low, q)) { lv_select(GetDlgItem(h, ID_GRID), i); return; }
        }
        ui_msg(h, L"Запись не найдена.", L"Поиск", MB_ICONINFORMATION | MB_OK);
        return;
    }
    }
}

/* ================= редактор участка ================= */

static void editor_save(Form *f) {
    HWND h = ui_form_hwnd(f);
    wchar_t kad[400] = L"", nom[64] = L"", plk[64] = L"", plg[64] = L"";
    ui_get_text(h, ID_FIELDS_BASE + 0, kad, 400);
    ui_get_text(h, ID_FIELDS_BASE + 1, nom, 64);
    ui_get_text(h, ID_FIELDS_BASE + 2, plk, 64);
    ui_get_text(h, ID_FIELDS_BASE + 3, plg, 64);
    int zan = ui_get_check(h, ID_ZANYATO);
    int kul = combo_id(f, ID_C_KUL, TBL_KULTURA);
    int sos = combo_id(f, ID_C_SOST, TBL_SOSTOINIE);
    int sob = combo_id(f, ID_C_SOBST, TBL_SOBSTVENIK);
    int rai = combo_id(f, ID_C_RAION, TBL_RAION);
    int ok;
    if (g_edit_id)
        ok = db_pole_update(g_edit_id, kad, nom, plk, plg, zan, kul, sob, sos, rai);
    else
        ok = db_pole_insert(kad, nom, plk, plg, zan, kul, sob, sos, rai);
    if (!ok) { ui_msg(h, db_error(), L"Ошибка сохранения", MB_ICONERROR | MB_OK); return; }
    ui_form_done(f, 1);
}

static void editor_cmd(Form *f, int id, int code) {
    (void)code;
    if (id == ID_FIELDS_BASE + 10) { ui_form_done(f, 0); return; }
    if (id == ID_FIELDS_BASE + 11) editor_save(f);
}

static void open_editor(int is_new) {
    HWND h = ui_form_hwnd(fAdd);
    SetWindowTextW(h, is_new ? L"Добавление участка" : L"Изменение участка");
    fill_combo(fAdd, ID_C_KUL, TBL_KULTURA, 1);
    fill_combo(fAdd, ID_C_SOST, TBL_SOSTOINIE, 1);
    fill_combo(fAdd, ID_C_SOBST, TBL_SOBSTVENIK, 1);
    fill_combo(fAdd, ID_C_RAION, TBL_RAION, 1);

    if (is_new) {
        for (int i = 0; i < 4; i++) ui_set_text(h, ID_FIELDS_BASE + i, L"");
        ui_set_check(h, ID_ZANYATO, 0);
        combo_set_id(fAdd, ID_C_KUL, TBL_KULTURA, 0);
        combo_set_id(fAdd, ID_C_SOST, TBL_SOSTOINIE, 0);
        combo_set_id(fAdd, ID_C_SOBST, TBL_SOBSTVENIK, 0);
        combo_set_id(fAdd, ID_C_RAION, TBL_RAION, 0);
    } else {
        int sel = lv_selected(GetDlgItem(ui_form_hwnd(fPole), ID_GRID));
        if (sel < 0 || !g_rows) return;
        for (int i = 0; i < 4; i++) ui_set_text(h, ID_FIELDS_BASE + i, rows_cell(g_rows, sel, i + 1));
        ui_set_check(h, ID_ZANYATO, _wcsicmp(rows_cell(g_rows, sel, 5), L"Да") == 0);
        /* lookup-поля могут вернуться текстом - находим Id по названию */
        combo_set_id(fAdd, ID_C_KUL, TBL_KULTURA,
                     db_find_id(TBL_KULTURA, rows_cell(g_rows, sel, 6)));
        combo_set_id(fAdd, ID_C_SOST, TBL_SOSTOINIE,
                     db_find_id(TBL_SOSTOINIE, rows_cell(g_rows, sel, 8)));
        combo_set_id(fAdd, ID_C_SOBST, TBL_SOBSTVENIK,
                     db_find_id(TBL_SOBSTVENIK, rows_cell(g_rows, sel, 7)));
        combo_set_id(fAdd, ID_C_RAION, TBL_RAION,
                     db_find_id(TBL_RAION, rows_cell(g_rows, sel, 9)));
    }
    if (ui_form_modal(fAdd) == 1) pole_reload();
}

/* ================= химический анализ ================= */

static void him_fill(void) {
    if (!fHim) return;
    HWND lv = GetDlgItem(ui_form_hwnd(fHim), ID_GRID);
    lv_clear(lv);
    if (g_him) { rows_free(g_him); g_him = NULL; }
    g_him = db_him_list();
    for (int i = 0; i < rows_count(g_him); i++) {
        const wchar_t *cells[4] = {
            rows_cell(g_him, i, 1), rows_cell(g_him, i, 2),
            rows_cell(g_him, i, 3), rows_cell(g_him, i, 4)
        };
        lv_add_row(lv, i, cells, 4);
    }
}

static int   g_him_id;

static void himedit_cmd(Form *f, int id, int code) {
    (void)code;
    HWND h = ui_form_hwnd(f);
    if (id == ID_HM_FIELDS + 10) { ui_form_done(f, 0); return; }
    if (id != ID_HM_FIELDS + 11) return;
    wchar_t n[64] = L"", k[400] = L"", a[800] = L"", b[800] = L"";
    ui_get_text(h, ID_HM_FIELDS + 0, n, 64);
    ui_get_text(h, ID_HM_FIELDS + 1, k, 400);
    ui_get_text(h, ID_HM_FIELDS + 2, a, 800);
    ui_get_text(h, ID_HM_FIELDS + 3, b, 800);
    int ok = g_him_id ? db_him_update(g_him_id, n, k, a, b)
                      : db_him_insert(n, k, a, b);
    if (!ok) { ui_msg(h, db_error(), L"Ошибка сохранения", MB_ICONERROR | MB_OK); return; }
    ui_form_done(f, 1);
}

static void him_edit(int is_new) {
    SetWindowTextW(ui_form_hwnd(fHimEdit), is_new ? L"Новая запись анализа" : L"Изменение записи");
    g_him_id = 0;
    HWND h = ui_form_hwnd(fHimEdit);
    if (!is_new) {
        int sel = lv_selected(GetDlgItem(ui_form_hwnd(fHim), ID_GRID));
        if (sel < 0 || !g_him) { ui_msg(ui_form_hwnd(fHim), L"Выберите запись.", L"Изменение", MB_ICONINFORMATION | MB_OK); return; }
        g_him_id = _wtoi(rows_cell(g_him, sel, 0));
        for (int i = 0; i < 4; i++) ui_set_text(h, ID_HM_FIELDS + i, rows_cell(g_him, sel, i + 1));
    } else {
        for (int i = 0; i < 4; i++) ui_set_text(h, ID_HM_FIELDS + i, L"");
    }
    if (ui_form_modal(fHimEdit) == 1) him_fill();
}

static void him_cmd(Form *f, int id, int code) {
    (void)code;
    HWND h = ui_form_hwnd(f);
    switch (id) {
    case ID_BACK: ui_form_hide(f); ui_form_show(fMain); return;
    case ID_ADD:  him_edit(1); return;
    case ID_EDIT: him_edit(0); return;
    case ID_DEL: {
        int sel = lv_selected(GetDlgItem(h, ID_GRID));
        if (sel < 0 || !g_him) { ui_msg(h, L"Выберите запись.", L"Удаление", MB_ICONINFORMATION | MB_OK); return; }
        if (!ui_confirm(h, L"Удалить выбранную запись?")) return;
        if (db_him_delete(_wtoi(rows_cell(g_him, sel, 0)))) him_fill();
        else ui_msg(h, db_error(), L"Ошибка удаления", MB_ICONERROR | MB_OK);
        return;
    }
    }
}

/* ================= собственники ================= */

static void sobst_fill(const wchar_t *filter) {
    if (!fSobst) return;
    HWND lv = GetDlgItem(ui_form_hwnd(fSobst), ID_GRID);
    lv_clear(lv);
    if (g_sobst) { rows_free(g_sobst); g_sobst = NULL; }
    g_sobst = db_rows(TBL_SOBSTVENIK);
    int n = 0;
    for (int i = 0; i < rows_count(g_sobst); i++) {
        const wchar_t *cells[5] = {
            rows_cell(g_sobst, i, 1), rows_cell(g_sobst, i, 2), rows_cell(g_sobst, i, 3),
            rows_cell(g_sobst, i, 4), rows_cell(g_sobst, i, 5)
        };
        if (filter && *filter) {
            wchar_t low[256]; wcsncpy(low, cells[0], 255); low[255] = 0; _wcslwr(low);
            wchar_t q[256]; wcsncpy(q, filter, 255); q[255] = 0; _wcslwr(q);
            if (!wcsstr(low, q)) continue;
        }
        lv_add_row(lv, n++, cells, 5);
    }
}

static Form *g_sbEdit;
static int   g_sb_id;

static void sbedit_cmd(Form *f, int id, int code) {
    (void)code;
    HWND h = ui_form_hwnd(f);
    if (id == ID_SB_FIELDS + 10) { ui_form_done(f, 0); return; }
    if (id != ID_SB_FIELDS + 11) return;
    wchar_t v[5][400];
    for (int i = 0; i < 5; i++) { v[i][0] = 0; ui_get_text(h, ID_SB_FIELDS + i, v[i], 400); }
    int ok = g_sb_id ? db_sobst_update(g_sb_id, v[0], v[1], v[2], v[3], v[4])
                     : db_sobst_insert(v[0], v[1], v[2], v[3], v[4]);
    if (!ok) { ui_msg(h, db_error(), L"Ошибка сохранения", MB_ICONERROR | MB_OK); return; }
    ui_form_done(f, 1);
}

static void sobst_edit(int is_new) {
    SetWindowTextW(ui_form_hwnd(g_sbEdit), is_new ? L"Новый собственник" : L"Изменение собственника");
    g_sb_id = 0;
    HWND h = ui_form_hwnd(g_sbEdit);
    if (!is_new) {
        int sel = lv_selected(GetDlgItem(ui_form_hwnd(fSobst), ID_GRID));
        if (sel < 0 || !g_sobst) { ui_msg(ui_form_hwnd(fSobst), L"Выберите запись.", L"Изменение", MB_ICONINFORMATION | MB_OK); return; }
        /* в списке нет Id - ищем по фамилии и имени */
        wchar_t fam[256], imya[256];
        wcsncpy(fam, rows_cell(g_sobst, sel, 1), 255); fam[255] = 0;
        wcsncpy(imya, rows_cell(g_sobst, sel, 2), 255); imya[255] = 0;
        for (int i = 0; i < rows_count(g_sobst); i++)
            if (!wcscmp(rows_cell(g_sobst, i, 1), fam) && !wcscmp(rows_cell(g_sobst, i, 2), imya)) {
                g_sb_id = _wtoi(rows_cell(g_sobst, i, 0));
                for (int c = 0; c < 5; c++) ui_set_text(h, ID_SB_FIELDS + c, rows_cell(g_sobst, i, c + 1));
                break;
            }
    } else {
        for (int i = 0; i < 5; i++) ui_set_text(h, ID_SB_FIELDS + i, L"");
    }
    if (ui_form_modal(g_sbEdit) == 1) sobst_fill(L"");
}

static void sobst_cmd(Form *f, int id, int code) {
    (void)code;
    HWND h = ui_form_hwnd(f);
    switch (id) {
    case ID_BACK: ui_form_hide(f); ui_form_show(fMain); return;
    case ID_ADD:  sobst_edit(1); return;
    case ID_EDIT: sobst_edit(0); return;
    case ID_SEARCH_GO: {
        wchar_t q[256] = L"";
        ui_get_text(h, ID_SEARCH_EDIT, q, 256);
        sobst_fill(q);
        return;
    }
    case ID_DEL: {
        int sel = lv_selected(GetDlgItem(h, ID_GRID));
        if (sel < 0 || !g_sobst) { ui_msg(h, L"Выберите запись.", L"Удаление", MB_ICONINFORMATION | MB_OK); return; }
        if (!ui_confirm(h, L"Удалить выбранного собственника?")) return;
        wchar_t fam[256], imya[256];
        wcsncpy(fam, rows_cell(g_sobst, sel, 1), 255); fam[255] = 0;
        wcsncpy(imya, rows_cell(g_sobst, sel, 2), 255); imya[255] = 0;
        for (int i = 0; i < rows_count(g_sobst); i++)
            if (!wcscmp(rows_cell(g_sobst, i, 1), fam) && !wcscmp(rows_cell(g_sobst, i, 2), imya)) {
                if (db_sobst_delete(_wtoi(rows_cell(g_sobst, i, 0)))) sobst_fill(L"");
                else ui_msg(h, db_error(), L"Ошибка удаления", MB_ICONERROR | MB_OK);
                break;
            }
        return;
    }
    }
}

/* ================= построение окон ================= */

static Form *build_main(void) {
    Form *f = ui_form_new(L"Учет и контроль земельных участков", 820, 470, (FormHandlers){ main_cmd, 0, 0 });
    HWND h = ui_form_hwnd(f);
    ui_label(h, L"Учет и контроль земельных участков", 28, 22, 500, 26);
    ui_button(h, ID_MENU_RAION, L"Районы", 28, 70, 240, 48);
    ui_button(h, ID_MENU_HIM,   L"Агр. Анализ", 28, 130, 240, 48);
    ui_button(h, ID_MENU_USERS, L"Пользователи", 28, 190, 240, 48);
    ui_button(h, ID_MENU_ABOUT, L"О программе", 28, 250, 240, 48);
    ui_button(h, ID_MENU_EXIT, L"Закрыть", 28, 310, 240, 48);
    ui_label(h, L"Выберите раздел.", 300, 70, 480, 22);
    ui_label(h, L"Данные берутся из файла", 300, 104, 480, 22);
    ui_label(h, L"\"Учет и контроль земельных участков.mdb\",", 300, 126, 490, 22);
    ui_label(h, L"который должен лежать в папке с программой.", 300, 148, 490, 22);
    return f;
}

static Form *build_districts(void) {
    Form *f = ui_form_new(L"Выбор района", 520, 465, (FormHandlers){ district_cmd, 0, 0 });
    HWND h = ui_form_hwnd(f);
    for (int i = 0; i < 5; i++)
        ui_button(h, ID_DISTRICT_FIRST + i, g_districts[i], 24, 20 + i * 62, 456, 50);
    ui_button(h, ID_BACK, L"Назад", 358, 380, 122, 38);
    return f;
}

static Form *build_pole(void) {
    Form *f = ui_form_new(L"Земельные участки", 930, 600, (FormHandlers){ pole_cmd, 0, 0 });
    HWND h = ui_form_hwnd(f);
    ui_label(h, L"Поиск (кадастровый номер):", 8, 18, 190, 20);
    ui_edit(h, ID_SEARCH_EDIT, L"", 200, 14, 190, 24, 0);
    ui_button(h, ID_SEARCH_GO, L"Найти", 396, 13, 78, 26);
    ui_button(h, ID_ADD,  L"Добавить", 492, 13, 92, 26);
    ui_button(h, ID_EDIT, L"Изменить",  590, 13, 92, 26);
    ui_button(h, ID_DEL,  L"Удалить",   688, 13, 92, 26);
    ui_listview(h, ID_GRID, 8, 50, 900, 486);
    HWND lv = GetDlgItem(h, ID_GRID);
    int widths[9] = { 150, 75, 100, 95, 65, 105, 130, 100, 130 };
    for (int i = 0; i < 9; i++) lv_add_column(lv, i, COLUMNS[i], widths[i]);
    ui_button(h, ID_ALL,  L"Все районы", 660, 546, 118, 30);
    ui_button(h, ID_BACK, L"Назад", 786, 546, 118, 30);
    return f;
}

static Form *build_add(void) {
    Form *f = ui_form_new(L"Добавление участка", 560, 430, (FormHandlers){ editor_cmd, 0, 0 });
    HWND h = ui_form_hwnd(f);
    const wchar_t *caps[9] = {
        L"Кадастровый номер", L"Номер поля", L"Площадь, кв.м", L"Площадь, га",
        L"Занято", L"Культура", L"Состояние", L"Собственник КФХ", L"Район"
    };
    /* Кадастровый номер - текст, остаётся обычным полем */
    ui_label(h, caps[0], 16, 23, 170, 20);
    ui_edit(h, ID_FIELDS_BASE + 0, L"", 195, 20, 330, 24, 0);
    /* Номер поля и обе площади в базе - целые числа: ввод только цифр,
       чтобы опечатка не ломала INSERT/UPDATE */
    for (int i = 1; i <= 3; i++) {
        int top = 20 + i * 34;
        ui_label(h, caps[i], 16, top + 3, 170, 20);
        ui_edit_num(h, ID_FIELDS_BASE + i, L"", 195, top, 330, 24);
    }
    ui_label(h, caps[4], 16, 156, 170, 20);
    ui_check(h, ID_ZANYATO, L"Да", 195, 152, 120, 24);
    ui_label(h, caps[5], 16, 190, 170, 20);
    ui_combo(h, ID_C_KUL, 195, 186, 330, 220);
    ui_label(h, caps[6], 16, 224, 170, 20);
    ui_combo(h, ID_C_SOST, 195, 220, 330, 220);
    ui_label(h, caps[7], 16, 258, 170, 20);
    ui_combo(h, ID_C_SOBST, 195, 254, 330, 220);
    ui_label(h, caps[8], 16, 292, 170, 20);
    ui_combo(h, ID_C_RAION, 195, 288, 330, 220);
    ui_button(h, ID_FIELDS_BASE + 11, L"Сохранить", 280, 342, 118, 34);
    ui_button(h, ID_FIELDS_BASE + 10, L"Отмена",  408, 342, 118, 34);
    return f;
}

static Form *build_him(void) {
    Form *f = ui_form_new(L"Химический анализ", 780, 520, (FormHandlers){ him_cmd, 0, 0 });
    HWND h = ui_form_hwnd(f);
    ui_listview(h, ID_GRID, 8, 8, 750, 400);
    HWND lv = GetDlgItem(h, ID_GRID);
    lv_add_column(lv, 0, L"Номер поля", 110);
    lv_add_column(lv, 1, L"Кадастровый номер", 210);
    lv_add_column(lv, 2, L"Химический анализ", 190);
    lv_add_column(lv, 3, L"Заключение", 220);
    ui_button(h, ID_ADD,  L"Добавить", 8, 424, 110, 32);
    ui_button(h, ID_EDIT, L"Изменить", 126, 424, 110, 32);
    ui_button(h, ID_DEL,  L"Удалить",  244, 424, 110, 32);
    ui_button(h, ID_BACK, L"Назад",    648, 424, 110, 32);
    return f;
}

static Form *build_himedit(void) {
    Form *f = ui_form_new(L"Запись анализа", 540, 300, (FormHandlers){ himedit_cmd, 0, 0 });
    HWND h = ui_form_hwnd(f);
    const wchar_t *caps[4] = { L"Номер поля", L"Кадастровый номер", L"Химический анализ", L"Заключение" };
    /* Номер поля в базе - целое число: разрешаем только цифры,
       чтобы "5а"/"поле 5" не ломали INSERT */
    ui_label(h, caps[0], 16, 24, 160, 20);
    ui_edit_num(h, ID_HM_FIELDS + 0, L"", 185, 20, 330, 26);
    for (int i = 1; i < 4; i++) {
        int top = 20 + i * 38;
        ui_label(h, caps[i], 16, top + 4, 160, 20);
        ui_edit(h, ID_HM_FIELDS + i, L"", 185, top, 330, 26, 0);
    }
    ui_label(h, L"Поле должно уже быть в списке участков. Достаточно ввести номер поля "
                L"или кадастровый номер - второе значение подставится само.",
             16, 168, 500, 40);
    ui_button(h, ID_HM_FIELDS + 11, L"Сохранить", 285, 216, 115, 32);
    ui_button(h, ID_HM_FIELDS + 10, L"Отмена",   410, 216, 115, 32);
    return f;
}

static Form *build_sobst(void) {
    Form *f = ui_form_new(L"Собственники КФХ", 780, 520, (FormHandlers){ sobst_cmd, 0, 0 });
    HWND h = ui_form_hwnd(f);
    ui_listview(h, ID_GRID, 8, 8, 750, 380);
    HWND lv = GetDlgItem(h, ID_GRID);
    lv_add_column(lv, 0, L"Фамилия", 150);
    lv_add_column(lv, 1, L"Имя", 130);
    lv_add_column(lv, 2, L"Отчество", 150);
    lv_add_column(lv, 3, L"Телефон", 140);
    lv_add_column(lv, 4, L"Организация", 170);
    ui_label(h, L"Поиск по фамилии:", 8, 404, 130, 20);
    ui_edit(h, ID_SEARCH_EDIT, L"", 145, 400, 200, 24, 0);
    ui_button(h, ID_SEARCH_GO, L"Найти", 353, 399, 80, 26);
    ui_button(h, ID_ADD,  L"Добавить", 8, 440, 110, 32);
    ui_button(h, ID_EDIT, L"Изменить", 126, 440, 110, 32);
    ui_button(h, ID_DEL,  L"Удалить",  244, 440, 110, 32);
    ui_button(h, ID_BACK, L"Назад",    648, 440, 110, 32);
    return f;
}

static Form *build_sbedit(void) {
    Form *f = ui_form_new(L"Собственник", 540, 380, (FormHandlers){ sbedit_cmd, 0, 0 });
    HWND h = ui_form_hwnd(f);
    const wchar_t *caps[5] = { L"Фамилия", L"Имя", L"Отчество", L"Телефон", L"Организация" };
    for (int i = 0; i < 5; i++) {
        int top = 20 + i * 38;
        ui_label(h, caps[i], 16, top + 4, 140, 20);
        ui_edit(h, ID_SB_FIELDS + i, L"", 165, top, 350, 26, 0);
    }
    ui_button(h, ID_SB_FIELDS + 11, L"Сохранить", 285, 296, 115, 32);
    ui_button(h, ID_SB_FIELDS + 10, L"Отмена",   410, 296, 115, 32);
    return f;
}

/* ================= запуск ================= */

int WINAPI wWinMain(HINSTANCE hInst, HINSTANCE hPrev, LPWSTR cmd, int show) {
    (void)hPrev; (void)cmd; (void)show;
    ui_init(hInst);
    ui_create_owner();
    ui_register_form_class();

    wchar_t mdb[MAX_PATH];
    swprintf(mdb, MAX_PATH, L"%ls\\Учет и контроль земельных участков.mdb", ui_exe_dir());
    if (!db_open(mdb)) {
        wchar_t msg[2600];
        swprintf(msg, 2600, L"%ls\n\nПрограмма запустится, но списки будут пустыми.", db_error());
        ui_msg(NULL, msg, L"База данных", MB_ICONWARNING | MB_OK);
    }

    fMain     = build_main();
    fDistrict = build_districts();
    fPole     = build_pole();
    fAdd      = build_add();
    fHim      = build_him();
    fHimEdit  = build_himedit();
    fSobst    = build_sobst();
    g_sbEdit  = build_sbedit();

    /* модальные редакторы - сразу закрытые окна */
    ui_form_center(fMain);
    ui_form_show(fMain);

    him_fill();
    sobst_fill(L"");
    pole_fill_list(district_key());

    ui_message_loop();
    db_close();
    return 0;
}
