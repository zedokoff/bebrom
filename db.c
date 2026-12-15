/* ADO-доступ к .mdb через OLE Automation.
   Схема и запрос повторяют Delphi-версию (Dm.pas, ZaprosSQL). */
#define _WIN32_DCOM
#include <windows.h>
#include <oleauto.h>
#include <ole2.h>

#ifndef IDispatch_AddRef
#define IDispatch_AddRef(p) ((p)->lpVtbl->AddRef(p))
#define IDispatch_Release(p) ((p)->lpVtbl->Release(p))
#define IDispatch_GetIDsOfNames(p, riid, names, cNames, lcid, ids) ((p)->lpVtbl->GetIDsOfNames(p, riid, names, cNames, lcid, ids))
#define IDispatch_Invoke(p, id, riid, lcid, flags, dp, res, exc, argErr) ((p)->lpVtbl->Invoke(p, id, riid, lcid, flags, dp, res, exc, argErr))
#endif
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <wchar.h>

#include "db.h"

static const wchar_t *g_tables[TBL_COUNT] = {
    L"Информацыя о поле", L"Культура", L"Районы",
    L"Собственик КФХ", L"Состояние", L"Химический Анализ"
};

static IDispatch *g_conn;
static wchar_t g_err[1024];
static wchar_t g_path[MAX_PATH];

struct Rows { int nrows, ncols; wchar_t **cells; };

/* ---------- OLE helpers ---------- */

static void set_err(const wchar_t *what, HRESULT hr) {
    swprintf(g_err, 1024, L"%ls (код 0x%08X)", what, (unsigned)hr);
}

/* В vinvoke передаём EXCEPINFO, чтобы при ошибке Invoke (например,
   при сбое SQL-запроса Jet) вытащить настоящий текст ошибки ADO
   вместо безликого «код 0x80020009». */
static HRESULT vinvoke(IDispatch *d, const wchar_t *name, WORD flags,
                       VARIANT *args, int nargs, VARIANT *out) {
    DISPID id;
    OLECHAR *nm = (OLECHAR *)name;
    HRESULT hr = IDispatch_GetIDsOfNames(d, &IID_NULL, &nm, 1, LOCALE_USER_DEFAULT, &id);
    if (FAILED(hr)) return hr;
    DISPPARAMS dp; memset(&dp, 0, sizeof(dp));
    dp.rgvarg = args; dp.cArgs = nargs;
    if (flags & DISPATCH_PROPERTYPUT) { dp.rgdispidNamedArgs = &id; dp.cNamedArgs = 1; }
    VARIANT res; VariantInit(&res);
    EXCEPINFO exc; memset(&exc, 0, sizeof(exc));
    hr = IDispatch_Invoke(d, id, &IID_NULL, LOCALE_USER_DEFAULT, flags, &dp, &res, &exc, NULL);
    if (SUCCEEDED(hr)) { if (out) *out = res; else VariantClear(&res); }
    else {
        if (exc.bstrDescription)
            swprintf(g_err, 1024, L"%ls: %ls (код 0x%08X)", name,
                     exc.bstrDescription, (unsigned)hr);
        else
            set_err(name, hr);
        SysFreeString(exc.bstrDescription);
        VariantClear(&res);
    }
    return hr;
}

static HRESULT vget(IDispatch *d, const wchar_t *n, VARIANT *out) {
    return vinvoke(d, n, DISPATCH_PROPERTYGET, NULL, 0, out);
}
static HRESULT vmcall(IDispatch *d, const wchar_t *n, VARIANT *a, int c, VARIANT *out) {
    return vinvoke(d, n, DISPATCH_METHOD, a, c, out);
}

