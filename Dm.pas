unit Dm;

{ ------------------------------------------------------------------
  Модуль данных. База: MySQL / MariaDB (Open Server Panel) через ADO + ODBC.
  Раньше: Access (.mdb) через Jet 4.0.

  Настройки подключения читаются из файла bebrom.ini рядом с exe:

    [MySQL]
    Server=127.0.0.1
    Port=3306
    Database=bebrom
    User=root
    Password=
    Driver=            ; пусто = найти автоматически
    Charset=           ; обычно пусто (нужно только для ANSI-драйвера: cp1251)

  Нужен 32-битный MySQL ODBC Driver (Unicode).
  ------------------------------------------------------------------ }

interface

uses
  Windows, SysUtils, Classes, Forms, Dialogs, DB, ADODB, IniFiles, Registry;

type
  TDataModule4 = class(TDataModule)
    ADOConnection1: TADOConnection;
    Glavnai: TADOTable;
    Kyltyra: TADOTable;
    Raion: TADOTable;
    Cobstvenik_KFX: TADOTable;
    Costoinie: TADOTable;
    Xim_analis: TADOTable;
    Glavnai_sors: TDataSource;
    Kyltyra_sors: TDataSource;
    Raion_sors: TDataSource;
    Cobstvenik: TDataSource;
    Sostoinie_sors: TDataSource;
    Xum_analis_sors: TDataSource;
    Zapros: TADOQuery;
    Zapros_sors: TDataSource;
    procedure DataModuleCreate(Sender: TObject);
  private
    { Реальное имя таблицы «Информация о поле» в MySQL }
    FPoleTable: string;
    { Имя столбца с названием собственника (Организация / Фамилия) }
    FOrgColumn: string;
    { Дополнительный столбец таблицы «Районы» (определяется автоматически) }
    FRaionAltColumn: string;
    { Последний выбранный фильтр по району (для RefreshData) }
    FLastDistrictKey: string;

    { Настройки подключения (из bebrom.ini) }
    FIniPath: string;
    FServer: string;
    FPort: string;
    FDatabase: string;
    FUser: string;
    FPassword: string;
    FDriver: string;
    FCharset: string;

    procedure LoadSettings;
    function FindMySQLDriver: string;
    function BuildConnectionString: string;
    procedure LoadTableNames(Tables: TStrings);
    function ResolveTable(Tables: TStrings;
      const Candidates: array of string): string;
    procedure DetectColumns;
    procedure CreateHimLookupField;
    function BuildZaprosSQL: string;
    function PingServer: Boolean;
    function KeyFieldOf(T: TDataSet): TField;
    procedure ReopenAllTables;
  public
    { Открыть запрос участков; DistrictKey - строка фильтра по району ('' = все).
      Позиция курсора (по Id_Поля) сохраняется. }
    procedure OpenZapros(const DistrictKey: string);

    { ---------- ОБНОВЛЕНИЕ ДАННЫХ С OPEN SERVER (MySQL) ---------- }
    { Проверить связь с MySQL; если Open Server перезапускали - переподключиться
      и заново открыть таблицы }
    function EnsureConnection: Boolean;
    { Перечитать одну таблицу из MySQL. Запись, которую правят в данный момент,
      не трогаем. Курсор возвращается на ту же запись (или в конец - ToLast) }
    procedure RefreshTable(T: TADOTable; ToLast: Boolean = False);
    { Справочники: Культура, Районы, Собственники КФХ, Состояние }
    function RefreshLookups: Boolean;
    { Справочники + таблица участков (Информация о поле) }
    function RefreshPoles: Boolean;
    { Всё: справочники, участки, химический анализ и запрос Zapros }
    function RefreshAll: Boolean;
    { Старое имя - то же самое, что RefreshAll }
    procedure RefreshData;
    { Понятный пользователю текст ошибки базы данных }
    function FriendlyError(E: Exception): string;
    procedure ShowDbError(const Prefix: string; E: Exception);

    property PoleTable: string read FPoleTable;
    property OrgColumn: string read FOrgColumn;
  end;

