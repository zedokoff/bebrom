unit Unit7;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, DBCtrls, Grids, DBGrids, DB, Mask;

type
  TForm7 = class(TForm)
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    DBGrid1: TDBGrid;
    DBEdit1: TDBEdit;
    Edit1: TEdit;
    Button1: TButton;
    DBEdit2: TDBEdit;
    DBEdit3: TDBEdit;
    DBEdit4: TDBEdit;
    DBEdit5: TDBEdit;
    Button2: TButton;
    Button3: TButton;
    Button4: TButton;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure Button4Click(Sender: TObject);
    procedure Edit1Change(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  protected
    { вызывается при каждом показе формы - здесь обновляем данные из MySQL }
    procedure DoShow; override;
  private
    procedure BindOrgColumn;
    procedure ApplyPhoneMask;
    procedure OwnerStateChange(Sender: TObject);
    procedure UpdateButtons;
    function SyncFromServer: Boolean;
    function SaveCurrent: Boolean;
  public
    destructor Destroy; override;
  end;

var
  Form7: TForm7;

implementation

uses Dm, Unit1;

{$R *.dfm}

{ ---------------- Привязка столбца «Организация» ---------------- }

{ в базе столбец мог называться «Организацыя» (старое имя) или
  «Организация» (новое); приводим привязки к фактическому имени }
procedure TForm7.BindOrgColumn;
var
  I: Integer;
begin
  if DataModule4.OrgColumn = '' then
    Exit;
  DBEdit5.DataField := DataModule4.OrgColumn;
  for I := 0 to DBGrid1.Columns.Count - 1 do
    if (DBGrid1.Columns[I].FieldName = 'Организация') or
       (DBGrid1.Columns[I].FieldName = 'Организацыя') then
      DBGrid1.Columns[I].FieldName := DataModule4.OrgColumn;
end;

procedure TForm7.ApplyPhoneMask;
const
  PhoneMask = '\8\-000\-000\-00\-00;1;_';
var
  DS: TDataSet;
  F: TField;
begin
  if DBEdit4.DataSource = nil then
    Exit;
  DS := DBEdit4.DataSource.DataSet;
  if (DS = nil) or (not DS.Active) or (DBEdit4.DataField = '') then
    Exit;
  { EditMask у TDBEdit недоступен (protected) - маска задаётся у поля,
    а DBEdit4 подхватывает её сам }
  F := DS.FindField(DBEdit4.DataField);
  if (F <> nil) and (F.EditMask <> PhoneMask) then
    F.EditMask := PhoneMask;
end;

procedure TForm7.FormCreate(Sender: TObject);
begin
  BindOrgColumn;
end;

{ ---------------- Обновление данных из MySQL (Open Server) ---------------- }

{ При каждом открытии формы таблица «Собственики КФХ» читается заново }
procedure TForm7.DoShow;
begin
  inherited DoShow;
  DataModule4.Cobstvenik.OnStateChange := OwnerStateChange;
  SyncFromServer;
  ApplyPhoneMask;
  BindOrgColumn;
  UpdateButtons;
end;

destructor TForm7.Destroy;
begin
  if DataModule4 <> nil then
    DataModule4.Cobstvenik.OnStateChange := nil;
  inherited Destroy;
end;

function TForm7.SyncFromServer: Boolean;
begin
  Result := DataModule4.EnsureConnection;
  if not Result then
    Exit;
  try
    DataModule4.RefreshTable(DataModule4.Cobstvenik_KFX);
  except
    on E: Exception do
    begin
      Result := False;
      DataModule4.ShowDbError('Не удалось обновить список собственников.', E);
    end;
  end;
end;

{ ---------------- Состояние кнопок ---------------- }

procedure TForm7.OwnerStateChange(Sender: TObject);
begin
  ApplyPhoneMask;
  UpdateButtons;
end;

{ Во время правки записи: «Добавить» -> «Сохранить», «Изменить» -> «Отмена» }
procedure TForm7.UpdateButtons;
var
  Editing: Boolean;
begin
  Editing := DataModule4.Cobstvenik_KFX.Active and
    (DataModule4.Cobstvenik_KFX.State in [dsEdit, dsInsert]);
  if Editing then
  begin
    Button2.Caption := 'Сохранить';
    Button3.Caption := 'Отмена';
  end
  else
  begin
    Button2.Caption := 'Добавить';
    Button3.Caption := 'Изменить';
  end;
  Button4.Enabled := not Editing;     // «Удалить»
end;

procedure TForm7.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  if DataModule4.Cobstvenik_KFX.State in [dsEdit, dsInsert] then
    DataModule4.Cobstvenik_KFX.Cancel;
  Action := caHide;
  Form1.Show;
end;

{ ---------------- Сохранение записи ---------------- }

{ Post + повторное чтение таблицы из MySQL. False - записать не удалось }
function TForm7.SaveCurrent: Boolean;
var
  T: TDataSet;
  WasInsert: Boolean;
  S: string;
  I, Digits: Integer;
begin
  Result := False;
  T := DataModule4.Cobstvenik_KFX;
  if not (T.State in [dsEdit, dsInsert]) then
  begin
    Result := True;
    Exit;
  end;

  if Trim(T.FieldByName('Фамилия').AsString) = '' then
  begin
    MessageDlg('Введите фамилию собственника.', mtWarning, [mbOK], 0);
    DBEdit1.SetFocus;
    Exit;
  end;

  { Телефон (маска 8-000-000-00-00): либо пусто, либо введён полностью }
  S := Trim(T.FieldByName('Телефон').AsString);
  Digits := 0;
  for I := 1 to Length(S) do
    if S[I] in ['0'..'9'] then
      Inc(Digits);
  if Digits <= 1 then
    T.FieldByName('Телефон').Clear      { осталась только "8" - номер не вводили }
  else if Digits <> 11 then
  begin
    MessageDlg('Введите телефон полностью в формате 8-914-121-12-12.',
      mtWarning, [mbOK], 0);
    DBEdit4.SetFocus;
    Exit;
  end;

  WasInsert := T.State = dsInsert;
  try
    T.Post;
  except
    on E: Exception do
    begin
      DataModule4.ShowDbError('Ошибка сохранения записи.', E);
      Exit;
    end;
  end;

  { обновляем таблицу из MySQL; новая запись - в конец списка }
  try
    DataModule4.RefreshTable(DataModule4.Cobstvenik_KFX, WasInsert);
  except
    on E: Exception do
      DataModule4.ShowDbError('Запись сохранена, но обновить список не удалось.', E);
  end;
  Result := True;
end;

{ ---------------- Кнопки ---------------- }

{ «Добавить» / «Сохранить» }
procedure TForm7.Button2Click(Sender: TObject);
begin
  if not DataModule4.Cobstvenik_KFX.Active then
  begin
    MessageDlg('База данных не открыта.', mtError, [mbOK], 0);
    Exit;
  end;

  { запись уже правится - кнопка работает как «Сохранить» }
  if DataModule4.Cobstvenik_KFX.State in [dsEdit, dsInsert] then
  begin
    SaveCurrent;
    Exit;
  end;

  if not SyncFromServer then
    Exit;
  try
    DataModule4.Cobstvenik_KFX.Append;
  except
    on E: Exception do
    begin
      DataModule4.ShowDbError('Не удалось добавить запись.', E);
      Exit;
    end;
  end;
  DBEdit1.SetFocus;
end;

{ «Изменить» / «Отмена» }
procedure TForm7.Button3Click(Sender: TObject);
begin
  if not DataModule4.Cobstvenik_KFX.Active then
  begin
    MessageDlg('База данных не открыта.', mtError, [mbOK], 0);
    Exit;
  end;

  { запись правится - кнопка работает как «Отмена» }
  if DataModule4.Cobstvenik_KFX.State in [dsEdit, dsInsert] then
  begin
    DataModule4.Cobstvenik_KFX.Cancel;
    SyncFromServer;
    Exit;
  end;

  if not SyncFromServer then
    Exit;
  if DataModule4.Cobstvenik_KFX.IsEmpty then
  begin
    MessageDlg('Нет записей для изменения.', mtInformation, [mbOK], 0);
    Exit;
  end;
  try
    DataModule4.Cobstvenik_KFX.Edit;
  except
    on E: Exception do
    begin
      DataModule4.ShowDbError('Не удалось начать изменение записи.', E);
      Exit;
    end;
  end;
  DBEdit1.SetFocus;
end;

{ «Удалить» }
procedure TForm7.Button4Click(Sender: TObject);
begin
  if not DataModule4.Cobstvenik_KFX.Active then
  begin
    MessageDlg('База данных не открыта.', mtError, [mbOK], 0);
    Exit;
  end;
  if not SyncFromServer then
    Exit;
  if DataModule4.Cobstvenik_KFX.IsEmpty then
  begin
    MessageDlg('Нет записей для удаления.', mtInformation, [mbOK], 0);
    Exit;
  end;
  if MessageDlg('Удалить выбранную запись?', mtConfirmation,
    [mbYes, mbNo], 0) <> mrYes then
    Exit;
  try
    DataModule4.Cobstvenik_KFX.Delete;
  except
    on E: Exception do
      DataModule4.ShowDbError('Не удалось удалить запись.', E);
  end;
  { в любом случае - заново читаем таблицу из MySQL }
  SyncFromServer;
end;

{ «Назад» - сохраняет запись и возвращает на главную форму }
procedure TForm7.Button1Click(Sender: TObject);
begin
  if DataModule4.Cobstvenik_KFX.State in [dsEdit, dsInsert] then
    if not SaveCurrent then
      Exit;
  Hide;
  Form1.Show;
end;

procedure TForm7.Edit1Change(Sender: TObject);
begin
  if not DataModule4.Cobstvenik_KFX.Active then
    Exit;
  if Trim(Edit1.Text) = '' then
    Exit;
  { во время редактирования записи не двигаем курсор }
  if DataModule4.Cobstvenik_KFX.State in [dsEdit, dsInsert] then
    Exit;
  DataModule4.Cobstvenik_KFX.Locate('Фамилия', Edit1.Text, [loPartialKey]);
end;

end.