static wchar_t *var_to_str(const VARIANT *v) {
    wchar_t *s; VARIANT tmp; VariantInit(&tmp);
    switch (v->vt) {
    case VT_NULL: case VT_EMPTY: return _wcsdup(L"");
    case VT_BSTR: return _wcsdup(v->bstrVal ? v->bstrVal : L"");
    case VT_BOOL: return _wcsdup(v->boolVal ? L"Да" : L"Нет");
    case VT_I4:
        s = (wchar_t *)malloc(32); swprintf(s, 16, L"%ld", v->lVal); return s;
    case VT_I2:
        s = (wchar_t *)malloc(32); swprintf(s, 16, L"%d", v->iVal); return s;
    case VT_UI4:
        s = (wchar_t *)malloc(32); swprintf(s, 16, L"%lu", (unsigned long)v->ulVal); return s;
    case VT_R8:
        s = (wchar_t *)malloc(64); swprintf(s, 32, L"%g", v->dblVal); return s;
    default: break;
    }
    if (FAILED(VariantChangeType(&tmp, (VARIANT *)v, 0, VT_BSTR))) { VariantClear(&tmp); return _wcsdup(L""); }
    s = _wcsdup(tmp.bstrVal ? tmp.bstrVal : L"");
    VariantClear(&tmp);
    return s;
}

/* ---------- connection ---------- */

static int ensure_connected(void) {
    if (g_conn) return 1;
    CLSID clsid;
    HRESULT hr = CLSIDFromProgID(L"ADODB.Connection", &clsid);
    if (FAILED(hr)) { set_err(L"Компонент ADO (ADODB.Connection) не зарегистрирован", hr); return 0; }
    hr = CoCreateInstance(&clsid, NULL, CLSCTX_INPROC_SERVER | CLSCTX_LOCAL_SERVER,
                          &IID_IDispatch, (void **)&g_conn);
    if (FAILED(hr)) { set_err(L"Не удалось создать ADODB.Connection", hr); return 0; }

    FILE *fp = _wfopen(g_path, L"rb");
    if (!fp) { swprintf(g_err, 1024, L"Файл базы не найден:\n%ls", g_path); return 0; }
    fclose(fp);

    wchar_t cs[2048];
    swprintf(cs, 2048, L"Provider=Microsoft.Jet.OLEDB.4.0;Data Source=%ls;", g_path);
    VARIANT v; VariantInit(&v); v.vt = VT_BSTR; v.bstrVal = SysAllocString(cs);
    VARIANT a[1]; a[0] = v;
    hr = vmcall(g_conn, L"Open", a, 1, NULL);
    SysFreeString(v.bstrVal);
    if (FAILED(hr)) {
        swprintf(g_err, 1024, L"Не удалось открыть базу:\n%ls\n\nПроверьте, что установлен "
                 L"Microsoft Jet 4.0 (или Access Database Engine).", g_path);
        return 0;
    }
    return 1;
}

int db_open(const wchar_t *mdb_path) {
    wcsncpy(g_path, mdb_path, MAX_PATH - 1);
    g_path[MAX_PATH - 1] = 0;
    return ensure_connected();
}

void db_close(void) {
    if (g_conn) { vmcall(g_conn, L"Close", NULL, 0, NULL); IDispatch_Release(g_conn); g_conn = NULL; }
}

const wchar_t *db_error(void) { return g_err; }
const wchar_t *db_path(void) { return g_path; }

/* ---------- recordset ---------- */

static IDispatch *exec_sql(const wchar_t *sql) {
    if (!ensure_connected()) return NULL;
    VARIANT vs; VariantInit(&vs); vs.vt = VT_BSTR; vs.bstrVal = SysAllocString(sql);
    VARIANT a[1]; a[0] = vs;
    VARIANT res; VariantInit(&res);
    HRESULT hr = vmcall(g_conn, L"Execute", a, 1, &res);
    SysFreeString(vs.bstrVal);
    /* при сбое vinvoke уже положил в g_err настоящий текст ошибки ADO
       (из EXCEPINFO), его не перезаписываем */
    if (FAILED(hr)) { VariantClear(&res); return NULL; }
    IDispatch *rs = res.pdispVal;
    if (rs) IDispatch_AddRef(rs);
    VariantClear(&res);
    return rs;
}

static IDispatch *rs_fields(IDispatch *rs) {
    VARIANT v; VariantInit(&v);
    if (FAILED(vget(rs, L"Fields", &v))) return NULL;
    IDispatch *f = v.pdispVal;
    VariantClear(&v);
    return f;
}

static int fields_count(IDispatch *fields) {
    VARIANT v; VariantInit(&v);
    int n = 0;
    if (SUCCEEDED(vget(fields, L"Count", &v)) && v.vt == VT_I4) n = v.lVal;
    VariantClear(&v);
    return n;
}