var
  DataModule4: TDataModule4;

implementation

{$R *.dfm}

const
  INI_SECTION = 'MySQL';

{ Имя в обратных кавычках для MySQL }
function Q(const S: string): string;
begin
  Result := '`' + S + '`';
end;

{ Таблица.Поле в кавычках }
function Col(const Tbl, Fld: string): string;
begin
  Result := Q(Tbl) + '.' + Q(Fld);
end;

{ Сравнение имён: без регистра, пробел = "_" }
function Norm(const S: string): string;
begin
  Result := AnsiLowerCase(StringReplace(Trim(S), ' ', '_', [rfReplaceAll]));
end;

{ ---------------- Настройки подключения ---------------- }

procedure TDataModule4.LoadSettings;
var
  Ini: TIniFile;
  Fresh: Boolean;
begin
  FIniPath := ExtractFilePath(Application.ExeName) + 'bebrom.ini';
  Fresh := not FileExists(FIniPath);

  Ini := TIniFile.Create(FIniPath);
  try
    if Fresh then
    try
      { первый запуск: создаём файл со значениями по умолчанию }
      Ini.WriteString(INI_SECTION, 'Server', '127.0.0.1');
      Ini.WriteString(INI_SECTION, 'Port', '3306');
      Ini.WriteString(INI_SECTION, 'Database', 'bebrom');
      Ini.WriteString(INI_SECTION, 'User', 'root');
      Ini.WriteString(INI_SECTION, 'Password', '');
      Ini.WriteString(INI_SECTION, 'Driver', '');
      Ini.WriteString(INI_SECTION, 'Charset', '');
    except
      { нет прав на запись - работаем со значениями по умолчанию }
    end;

    FServer   := Trim(Ini.ReadString(INI_SECTION, 'Server', '127.0.0.1'));
    FPort     := Trim(Ini.ReadString(INI_SECTION, 'Port', '3306'));
    FDatabase := Trim(Ini.ReadString(INI_SECTION, 'Database', 'bebrom'));
    FUser     := Trim(Ini.ReadString(INI_SECTION, 'User', 'root'));
    FPassword := Ini.ReadString(INI_SECTION, 'Password', '');
    FDriver   := Trim(Ini.ReadString(INI_SECTION, 'Driver', ''));
    FCharset  := Trim(Ini.ReadString(INI_SECTION, 'Charset', ''));
  finally
    Ini.Free;
  end;
end;

{ Ищет в реестре (32-битная ветка ODBC) самый подходящий драйвер MySQL/MariaDB }
function TDataModule4.FindMySQLDriver: string;
var
  Reg: TRegistry;
  Names: TStringList;
  I, Score, BestScore: Integer;
  U: string;
begin
  Result := '';
  BestScore := -1;
  Reg := TRegistry.Create(KEY_READ);
  Names := TStringList.Create;
  try
    Reg.RootKey := HKEY_LOCAL_MACHINE;
    if Reg.OpenKeyReadOnly('\SOFTWARE\ODBC\ODBCINST.INI\ODBC Drivers') then
    begin
      Reg.GetValueNames(Names);
      for I := 0 to Names.Count - 1 do
      begin
        U := UpperCase(Names[I]);
        Score := -1;
        if Pos('MYSQL ODBC', U) = 1 then
        begin
          if Pos('UNICODE', U) > 0 then
            Score := 3
          else if Pos('ANSI', U) > 0 then
            Score := 1
          else
            Score := 2;
        end
        else if Pos('MARIADB ODBC', U) = 1 then
          Score := 2;

        if Score < 0 then
          Continue;

        { больше балл - лучше; при равенстве берём более новую версию }
        if (Score > BestScore) or
          ((Score = BestScore) and (CompareText(Names[I], Result) > 0)) then
        begin
          Result := Names[I];
          BestScore := Score;
        end;
      end;
    end;
  finally
    Names.Free;
    Reg.Free;
  end;
