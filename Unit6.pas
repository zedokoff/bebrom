unit Unit6;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, DBCtrls, Grids, DBGrids, DB, Mask;

type
  TForm6 = class(TForm)
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    DBGrid1: TDBGrid;
    DBLookupComboBox1: TDBLookupComboBox;
    DBEdit2: TDBEdit;
    DBEdit3: TDBEdit;
    DBEdit4: TDBEdit;
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    Button4: TButton;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure Button4Click(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  protected
    { вызывается при каждом показе формы - здесь обновляем данные из MySQL }
    procedure DoShow; override;
  private
    procedure XimStateChange(Sender: TObject);
    procedure UpdateButtons;
    function SyncFromServer: Boolean;
    function SaveCurrent: Boolean;
  public
    destructor Destroy; override;
  end;

var
  Form6: TForm6;

implementation

uses Dm, Unit1;

{$R *.dfm}

{ ---------------- Обновление данных из MySQL (Open Server) ---------------- }

{ При каждом открытии формы: справочник участков (для списка «Номер поля»)
  и таблица химического анализа читаются из MySQL заново }
procedure TForm6.DoShow;
begin
  inherited DoShow;
  DataModule4.Xum_analis_sors.OnStateChange := XimStateChange;
  SyncFromServer;
  UpdateButtons;
end;

destructor TForm6.Destroy;
begin
  if DataModule4 <> nil then
    DataModule4.Xum_analis_sors.OnStateChange := nil;
  inherited Destroy;
end;

function TForm6.SyncFromServer: Boolean;
begin
  Result := DataModule4.RefreshPoles;       // справочники + участки
  if not Result then
    Exit;
  try
    DataModule4.RefreshTable(DataModule4.Xim_analis);
  except
    on E: Exception do
    begin
      Result := False;
      DataModule4.ShowDbError('Не удалось обновить химический анализ.', E);
    end;
  end;
end;

{ ---------------- Состояние кнопок ---------------- }

procedure TForm6.XimStateChange(Sender: TObject);
begin
  UpdateButtons;
end;

{ Во время правки записи: «Добавить» -> «Сохранить», «Изменить» -> «Отмена» }
procedure TForm6.UpdateButtons;
var
  Editing: Boolean;
begin
  Editing := DataModule4.Xim_analis.Active and
    (DataModule4.Xim_analis.State in [dsEdit, dsInsert]);
  if Editing then
  begin
    Button1.Caption := 'Сохранить';
    Button2.Caption := 'Отмена';
  end
  else
  begin
    Button1.Caption := 'Добавить';
    Button2.Caption := 'Изменить';
  end;
  Button3.Enabled := not Editing;     // «Удалить»
end;

procedure TForm6.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  { не оставляем запись в режиме редактирования }
  if DataModule4.Xim_analis.State in [dsEdit, dsInsert] then
    DataModule4.Xim_analis.Cancel;

  Action := caHide;               // просто прячем форму
  if not Application.Terminated then
    Form1.Show;                   // и показываем предыдущее окно
end;

{ ---------------- Сохранение записи ---------------- }

{ Post + повторное чтение таблицы из MySQL. False - записать не удалось }
function TForm6.SaveCurrent: Boolean;
var
  X: TDataSet;
  WasInsert: Boolean;
  Kad: string;
begin
  Result := False;
  X := DataModule4.Xim_analis;
  if not (X.State in [dsEdit, dsInsert]) then
  begin
    Result := True;
    Exit;
  end;

  { Номер поля выбирается из списка; в таблицу при этом записывается
    код участка (Id_Поля), который требует связь между таблицами }
  if X.FieldByName('Номер_Поля').IsNull then
  begin
    MessageDlg('Выберите номер поля из списка.', mtWarning, [mbOK], 0);
    DBLookupComboBox1.SetFocus;
    Exit;
  end;

  { Кадастровый номер, если не введён, берём из карточки участка }
  if DataModule4.Glavnai.Locate('Id_Поля',
    X.FieldByName('Номер_Поля').AsInteger, []) then
  begin
    Kad := X.FieldByName('Кадастровый_номер').AsString;
    if Trim(Kad) = '' then
      X.FieldByName('Кадастровый_номер').AsString :=
        DataModule4.Glavnai.FieldByName('Кадастровый_номер').AsString;
  end;

  WasInsert := X.State = dsInsert;
  try
    X.Post;
  except
    on E: Exception do
    begin
      DataModule4.ShowDbError('Ошибка сохранения записи.', E);
      Exit;
    end;
  end;

  { обновляем таблицу из MySQL; новая запись - в конец списка }
  try
    DataModule4.RefreshTable(DataModule4.Xim_analis, WasInsert);
  except
    on E: Exception do
      DataModule4.ShowDbError('Запись сохранена, но обновить список не удалось.', E);
  end;
  Result := True;
end;

{ ---------------- Кнопки ---------------- }

{ «Добавить» / «Сохранить» }
procedure TForm6.Button1Click(Sender: TObject);
begin
  if not DataModule4.Xim_analis.Active then
  begin
    MessageDlg('База данных не открыта.', mtError, [mbOK], 0);
    Exit;
  end;

  { запись уже правится - кнопка работает как «Сохранить» }
  if DataModule4.Xim_analis.State in [dsEdit, dsInsert] then
  begin
    SaveCurrent;
    Exit;
  end;

  { актуальные данные перед добавлением }
  if not SyncFromServer then
    Exit;
  if DataModule4.Glavnai.IsEmpty then
  begin
    MessageDlg('Сначала добавьте хотя бы один участок в разделе «Участки»,' +
      #13#10 + 'затем указывайте его номер в химическом анализе.',
      mtInformation, [mbOK], 0);
    Exit;
  end;
  try
    DataModule4.Xim_analis.Append;
  except
    on E: Exception do
    begin
      DataModule4.ShowDbError('Не удалось добавить запись.', E);
      Exit;
    end;
  end;
  DBLookupComboBox1.SetFocus;
end;

{ «Изменить» / «Отмена» }
procedure TForm6.Button2Click(Sender: TObject);
begin
  if not DataModule4.Xim_analis.Active then
  begin
    MessageDlg('База данных не открыта.', mtError, [mbOK], 0);
    Exit;
  end;

  { запись правится - кнопка работает как «Отмена» }
  if DataModule4.Xim_analis.State in [dsEdit, dsInsert] then
  begin
    DataModule4.Xim_analis.Cancel;
    SyncFromServer;
    Exit;
  end;

  if not SyncFromServer then
    Exit;
  if DataModule4.Xim_analis.IsEmpty then
  begin
    MessageDlg('Нет записей для изменения.', mtInformation, [mbOK], 0);
    Exit;
  end;
  try
    DataModule4.Xim_analis.Edit;
  except
    on E: Exception do
    begin
      DataModule4.ShowDbError('Не удалось начать изменение записи.', E);
      Exit;
    end;
  end;
  DBLookupComboBox1.SetFocus;
end;

{ «Удалить» }
procedure TForm6.Button4Click(Sender: TObject);
begin
  if not DataModule4.Xim_analis.Active then
  begin
    MessageDlg('База данных не открыта.', mtError, [mbOK], 0);
    Exit;
  end;
  if not SyncFromServer then
    Exit;
  if DataModule4.Xim_analis.IsEmpty then
  begin
    MessageDlg('Нет записей для удаления.', mtInformation, [mbOK], 0);
    Exit;
  end;
  if MessageDlg('Удалить выбранную запись?', mtConfirmation,
    [mbYes, mbNo], 0) <> mrYes then
    Exit;
  try
    DataModule4.Xim_analis.Delete;
  except
    on E: Exception do
      DataModule4.ShowDbError('Не удалось удалить запись.', E);
  end;
  { в любом случае - заново читаем таблицу из MySQL }
  SyncFromServer;
end;

{ «Назад» - сохраняет запись и возвращает на главную форму }
procedure TForm6.Button3Click(Sender: TObject);
begin
  if DataModule4.Xim_analis.State in [dsEdit, dsInsert] then
  begin
    if DataModule4.Xim_analis.FieldByName('Номер_Поля').IsNull then
    begin
      if MessageDlg('Номер поля не выбран.' + #13#10 +
        'Вернуться, не сохраняя запись?', mtConfirmation,
        [mbYes, mbNo], 0) = mrYes then
      begin
        DataModule4.Xim_analis.Cancel;
        Hide;
        Form1.Show;
      end
      else
        DBLookupComboBox1.SetFocus;
      Exit;
    end;
    if not SaveCurrent then
      Exit;
  end;
  Hide;
  Form1.Show;
end;

end.