static IDispatch *field_item(IDispatch *fields, int i) {
    VARIANT idx; VariantInit(&idx); idx.vt = VT_I4; idx.lVal = i;
    VARIANT a[1]; a[0] = idx;
    VARIANT out; VariantInit(&out);
    if (FAILED(vinvoke(fields, L"Item", DISPATCH_PROPERTYGET, a, 1, &out))) return NULL;
    IDispatch *f = out.pdispVal;
    VariantClear(&out);
    return f;
}

static int rs_eof(IDispatch *rs) {
    VARIANT v; VariantInit(&v);
    int eof = 1;
    if (SUCCEEDED(vget(rs, L"EOF", &v)) && v.vt == VT_BOOL) eof = v.boolVal;
    VariantClear(&v);
    return eof;
}

static Rows *read_all(const wchar_t *sql, int force_cols) {
    IDispatch *rs = exec_sql(sql);
    if (!rs) return NULL;
    IDispatch *fields = rs_fields(rs);
    int ncols = fields ? fields_count(fields) : 0;
    if (force_cols > 0 && ncols <= 0) ncols = force_cols;
    Rows *r = (Rows *)calloc(1, sizeof(Rows));
    r->ncols = ncols;
    int cap = 64;
    r->cells = (wchar_t **)calloc((size_t)cap * (ncols ? ncols : 1), sizeof(wchar_t *));
    while (!rs_eof(rs)) {
        if (r->nrows == cap) {
            cap *= 2;
            r->cells = (wchar_t **)realloc(r->cells, (size_t)cap * ncols * sizeof(wchar_t *));
        }
        for (int c = 0; c < ncols; c++) {
            wchar_t *text = _wcsdup(L"");
            IDispatch *fld = fields ? field_item(fields, c) : NULL;
            if (fld) {
                VARIANT vv; VariantInit(&vv);
                if (SUCCEEDED(vget(fld, L"Value", &vv))) {
                    free(text); text = var_to_str(&vv);
                }
                VariantClear(&vv);
                IDispatch_Release(fld);
            }
            r->cells[r->nrows * ncols + c] = text;
        }
        r->nrows++;
        vmcall(rs, L"MoveNext", NULL, 0, NULL);
    }
    if (fields) IDispatch_Release(fields);
    vmcall(rs, L"Close", NULL, 0, NULL);
    IDispatch_Release(rs);
    return r;
}

void rows_free(Rows *r) {
    if (!r) return;
    for (int i = 0; i < r->nrows * r->ncols; i++) free(r->cells[i]);
    free(r->cells);
    free(r);
}
int rows_count(Rows *r) { return r ? r->nrows : 0; }
int rows_cols(Rows *r) { return r ? r->ncols : 0; }
const wchar_t *rows_cell(Rows *r, int row, int col) {
    if (!r || row < 0 || row >= r->nrows || col < 0 || col >= r->ncols) return L"";
    return r->cells[row * r->ncols + col];
}

/* ---------- SQL-запрос списка участков ---------- */

static const wchar_t *ZAPROS_SQL =
    L"SELECT [Информацыя о поле].Id_Поля, [Информацыя о поле].Кадастровый_номер, "
    L"[Информацыя о поле].Номер_поля, [Информацыя о поле].Площадь_Sкм2, "
    L"[Информацыя о поле].Площадь_Sга, [Информацыя о поле].Занято, "
    L"Культура.Название_Культуры AS Культура, "
    L"[Собственик КФХ].Организацыя AS Собственик_КФХ, "
    L"Состояние.Название_состояние AS Состояние, "
    L"Районы.Районы AS Районы_Биробиджана, "
    L"Районы.[Населеный пункт] AS Населеный_пункт "
    L"FROM ((([Информацыя о поле] "
    L"LEFT JOIN Культура ON [Информацыя о поле].Культура = Культура.Id_Культуры) "
    L"LEFT JOIN [Собственик КФХ] ON [Информацыя о поле].Собственик_КФХ = [Собственик КФХ].Id_СобственикКФХ) "
    L"LEFT JOIN Состояние ON [Информацыя о поле].Состояние = Состояние.Id_Состояние) "
    L"LEFT JOIN Районы ON [Информацыя о поле].Районы_Биробиджана = Районы.Id_района";

