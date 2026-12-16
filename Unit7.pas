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
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form7: TForm7;

implementation

uses Dm, Unit1;

{$R *.dfm}

procedure TForm7.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  if DataModule4.Cobstvenik_KFX.State in [dsEdit, dsInsert] then
    DataModule4.Cobstvenik_KFX.Cancel;
  Action := caHide;
  Form1.Show;
end;

procedure TForm7.FormCreate(Sender: TObject);
var
  I: Integer;
begin
  { в базе столбец мог называться «Организацыя» (старое имя) или
    «Организация» (новое); приводим привязки к фактическому имени }
  DBEdit5.DataField := DataModule4.OrgColumn;
  for I := 0 to DBGrid1.Columns.Count - 1 do
    if (DBGrid1.Columns[I].FieldName = 'Организация') or
       (DBGrid1.Columns[I].FieldName = 'Организацыя') then
      DBGrid1.Columns[I].FieldName := DataModule4.OrgColumn;
end;

procedure TForm7.Button2Click(Sender: TObject);
begin
  if not DataModule4.Cobstvenik_KFX.Active then
  begin
    MessageDlg('База данных не открыта.', mtError, [mbOK], 0);
    Exit;
  end;
  DataModule4.Cobstvenik_KFX.Append;
  DBEdit1.SetFocus;
end;

procedure TForm7.Button3Click(Sender: TObject);
begin
  if not (DataModule4.Cobstvenik_KFX.State in [dsEdit, dsInsert]) then
    DataModule4.Cobstvenik_KFX.Edit;
  DBEdit1.SetFocus;
end;

procedure TForm7.Button4Click(Sender: TObject);
begin
  if not DataModule4.Cobstvenik_KFX.Active or
    DataModule4.Cobstvenik_KFX.IsEmpty then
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
      MessageDlg('Не удалось удалить запись: ' + E.Message,
        mtError, [mbOK], 0);
  end;
end;

procedure TForm7.Button1Click(Sender: TObject);
begin
  try
    if DataModule4.Cobstvenik_KFX.State in [dsEdit, dsInsert] then
      DataModule4.Cobstvenik_KFX.Post;
  except
    on E: Exception do
    begin
      MessageDlg('Ошибка сохранения записи: ' + E.Message,
        mtError, [mbOK], 0);
      Exit;
    end;
  end;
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