end;

function TDataModule4.BuildConnectionString: string;
var
  Drv: string;
begin
  Drv := FDriver;
  if Drv = '' then
    Drv := FindMySQLDriver;
  if Drv = '' then
    raise Exception.Create(
      'Не найден 32-битный MySQL ODBC Driver.' + #13#10 +
      'Установите MySQL Connector/ODBC (Windows x86, 32-bit) ' +
      'или впишите имя драйвера в файл ' + FIniPath + ' (параметр Driver=).' +
      #13#10 + 'Список драйверов: C:\Windows\SysWOW64\odbcad32.exe');

  Result :=
    'Provider=MSDASQL;' +
    'Driver={' + Drv + '};' +
    'Server=' + FServer + ';' +
    'Port=' + FPort + ';' +
    'Database=' + FDatabase + ';' +
    'User=' + FUser + ';' +
    'Password=' + FPassword + ';' +
    'Option=3';

  { кодировка нужна только для ANSI-драйвера; Unicode-драйверу не нужна }
  if FCharset <> '' then
    Result := Result + ';Charset=' + FCharset
  else if Pos('ANSI', UpperCase(Drv)) > 0 then
    Result := Result + ';Charset=cp1251';
end;

{ ---------------- Таблицы и столбцы ---------------- }

procedure TDataModule4.LoadTableNames(Tables: TStrings);
var
  Qry: TADOQuery;
begin
  Tables.Clear;
  try
    Qry := TADOQuery.Create(nil);
    try
      Qry.Connection := ADOConnection1;
      Qry.SQL.Text := 'SHOW TABLES';
      Qry.Open;
      while not Qry.Eof do
      begin
        Tables.Add(Qry.Fields[0].AsString);
        Qry.Next;
      end;
    finally
      Qry.Free;
    end;
  except
    { запасной вариант }
    try
      ADOConnection1.GetTableNames(Tables, False);
    except
      { список не получили - возьмём имена как есть }
    end;
  end;
end;

{ Подбирает реальное имя таблицы среди возможных вариантов написания }
function TDataModule4.ResolveTable(Tables: TStrings;
  const Candidates: array of string): string;
var
  I, J: Integer;
begin
  for I := Low(Candidates) to High(Candidates) do
    for J := 0 to Tables.Count - 1 do
      if Norm(Tables[J]) = Norm(Candidates[I]) then
      begin
        Result := Tables[J];
        Exit;
      end;
  { не нашли - вернём основное имя, ошибка будет понятной }
  Result := Candidates[Low(Candidates)];
end;

{ Определяем столбцы, названия которых нельзя восстановить из исходников }
procedure TDataModule4.DetectColumns;
const
  OrgCandidates: array[0..2] of string =
    ('Организация', 'Фамилия', 'Название');
var
  I: Integer;
  F: TField;
  Nm: string;
begin
  { --- столбец с названием собственника --- }
  FOrgColumn := '';
  for I := Low(OrgCandidates) to High(OrgCandidates) do
  begin
    F := Cobstvenik_KFX.FindField(OrgCandidates[I]);
    if F <> nil then
    begin
      FOrgColumn := F.FieldName;
      Break;
    end;
  end;
  if FOrgColumn = '' then
  begin
    if Cobstvenik_KFX.FieldCount > 1 then
      FOrgColumn := Cobstvenik_KFX.Fields[1].FieldName
    else
      FOrgColumn := 'Организация';
  end;

  { --- дополнительный столбец таблицы «Районы» --- }
  FRaionAltColumn := '';
  for I := 0 to Raion.FieldCount - 1 do
  begin
    Nm := Raion.Fields[I].FieldName;
    if (Pos('ID', UpperCase(Nm)) <> 1) and (CompareText(Nm, 'Районы') <> 0) then
    begin
      FRaionAltColumn := Nm;
      Break;
    end;
  end;
end;

{ Поле-подстановка: вместо ID поля показываем его номер в таблице хим. анализа }
procedure TDataModule4.CreateHimLookupField;
var
  F, Src: TField;
  I: Integer;
begin
  Xim_analis.Close;
  Xim_analis.FieldDefs.Update;   // читаем структуру таблицы из БД

  { 1) создаём обычные поля таблицы (чтобы можно было добавить lookup-поле) }
  for I := 0 to Xim_analis.FieldDefs.Count - 1 do
    if Xim_analis.FindField(Xim_analis.FieldDefs[I].Name) = nil then
      Xim_analis.FieldDefs[I].CreateField(Xim_analis);

  { 2) тип lookup-поля подбираем под тип «Номер_поля» в MySQL }
  Src := Glavnai.FindField('Номер_поля');
  if (Src <> nil) and (Src is TStringField) then
  begin
    F := TStringField.Create(Self);
    F.Size := Src.Size;
  end
  else
    F := TIntegerField.Create(Self);

  F.Name := 'Xim_analisNomerPolyaShow';
  F.FieldName := 'NomerPolyaShow';
  F.FieldKind := fkLookup;
  F.LookupDataSet := Glavnai;
  F.KeyFields := 'Номер_Поля';
  F.LookupKeyFields := 'Id_Поля';
  F.LookupResultField := 'Номер_поля';
  F.DataSet := Xim_analis;