/* 11 колонок; фильтр по району - на клиенте (как в Delphi-версии) */
Rows *db_query_pole(const wchar_t *filter) {
    Rows *all = read_all(ZAPROS_SQL, 11);
    if (!all) return NULL;
    if (!filter || !*filter) return all;
    Rows *out = (Rows *)calloc(1, sizeof(Rows));
    out->ncols = all->ncols;
    out->cells = (wchar_t **)calloc((size_t)(all->nrows + 1) * all->ncols, sizeof(wchar_t *));
    for (int i = 0; i < all->nrows; i++) {
        const wchar_t *np = rows_cell(all, i, 10);  /* Населеный_пункт */
        const wchar_t *rn = rows_cell(all, i, 9);   /* Районы */
        int hit = 0;
        if (np && *np && wcsstr(np, filter) == np) hit = 1;
        if (!hit && rn && *rn && wcsstr(rn, filter) == rn) hit = 1;
        if (hit) {
            for (int c = 0; c < all->ncols; c++)
                out->cells[out->nrows * out->ncols + c] = _wcsdup(rows_cell(all, i, c));
            out->nrows++;
        }
    }
    rows_free(all);
    return out;
}

/* ---------- таблицы-справочники ---------- */

static Rows *cache[TBL_COUNT];

void db_cache_drop(int table) {
    if (table < 0 || table >= TBL_COUNT) return;
    if (cache[table]) { rows_free(cache[table]); cache[table] = NULL; }
}

static Rows *table_rows(int table) {
    if (table < 0 || table >= TBL_COUNT) return NULL;
    if (!cache[table]) {
        wchar_t sql[256];
        swprintf(sql, 256, L"SELECT * FROM [%ls]", g_tables[table]);
        cache[table] = read_all(sql, 0);
    }
    return cache[table];
}

Rows *db_rows(int table) { return table_rows(table); }

int db_count(int table) {
    Rows *r = table_rows(table);
    return r ? r->nrows : 0;
}

const wchar_t *db_val(int table, int row, int col) {
    Rows *r = table_rows(table);
    if (!r || row < 0 || row >= r->nrows) return L"";
    int c = col;
    if (c >= r->ncols) c = r->ncols - 1;
    return r->cells[row * r->ncols + c];
}

int db_id_at(int table, int row) {
    return _wtoi(db_val(table, row, 0));
}

/* id по отображаемому значению (на случай, если ADO вернул текст lookup-поля) */
int db_find_id(int table, const wchar_t *text) {
    if (!text || !*text) return 0;
    int n = db_count(table);
    for (int i = 0; i < n; i++) {
        if (!_wcsicmp(db_val(table, i, 1), text)) return db_id_at(table, i);
    }
    int asint = _wtoi(text);
    if (asint) return asint;
    return 0;
}

/* ---------- запись ---------- */

static void esc(wchar_t *out, size_t cch, const wchar_t *in) {
    size_t j = 0;
    if (!in) in = L"";
    for (size_t i = 0; in[i] && j + 2 < cch; i++) {
        out[j++] = in[i];
        if (in[i] == L'\'') out[j++] = L'\'';
    }
    out[j] = 0;
}

static int run(const wchar_t *sql, int table_to_drop) {
    IDispatch *rs = exec_sql(sql);
    if (!rs) return 0;
    vmcall(rs, L"Close", NULL, 0, NULL);
    IDispatch_Release(rs);
    db_cache_drop(table_to_drop);
    return 1;
}

/* ---------- валидация числовых полей ---------- */

/* Номер_Поля, Площадь_Sкм2 и Площадь_Sга в базе - целые числа (LONG).
   Раньше их текст подставлялся в SQL без кавычек и без проверки, и любая
   опечатка ("5а", "поле 5", "13 ") ломала INSERT/UPDATE с малопонятной
   ошибкой Jet. Теперь проверяем до отправки в базу. */
static int int_field_ok(const wchar_t *text) {
    if (!text || !*text) return 1;                 /* пусто = Null, допустимо */
    const wchar_t *s = text;
    while (*s == L' ' || *s == L'\t') s++;         /* пропускаем пробелы слева */
    if (*s == L'-' || *s == L'+') s++;             /* знак допустим */
    const wchar_t *d = s;
    while (*d >= L'0' && *d <= L'9') d++;          /* сами цифры */
    if (d == s) return 0;                          /* нет ни одной цифры */
    while (*d == L' ' || *d == L'\t') d++;         /* допускаем пробелы справа */
    return *d == 0;
}

