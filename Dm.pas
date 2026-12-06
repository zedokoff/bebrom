unit Dm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  DB, ADODB;

const
  { Базовый запрос: поля + расшифровка справочников }
  ZaprosSQL =
    'SELECT [Информацыя о поле].Id_Поля, ' +
    '[Информацыя о поле].Кадастровый_номер, ' +
    '[Информацыя о поле].Номер_поля, ' +
    '[Информацыя о поле].Площадь_Sкм2, ' +
    '[Информацыя о поле].Площадь_Sга, ' +
    '[Информацыя о поле].Занято, ' +
    'Культура.Название_Культуры AS Культура, ' +
    '[Собственик КФХ].Организацыя AS Собственик_КФХ, ' +
    'Состояние.Название_состояние AS Состояние, ' +
    'Районы.Районы AS Районы_Биробиджана, ' +
    'Районы.[Населеный пункт] AS Населеный_пункт ' +
    'FROM ((([Информацыя о поле] ' +
    'LEFT JOIN Культура ON [Информацыя о поле].Культура = Культура.Id_Культуры) ' +
    'LEFT JOIN [Собственик КФХ] ON [Информацыя о поле].Собственик_КФХ = ' +
    '[Собственик КФХ].Id_СобственикКФХ) ' +
    'LEFT JOIN Состояние ON [Информацыя о поле].Состояние = ' +
    'Состояние.Id_Состояние) ' +
    'LEFT JOIN Районы ON [Информацыя о поле].Районы_Биробиджана = ' +
    'Районы.Id_района';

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
    ADOQuery1: TADOQuery;
    DataSource1: TDataSource;
    Zapros: TADOQuery;
    Zapros_sors: TDataSource;
    procedure DataModuleCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Открывает список полей; DistrictKey - начало названия населенного пункта }
    procedure OpenZapros(const DistrictKey: string);
  end;

var
  DataModule4: TDataModule4;

implementation

{$R *.dfm}

procedure TDataModule4.DataModuleCreate(Sender: TObject);
var
  DbPath: string;
begin
  { Базу ищем рядом с исполняемым файлом, а не по относительному пути }
  DbPath := ExtractFilePath(Application.ExeName) +
    'Учет и контроль земельных участков.mdb';
  ADOConnection1.ConnectionString :=
    'Provider=Microsoft.Jet.OLEDB.4.0;Data Source=' + DbPath +
    ';Persist Security Info=False';
  try
    ADOConnection1.Connected := True;
    Glavnai.Open;
    Kyltyra.Open;
    Raion.Open;
    Cobstvenik_KFX.Open;
    Costoinie.Open;
    Xim_analis.Open;
    OpenZapros('');
  except
    on E: Exception do
      MessageDlg('Не удалось открыть базу данных:' + #13#10 + DbPath +
        #13#10 + E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TDataModule4.OpenZapros(const DistrictKey: string);
begin
  Zapros.Close;
  Zapros.Filter := '';
  Zapros.Filtered := False;
  Zapros.SQL.Text := ZaprosSQL;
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
