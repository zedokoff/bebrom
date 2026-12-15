#ifndef DB_H
#define DB_H
#include <windows.h>

/* Таблицы программы */
enum {
    TBL_POLE = 0,      /* Информацыя о поле */
    TBL_KULTURA,
    TBL_RAION,
    TBL_SOBSTVENIK,
    TBL_SOSTOINIE,
    TBL_HIM,
    TBL_COUNT
};

enum { COL_ID=0 };

int  db_open(const wchar_t *mdb_path);
void db_close(void);
const wchar_t *db_error(void);
const wchar_t *db_path(void);

/* Таблица как набор строк */
typedef struct Rows Rows;
Rows *db_rows(int table);
void  rows_free(Rows *r);
int   rows_count(Rows *r);
int   rows_cols(Rows *r);
const wchar_t *rows_cell(Rows *r, int row, int col);

Rows *db_query_pole(const wchar_t *filter);

/* доступ к справочникам для combobox */
int  db_count(int table);
const wchar_t *db_val(int table, int row, int col);   /* col 0 = Id, 1.. = поля */
int  db_id_at(int table, int row);
int  db_find_id(int table, const wchar_t *text);
void db_cache_drop(int table);

/* запись */
int db_pole_insert(const wchar_t *kad, const wchar_t *nomer, const wchar_t *pl_km,
                   const wchar_t *pl_ga, int zanyato, int kul, int sobst, int sost, int raion);
int db_pole_update(int id, const wchar_t *kad, const wchar_t *nomer, const wchar_t *pl_km,
                   const wchar_t *pl_ga, int zanyato, int kul, int sobst, int sost, int raion);
int db_pole_delete(int id);

/* список анализов (с номером поля из таблицы участков); освобождать rows_free */
Rows *db_him_list(void);
int db_him_insert(const wchar_t *nomer, const wchar_t *kad, const wchar_t *him, const wchar_t *zakl);
int db_him_update(int id, const wchar_t *nomer, const wchar_t *kad, const wchar_t *him, const wchar_t *zakl);
int db_him_delete(int id);

int db_sobst_insert(const wchar_t *fam, const wchar_t *imya, const wchar_t *otch,
                    const wchar_t *tel, const wchar_t *org);
int db_sobst_update(int id, const wchar_t *fam, const wchar_t *imya, const wchar_t *otch,
                    const wchar_t *tel, const wchar_t *org);
int db_sobst_delete(int id);

#endif