/* Проверить, что числовое поле - целое число; при ошибке положить
   в g_err понятное сообщение и вернуть 0. */
static int check_int_fields(const wchar_t *nomer, const wchar_t *what) {
    if (int_field_ok(nomer)) return 1;
    swprintf(g_err, 1024,
        L"%ls должно быть целым числом (например, 13).\n"
        L"Вы ввели: «%ls».", what, nomer ? nomer : L"");
    return 0;
}

int db_pole_insert(const wchar_t *kad, const wchar_t *nomer, const wchar_t *pl_km,
                   const wchar_t *pl_ga, int zanyato, int kul, int sobst, int sost, int raion) {
    if (!check_int_fields(nomer, L"Номер поля") ||
        !check_int_fields(pl_km, L"Площадь, кв.м") ||
        !check_int_fields(pl_ga, L"Площадь, га")) return 0;
    wchar_t k[400], n[400], a[400], b[400], sql[2600];
    esc(k, 400, kad); esc(n, 400, nomer); esc(a, 400, pl_km); esc(b, 400, pl_ga);
    swprintf(sql, 2600,
        L"INSERT INTO [Информацыя о поле] (Кадастровый_номер, Номер_поля, Площадь_Sкм2, "
        L"Площадь_Sга, Занято, Культура, Собственик_КФХ, Состояние, Районы_Биробиджана) "
        L"VALUES ('%ls', %ls, %ls, %ls, %d, %d, %d, %d, %d)",
        k, (*n ? n : L"Null"), (*a ? a : L"Null"), (*b ? b : L"Null"),
        zanyato ? -1 : 0, kul, sobst, sost, raion);
    return run(sql, TBL_POLE);
}

int db_pole_update(int id, const wchar_t *kad, const wchar_t *nomer, const wchar_t *pl_km,
                   const wchar_t *pl_ga, int zanyato, int kul, int sobst, int sost, int raion) {
    if (!check_int_fields(nomer, L"Номер поля") ||
        !check_int_fields(pl_km, L"Площадь, кв.м") ||
        !check_int_fields(pl_ga, L"Площадь, га")) return 0;
    wchar_t k[400], n[400], a[400], b[400], sql[2600];
    esc(k, 400, kad); esc(n, 400, nomer); esc(a, 400, pl_km); esc(b, 400, pl_ga);
    swprintf(sql, 2600,
        L"UPDATE [Информацыя о поле] SET Кадастровый_номер='%ls', Номер_поля=%ls, "
        L"Площадь_Sкм2=%ls, Площадь_Sга=%ls, Занято=%d, Культура=%d, Собственик_КФХ=%d, "
        L"Состояние=%d, Районы_Биробиджана=%d WHERE Id_Поля=%d",
        k, (*n ? n : L"Null"), (*a ? a : L"Null"), (*b ? b : L"Null"),
        zanyato ? -1 : 0, kul, sobst, sost, raion, id);
    return run(sql, TBL_POLE);
}

int db_pole_delete(int id) {
    wchar_t sql[512];
    swprintf(sql, 512, L"DELETE FROM [Информацыя о поле] WHERE Id_Поля=%d", id);
    return run(sql, TBL_POLE);
}

/* ---------- химический анализ ----------
   Причина ошибки «Невозможно добавление или изменение записи. Для обеспечения
   целостности данных необходимо наличие связанной записи в таблице
   'Информацыя о поле'»:
   в базе настроена связь  [Химический Анализ].Номер_Поля -> [Информацыя о поле].Id_Поля.
   Раньше введённое пользователем число (например, 21) отправлялось в INSERT как есть,
   а поля с таким Id в таблице участков не было - Jet отклонял запись.
   Теперь перед записью мы ищем участок в таблице [Информацыя о поле]
   (по кадастровому номеру и/или по номеру поля), берём его настоящий Id_Поля
   и кадастровый номер, а если участка нет - показываем понятное сообщение. */