end;

{ ---------------- Создание модуля данных ---------------- }

procedure TDataModule4.DataModuleCreate(Sender: TObject);
var
  Tables: TStringList;
begin
  LoadSettings;

  Tables := TStringList.Create;
  try
    { --- подключение к MySQL --- }
    try
      ADOConnection1.Connected := False;
      ADOConnection1.LoginPrompt := False;
      ADOConnection1.Mode := cmUnknown;             // для ODBC режим Jet не нужен
      ADOConnection1.CursorLocation := clUseClient; // клиентский курсор - надёжнее для MySQL
      ADOConnection1.ConnectionString := BuildConnectionString;
      ADOConnection1.Connected := True;
    except
      on E: Exception do
      begin
        MessageDlg('Не удалось подключиться к базе данных MySQL:' + #13#10 +
          'Сервер: ' + FServer + ':' + FPort + #13#10 +
          'База: ' + FDatabase + #13#10 + #13#10 +
          E.Message + #13#10 + #13#10 +
          'Проверьте, что Open Server запущен и MySQL-модуль включён.' + #13#10 +
          'Настройки: ' + FIniPath,
          mtError, [mbOK], 0);
        Exit;
      end;
    end;

    { --- подбираем реальные имена таблиц --- }
    LoadTableNames(Tables);

    FPoleTable := ResolveTable(Tables,
      ['Информация о поле', 'Информация_о_поле']);
    Glavnai.TableName := FPoleTable;
    Kyltyra.TableName := ResolveTable(Tables, ['Культура']);
    Raion.TableName := ResolveTable(Tables, ['Районы']);
    Cobstvenik_KFX.TableName := ResolveTable(Tables,
      ['Собственик КФХ', 'Собственик_КФХ', 'Собственник КФХ', 'Собственник_КФХ']);
    Costoinie.TableName := ResolveTable(Tables, ['Состояние']);
    Xim_analis.TableName := ResolveTable(Tables,
      ['Химический Анализ', 'Химический_Анализ']);

    { --- открываем таблицы --- }
    try
      Glavnai.Open;
      Kyltyra.Open;
      Raion.Open;
      Cobstvenik_KFX.Open;
      Costoinie.Open;

      DetectColumns;
      CreateHimLookupField;

      Xim_analis.Open;
      OpenZapros('');
    except
      on E: Exception do
        MessageDlg('Не удалось открыть таблицы базы данных:' + #13#10 +
          E.Message + #13#10 + #13#10 +
          'Найденные таблицы в базе "' + FDatabase + '":' + #13#10 +
          Tables.CommaText,
          mtError, [mbOK], 0);
    end;
  finally
    Tables.Free;
  end;
end;

