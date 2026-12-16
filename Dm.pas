unit Dm;

interface

uses
  SysUtils, Classes, Forms, Dialogs, DB, ADODB;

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
    { Фактическое имя таблицы участков: в базе она переименована
      в «Информация о поле», но в старых копиях базы называлась
      «Информацыя о поле» — поддерживаем оба варианта }
    FPoleTable: string;
    { Имя столбца «Организация» в таблице собственников
      (в старой базе — «Организацыя») }
    FOrgColumn: string;
    function BuildZaprosSQL: string;
  public
    { Открывает список участков; DistrictKey - начало названия населенного пункта }
    procedure OpenZapros(const DistrictKey: string);
    property PoleTable: string read FPoleTable;
    property OrgColumn: string read FOrgColumn;
  end;

var
  DataModule4: TDataModule4;

implementation

{$R *.dfm}

procedure TDataModule4.DataModuleCreate(Sender: TObject);
var
  DbPath: string;
  Tables: TStringList;

  { Определяем фактическое имя таблицы участков в базе }
  procedure DetectPoleTable;
  begin
    FPoleTable := 'Информация о поле';
    try
      ADOConnection1.GetTableNames(Tables);
      if (Tables.IndexOf(FPoleTable) < 0) and
        (Tables.IndexOf('Информацыя о поле') >= 0) then
        FPoleTable := 'Информацыя о поле';
    except
      { не удалось получить список таблиц — остаёмся на новом имени }
    end;
    Glavnai.TableName := FPoleTable;
  end;

  { Определяем имя столбца «Организация» (в старой базе — «Организацыя») }
  procedure DetectOrgColumn;
  begin
    FOrgColumn := 'Организация';
    if Cobstvenik_KFX.Active and
      (Cobstvenik_KFX.FieldList.IndexOf(FOrgColumn) < 0) and
      (Cobstvenik_KFX.FieldList.IndexOf('Организацыя') >= 0) then
      FOrgColumn := 'Организацыя';
  end;

  { Справочное поле для списка анализов: столбец Номер_Поля связан
    с таблицей участков и хранит её код записи (Id_Поля), а показывать
    в списке нужно настоящий номер поля }
  procedure CreateHimLookupField;
  var
    F: TField;
    I: Integer;
  begin
    Xim_analis.Close;
    Xim_analis.FieldDefs.Update;   // читаем структуру таблицы из БД

    // 1) создаём обычные поля таблицы (иначе останется только lookup-поле)
    for I := 0 to Xim_analis.FieldDefs.Count - 1 do
      if Xim_analis.FindField(Xim_analis.FieldDefs[I].Name) = nil then
        Xim_analis.FieldDefs[I].CreateField(Xim_analis);

    // 2) теперь добавляем вычисляемое lookup-поле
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

begin
  { Базу ищем рядом с исполняемым файлом, а не по относительному пути }
  DbPath := ExtractFilePath(Application.ExeName) +
    'Учет и контроль земельных участков.mdb';
  ADOConnection1.ConnectionString :=
    'Provider=Microsoft.Jet.OLEDB.4.0;Data Source=' + DbPath +
    ';Persist Security Info=False';
  Tables := TStringList.Create;
  try
    try
      ADOConnection1.Connected := True;
    except
      on E: Exception do
      begin
        MessageDlg('Не удалось открыть базу данных:' + #13#10 + DbPath +
          #13#10 + E.Message, mtError, [mbOK], 0);
        Exit;
      end;
    end;

    DetectPoleTable;

    try
      Glavnai.Open;
      Kyltyra.Open;
      Raion.Open;
      Cobstvenik_KFX.Open;
      Costoinie.Open;

      DetectOrgColumn;
      CreateHimLookupField;

      Xim_analis.Open;
      OpenZapros('');
    except
      on E: Exception do
        MessageDlg('Не удалось открыть таблицы базы данных:' + #13#10 +
          E.Message, mtError, [mbOK], 0);
    end;
  finally
    Tables.Free;
  end;
end;

function TDataModule4.BuildZaprosSQL: string;
var
  T: string;
begin
  { Базовый запрос: поля + расшифровка справочников.
    Имя таблицы участков и столбца «Организация» подставляются
    фактические (определяются в DataModuleCreate) }
  T := '[' + FPoleTable + ']';
  Result :=
    'SELECT ' + T + '.Id_Поля, ' +
    T + '.Кадастровый_номер, ' +
    T + '.Номер_поля, ' +
    T + '.Площадь_Sкм2, ' +
    T + '.Площадь_Sга, ' +
    T + '.Занято, ' +
    'Культура.Название_Культуры AS Культура, ' +
    '[Собственик КФХ].' + FOrgColumn + ' AS Собственик_КФХ, ' +
    'Состояние.Название_состояние AS Состояние, ' +
    'Районы.Районы AS Районы_Биробиджана, ' +
    'Районы.[Населеный пункт] AS Населеный_пункт ' +
    'FROM (((' + T + ' ' +
    'LEFT JOIN Культура ON ' + T + '.Культура = Культура.Id_Культуры) ' +
    'LEFT JOIN [Собственик КФХ] ON ' + T + '.Собственик_КФХ = ' +
    '[Собственик КФХ].Id_СобственикКФХ) ' +
    'LEFT JOIN Состояние ON ' + T + '.Состояние = ' +
    'Состояние.Id_Состояние) ' +
    'LEFT JOIN Районы ON ' + T + '.Районы_Биробиджана = ' +
    'Районы.Id_района';
end;

procedure TDataModule4.OpenZapros(const DistrictKey: string);
begin
  Zapros.Close;
  Zapros.Filter := '';
  Zapros.Filtered := False;
  Zapros.SQL.Text := BuildZaprosSQL;
  Zapros.Open;
  if DistrictKey = '' then
    Exit;
  { Фильтр ставим на клиенте: в ADO/Jet шаблоны LIKE отличаются
    в разных режимах, а Filter всегда понимает "*".
    Сначала ищем точное совпадение, потом - совпадение с начала. }
  try
    Zapros.Filter := '(Населеный_пункт = ' + QuotedStr(DistrictKey) + ') OR ' +
      '(Районы_Биробиджана = ' + QuotedStr(DistrictKey) + ')';
    Zapros.Filtered := True;
    if Zapros.IsEmpty then
    begin
      Zapros.Filtered := False;
      Zapros.Filter := '(Населеный_пункт LIKE ' +
        QuotedStr(DistrictKey + '*') + ') OR (Районы_Биробиджана LIKE ' +
        QuotedStr(DistrictKey + '*') + ')';
      Zapros.Filtered := True;
    end;
  except
    Zapros.Filtered := False;
  end;
end;

end.