static void trim_copy(wchar_t *out, size_t cch, const wchar_t *in) {
    size_t n;
    if (!in) in = L"";
    while (*in == L' ' || *in == L'\t') in++;
    wcsncpy(out, in, cch - 1);
    out[cch - 1] = 0;
    n = wcslen(out);
    while (n > 0 && (out[n - 1] == L' ' || out[n - 1] == L'\t')) out[--n] = 0;
}

/* Найти участок. Возвращает 1 и заполняет *pole_id / kad_out, иначе 0 и g_err. */
static int resolve_pole(const wchar_t *nomer, const wchar_t *kad,
                        int *pole_id, wchar_t *kad_out, size_t kad_cch) {
    wchar_t n[64], k[400];
    int have_n, have_k, i, cnt, hit = -1, hit_k = -1, hit_n = -1, n_matches = 0;
    int want_n = 0;
    Rows *all;

    trim_copy(n, 64, nomer);
    trim_copy(k, 400, kad);
    have_n = (*n != 0);
    have_k = (*k != 0);
    if (have_n) want_n = _wtoi(n);

    if (!have_n && !have_k) {
        swprintf(g_err, 1024, L"Укажите номер поля или кадастровый номер участка.");
        return 0;
    }

    /* Id_Поля, Кадастровый_номер, Номер_поля */
    all = read_all(L"SELECT Id_Поля, Кадастровый_номер, Номер_поля FROM [Информацыя о поле]", 3);
    if (!all) return 0;   /* g_err уже заполнен */
    cnt = all->nrows;

    for (i = 0; i < cnt; i++) {
        wchar_t rk[400];
        const wchar_t *rn = rows_cell(all, i, 2);
        int kad_ok = 0, num_ok = 0;
        trim_copy(rk, 400, rows_cell(all, i, 1));
        if (have_k && *rk && !_wcsicmp(rk, k)) kad_ok = 1;
        if (have_n && rn && *rn && _wtoi(rn) == want_n) num_ok = 1;
        if (kad_ok && hit_k < 0) hit_k = i;
        if (num_ok) { n_matches++; if (hit_n < 0) hit_n = i; }
        if ((!have_k || kad_ok) && (!have_n || num_ok) && hit < 0) hit = i;
    }

    if (hit < 0) {
        if (have_k && hit_k >= 0 && have_n) {
            swprintf(g_err, 1024,
                L"Кадастровый номер «%ls» относится к полю № %ls, а не к полю № %ls.\n"
                L"Исправьте номер поля или кадастровый номер.",
                k, rows_cell(all, hit_k, 2), n);
        } else if (have_k && hit_k < 0 && !have_n) {
            swprintf(g_err, 1024,
                L"Участок с кадастровым номером «%ls» не найден в таблице "
                L"«Информацыя о поле».\nСначала добавьте участок в списке полей "
                L"(Районы), затем вносите анализ.", k);
        } else if (have_n && hit_n < 0 && !have_k) {
            swprintf(g_err, 1024,
                L"Поле № %ls не найдено в таблице «Информацыя о поле».\n"
                L"Сначала добавьте участок в списке полей (Районы), "
                L"затем вносите анализ.", n);
        } else if (have_n && hit_n >= 0 && have_k) {
            swprintf(g_err, 1024,
                L"Поле № %ls есть, но его кадастровый номер «%ls», а не «%ls».\n"
                L"Исправьте кадастровый номер или оставьте его пустым.",
                n, rows_cell(all, hit_n, 1), k);
        } else {
            swprintf(g_err, 1024,
                L"Участок (поле № %ls, кадастровый номер «%ls») не найден в таблице "
                L"«Информацыя о поле».\nСначала добавьте участок в списке полей "
                L"(Районы), затем вносите анализ.", n, k);
        }
        rows_free(all);
        return 0;
    }

    /* один номер поля встречается у нескольких участков, а кадастровый не указан */
    if (!have_k && n_matches > 1) {
        swprintf(g_err, 1024,
            L"Поле с номером %ls встречается у нескольких участков.\n"
            L"Укажите ещё и кадастровый номер.", n);
        rows_free(all);
        return 0;
    }

    *pole_id = _wtoi(rows_cell(all, hit, 0));
    trim_copy(kad_out, kad_cch, rows_cell(all, hit, 1));
    rows_free(all);
    return 1;
}