{ ---------------- Запрос «Участки + справочники» ---------------- }

function TDataModule4.BuildZaprosSQL: string;
var
  T, K, R, S, O, Alias: string;
begin
  T := FPoleTable;
  K := Kyltyra.TableName;
  R := Raion.TableName;
  S := Costoinie.TableName;
  O := Cobstvenik_KFX.TableName;

  Result :=
    'SELECT ' + Col(T, 'Id_Поля') + ', ' +
    Col(T, 'Кадастровый_номер') + ', ' +
    Col(T, 'Номер_поля') + ', ' +
    Col(T, 'Площадь_Sкм2') + ', ' +
    Col(T, 'Площадь_Sга') + ', ' +
    Col(T, 'Занято') + ', ' +
    Col(K, 'Название_Культуры') + ' AS ' + Q('Культура') + ', ' +
    Col(O, FOrgColumn) + ' AS ' + Q('Собственик_КФХ') + ', ' +
    Col(S, 'Название_состояние') + ' AS ' + Q('Состояние') + ', ' +
    Col(R, 'Районы') + ' AS ' + Q('Районы_Биробиджана');

  if FRaionAltColumn <> '' then
  begin
    Alias := StringReplace(FRaionAltColumn, ' ', '_', [rfReplaceAll]);
    Result := Result + ', ' + Col(R, FRaionAltColumn) + ' AS ' + Q(Alias);
  end;

  Result := Result +
    ' FROM ' + Q(T) +
    ' LEFT JOIN ' + Q(K) + ' ON ' + Col(T, 'Культура') + ' = ' + Col(K, 'Id_Культуры') +
    ' LEFT JOIN ' + Q(O) + ' ON ' + Col(T, 'Собственик_КФХ') + ' = ' + Col(O, 'Id_СобственикКФХ') +
    ' LEFT JOIN ' + Q(S) + ' ON ' + Col(T, 'Состояние') + ' = ' + Col(S, 'Id_Состояние') +
    ' LEFT JOIN ' + Q(R) + ' ON ' + Col(T, 'Районы_Биробиджана') + ' = ' + Col(R, 'Id_района') +
    ' ORDER BY ' + Col(T, 'Id_Поля');
end;

procedure TDataModule4.OpenZapros(const DistrictKey: string);
var
  Alias, F1: string;
  F: TField;
  SavedId: Integer;
  HasId: Boolean;
begin
  FLastDistrictKey := DistrictKey;

  { запоминаем текущую запись, чтобы после обновления вернуться на неё }
  HasId := False;
  SavedId := 0;
  if Zapros.Active and (not Zapros.IsEmpty) then
  begin
    F := Zapros.FindField('Id_Поля');
    if (F <> nil) and (not F.IsNull) then
    begin
      SavedId := F.AsInteger;
      HasId := True;
    end;
  end;

  Zapros.DisableControls;
  try
    Zapros.Close;
    Zapros.Filter := '';
    Zapros.Filtered := False;
    Zapros.SQL.Text := BuildZaprosSQL;
    Zapros.Open;

    if DistrictKey <> '' then
    begin
      { Условие фильтра: по названию района и (если есть) по доп. столбцу }
      F1 := 'Районы_Биробиджана';
      if FRaionAltColumn <> '' then
      begin
        Alias := StringReplace(FRaionAltColumn, ' ', '_', [rfReplaceAll]);
        F1 := Alias;
      end;

      try
        { сначала точное совпадение }
        Zapros.Filter := '(' + F1 + ' = ' + QuotedStr(DistrictKey) + ') OR ' +
          '(Районы_Биробиджана = ' + QuotedStr(DistrictKey) + ')';
        Zapros.Filtered := True;

        { если ничего не нашли - ищем по началу строки }
        if Zapros.IsEmpty then
        begin
          Zapros.Filtered := False;
          Zapros.Filter := '(' + F1 + ' LIKE ' + QuotedStr(DistrictKey + '*') + ') OR ' +
            '(Районы_Биробиджана LIKE ' + QuotedStr(DistrictKey + '*') + ')';
          Zapros.Filtered := True;
        end;
      except
        Zapros.Filtered := False;
      end;
    end;

    if HasId and (not Zapros.IsEmpty) then
      Zapros.Locate('Id_Поля', SavedId, []);
  finally
    Zapros.EnableControls;
  end;
end;

{ ====================================================================
  ОБНОВЛЕНИЕ ДАННЫХ С OPEN SERVER
  ==================================================================== }

{ Проверка «жив ли» MySQL: простой запрос SELECT 1 }
function TDataModule4.PingServer: Boolean;
var
  Qry: TADOQuery;
begin
  Result := False;
  if not ADOConnection1.Connected then
    Exit;
  try
    Qry := TADOQuery.Create(nil);
    try
      Qry.Connection := ADOConnection1;
      Qry.SQL.Text := 'SELECT 1';
      Qry.Open;
      Result := True;
    finally
      Qry.Free;
    end;
  except
    Result := False;
  end;
end;

{ Ключевое поле таблицы: первое поле, начинающееся на «Id», иначе первое поле }
function TDataModule4.KeyFieldOf(T: TDataSet): TField;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to T.FieldCount - 1 do
    if (T.Fields[I].FieldKind = fkData) and
       (Pos('ID', UpperCase(T.Fields[I].FieldName)) = 1) then
    begin
      Result := T.Fields[I];
      Exit;
    end;
  for I := 0 to T.FieldCount - 1 do
    if T.Fields[I].FieldKind = fkData then
    begin
      Result := T.Fields[I];
      Exit;
    end;
end;

{ После переподключения (Open Server перезапускали) таблицы закрыты - открываем }
procedure TDataModule4.ReopenAllTables;
begin
  if not Glavnai.Active then Glavnai.Open;
  if not Kyltyra.Active then Kyltyra.Open;
  if not Raion.Active then Raion.Open;
  if not Cobstvenik_KFX.Active then Cobstvenik_KFX.Open;
  if not Costoinie.Active then Costoinie.Open;
  if not Xim_analis.Active then Xim_analis.Open;
  OpenZapros(FLastDistrictKey);
end;

function TDataModule4.EnsureConnection: Boolean;
begin
  Result := False;

  { 0) при запуске программы подключиться не удалось (Open Server был выключен) -
       повторяем полную инициализацию; настройки bebrom.ini читаются заново }
  if FPoleTable = '' then
  begin
    DataModuleCreate(nil);
    Result := ADOConnection1.Connected and Glavnai.Active;
    Exit;
  end;

  { 1) соединение живо? }
  if ADOConnection1.Connected and PingServer then
  begin
    Result := True;
    Exit;
  end;

  { 2) нет - пробуем переподключиться (Open Server мог быть перезапущен) }
  try
    try
      ADOConnection1.Connected := False;
    except
      { закрытие оборванного соединения может вызвать ошибку - не страшно }
    end;
    ADOConnection1.ConnectionString := BuildConnectionString;
    ADOConnection1.Connected := True;
    ReopenAllTables;
    Result := True;
  except
    on E: Exception do
      MessageDlg('Нет связи с базой данных MySQL.' + #13#10 +
        'Сервер: ' + FServer + ':' + FPort + ', база: ' + FDatabase +
        #13#10 + #13#10 + E.Message + #13#10 + #13#10 +
        'Запустите Open Server и включите модуль MySQL, затем повторите действие.',
        mtError, [mbOK], 0);
  end;
end;

procedure TDataModule4.RefreshTable(T: TADOTable; ToLast: Boolean);
var
  KeyF: TField;
  KeyName: string;
  KeyVal: Variant;
  HaveKey: Boolean;