/* Список анализов для таблицы: 0 Id, 1 номер поля (как в списке участков),
   2 кадастровый номер, 3 химический анализ, 4 заключение.
   Результат принадлежит вызывающему (освобождать rows_free). */
Rows *db_him_list(void) {
    return read_all(
        L"SELECT a.Id_ХимАнализ, p.Номер_поля, a.Кадастровый_номер, a.Хим_анализ, a.Заключение "
        L"FROM [Химический Анализ] AS a LEFT JOIN [Информацыя о поле] AS p "
        L"ON a.Номер_Поля = p.Id_Поля ORDER BY a.Id_ХимАнализ", 5);
}

int db_him_insert(const wchar_t *nomer, const wchar_t *kad, const wchar_t *him, const wchar_t *zakl) {
    wchar_t k[400], h[800], z[800], sql[3000];
    wchar_t kad_real[400];
    int pole_id = 0;
    if (!check_int_fields(nomer, L"Номер поля")) return 0;
    if (!resolve_pole(nomer, kad, &pole_id, kad_real, 400)) return 0;
    esc(k, 400, kad_real); esc(h, 800, him); esc(z, 800, zakl);
    swprintf(sql, 3000,
        L"INSERT INTO [Химический Анализ] (Номер_Поля, Кадастровый_номер, Хим_анализ, Заключение) "
        L"VALUES (%d, '%ls', '%ls', '%ls')", pole_id, k, h, z);
    return run(sql, TBL_HIM);
}

int db_him_update(int id, const wchar_t *nomer, const wchar_t *kad, const wchar_t *him, const wchar_t *zakl) {
    wchar_t k[400], h[800], z[800], sql[3000];
    wchar_t kad_real[400];
    int pole_id = 0;
    if (!check_int_fields(nomer, L"Номер поля")) return 0;
    if (!resolve_pole(nomer, kad, &pole_id, kad_real, 400)) return 0;
    esc(k, 400, kad_real); esc(h, 800, him); esc(z, 800, zakl);
    swprintf(sql, 3000,
        L"UPDATE [Химический Анализ] SET Номер_Поля=%d, Кадастровый_номер='%ls', "
        L"Хим_анализ='%ls', Заключение='%ls' WHERE Id_ХимАнализ=%d",
        pole_id, k, h, z, id);
    return run(sql, TBL_HIM);
}

int db_him_delete(int id) {
    wchar_t sql[512];
    swprintf(sql, 512, L"DELETE FROM [Химический Анализ] WHERE Id_ХимАнализ=%d", id);
    return run(sql, TBL_HIM);
}

int db_sobst_insert(const wchar_t *fam, const wchar_t *imya, const wchar_t *otch,
                    const wchar_t *tel, const wchar_t *org) {
    wchar_t f[400], i2[400], o[400], t[400], g[400], sql[3000];
    esc(f, 400, fam); esc(i2, 400, imya); esc(o, 400, otch); esc(t, 400, tel); esc(g, 400, org);
    swprintf(sql, 3000,
        L"INSERT INTO [Собственик КФХ] (Фамилия, Имя, Отчество, Телефон, Организацыя) "
        L"VALUES ('%ls', '%ls', '%ls', '%ls', '%ls')", f, i2, o, t, g);
    return run(sql, TBL_SOBSTVENIK);
}

int db_sobst_update(int id, const wchar_t *fam, const wchar_t *imya, const wchar_t *otch,
                    const wchar_t *tel, const wchar_t *org) {
    wchar_t f[400], i2[400], o[400], t[400], g[400], sql[3000];
    esc(f, 400, fam); esc(i2, 400, imya); esc(o, 400, otch); esc(t, 400, tel); esc(g, 400, org);
    swprintf(sql, 3000,
        L"UPDATE [Собственик КФХ] SET Фамилия='%ls', Имя='%ls', Отчество='%ls', "
        L"Телефон='%ls', Организацыя='%ls' WHERE Id_СобственикКФХ=%d", f, i2, o, t, g, id);
    return run(sql, TBL_SOBSTVENIK);
}

int db_sobst_delete(int id) {
    wchar_t sql[512];
    swprintf(sql, 512, L"DELETE FROM [Собственик КФХ] WHERE Id_СобственикКФХ=%d", id);
    return run(sql, TBL_SOBSTVENIK);
}