begin
  if (T = nil) or (not T.Active) then
    Exit;
  { запись, которую сейчас правят, не трогаем }
  if T.State in dsEditModes then
    Exit;

  HaveKey := False;
  KeyName := '';
  KeyVal := 0;
  KeyF := KeyFieldOf(T);
  if (KeyF <> nil) and (not T.IsEmpty) and (not KeyF.IsNull) then
  begin
    KeyName := KeyF.FieldName;
    KeyVal := KeyF.Value;
    HaveKey := True;
  end;

  T.DisableControls;
  try
    T.Requery;
    if not T.IsEmpty then
    begin
      if ToLast then
        T.Last
      else if HaveKey then
        T.Locate(KeyName, KeyVal, []);
    end;
  finally
    T.EnableControls;
  end;
end;

function TDataModule4.RefreshLookups: Boolean;
begin
  Result := False;
  if not EnsureConnection then
    Exit;
  try
    RefreshTable(Kyltyra);
    RefreshTable(Raion);
    RefreshTable(Cobstvenik_KFX);
    RefreshTable(Costoinie);
    Result := True;
  except
    on E: Exception do
      ShowDbError('Не удалось обновить справочники из базы данных.', E);
  end;
end;

function TDataModule4.RefreshPoles: Boolean;
begin
  Result := RefreshLookups;
  if not Result then
    Exit;
  try
    RefreshTable(Glavnai);
  except
    on E: Exception do
    begin
      Result := False;
      ShowDbError('Не удалось обновить таблицу участков.', E);
    end;
  end;
end;

function TDataModule4.RefreshAll: Boolean;
begin
  Result := RefreshPoles;
  if not Result then
    Exit;
  try
    RefreshTable(Xim_analis);
    OpenZapros(FLastDistrictKey);
  except
    on E: Exception do
    begin
      Result := False;
      ShowDbError('Не удалось обновить данные из базы данных.', E);
    end;
  end;
end;

procedure TDataModule4.RefreshData;
begin
  RefreshAll;
end;

{ ---------------- Тексты ошибок ---------------- }

function TDataModule4.FriendlyError(E: Exception): string;
var
  L: string;
begin
  Result := E.Message;
  L := AnsiLowerCase(E.Message);

  if (Pos('foreign key', L) > 0) or (Pos('parent row', L) > 0) or
     (Pos('child row', L) > 0) or (Pos('внешн', L) > 0) then
    Result := 'Запись используется в других таблицах (участки или химический ' +
      'анализ). Сначала удалите или измените связанные записи.' +
      #13#10 + #13#10 + E.Message
  else if (Pos('duplicate entry', L) > 0) or (Pos('дублир', L) > 0) or
          (Pos('повторя', L) > 0) then
    Result := 'Такая запись уже есть в базе (повторяющееся значение).' +
      #13#10 + #13#10 + E.Message
  else if (Pos('cannot be located', L) > 0) or
          (Pos('невозможно найти для обновления', L) > 0) or
          (Pos('невозможно найти', L) > 0) or
          (Pos('too many rows', L) > 0) then
    Result := 'Запись уже изменена или удалена в базе данных (например, ' +
      'в phpMyAdmin). Данные обновлены - повторите действие.' +
      #13#10 + #13#10 + E.Message
  else if (Pos('gone away', L) > 0) or (Pos('lost connection', L) > 0) or
          (Pos('communication link', L) > 0) or (Pos('разорвано', L) > 0) or
          (Pos('connection', L) > 0) or (Pos('соединени', L) > 0) then
    Result := 'Потеряна связь с MySQL. Проверьте, что Open Server запущен ' +
      'и модуль MySQL включён.' + #13#10 + #13#10 + E.Message
  else if (Pos('cannot insert null', L) > 0) or
          (Pos('doesn''t have a default value', L) > 0) or
          (Pos('cannot be null', L) > 0) or
          (Pos('не может быть null', L) > 0) then
    Result := 'Заполнены не все обязательные поля.' + #13#10 + #13#10 + E.Message;
end;

procedure TDataModule4.ShowDbError(const Prefix: string; E: Exception);
begin
  MessageDlg(Prefix + #13#10 + #13#10 + FriendlyError(E), mtError, [mbOK], 0);
end;

end.

