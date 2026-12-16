unit Unit3;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ExtCtrls, Buttons, StdCtrls, Grids, DBGrids, DB;

type
  TForm3 = class(TForm)
    DBGrid1: TDBGrid;
    Button5: TButton;
    GroupBox1: TGroupBox;
    Edit1: TEdit;
    BitBtn1: TBitBtn;
    Panel1: TPanel;
    BitBtn2: TBitBtn;
    BitBtn3: TBitBtn;
    BitBtn5: TBitBtn;
    BitBtn4: TBitBtn;
    procedure BitBtn1Click(Sender: TObject);
    procedure BitBtn4Click(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
    procedure BitBtn3Click(Sender: TObject);
    procedure BitBtn5Click(Sender: TObject);
    procedure Button5Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    function DistrictKey: string;
    function FindInZapros(const S: string): Boolean;
    procedure RefreshZapros;
    procedure ShowAllRecords;
  public
    RaionName: string;
  end;

var
  Form3: TForm3;

implementation

uses Dm, Unit2, Unit5;

{$R *.dfm}

{ Из названия района берем первое слово: "Опытное Поле" -> "Опытное",
  "Бирофельд-александровка" -> "Бирофельд" }
function TForm3.DistrictKey: string;
var
  S: string;
  P: Integer;
begin
  S := Trim(RaionName);
  P := Pos('-', S);
  if P > 0 then
    S := Trim(Copy(S, 1, P - 1));
  P := Pos(' ', S);
  if P > 0 then
    S := Copy(S, 1, P - 1);
  Result := S;
end;

procedure TForm3.RefreshZapros;
begin
  try
    DataModule4.OpenZapros(DistrictKey);
    Panel1.Caption := RaionName;
  except
    on E: Exception do
      MessageDlg('Не удалось загрузить список участков: ' + E.Message,
        mtError, [mbOK], 0);
  end;
end;

procedure TForm3.ShowAllRecords;
begin
  try
    DataModule4.OpenZapros('');
    Panel1.Caption := 'Все районы';
  except
    on E: Exception do
      MessageDlg('Не удалось загрузить список участков: ' + E.Message,
        mtError, [mbOK], 0);
  end;
end;

function TForm3.FindInZapros(const S: string): Boolean;
var
  N, Code: Integer;
begin
  Result := False;
  if not DataModule4.Zapros.Active then
    Exit;
  if DataModule4.Zapros.Locate('Кадастровый_номер', S, [loPartialKey]) then
  begin
    Result := True;
    Exit;
  end;
  Val(S, N, Code);
  if Code = 0 then
    Result := DataModule4.Zapros.Locate('Номер_поля', N, []);
end;

procedure TForm3.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caHide;
  Form2.Show;
end;

procedure TForm3.FormShow(Sender: TObject);
begin
  if RaionName = '' then
    RaionName := 'Опытное Поле';
  RefreshZapros;
end;

procedure TForm3.BitBtn3Click(Sender: TObject);
begin
  if not DataModule4.Glavnai.Active then
  begin
    MessageDlg('База данных не открыта.', mtError, [mbOK], 0);
    Exit;
  end;
  try
    DataModule4.Glavnai.Append;
  except
    on E: Exception do
    begin
      MessageDlg('Не удалось добавить запись: ' + E.Message, mtError, [mbOK], 0);
      Exit;
    end;
  end;
  if Dobavlen.ShowModal = mrOk then
    RefreshZapros
  else if DataModule4.Glavnai.State in [dsEdit, dsInsert] then
    DataModule4.Glavnai.Cancel;
end;

procedure TForm3.BitBtn2Click(Sender: TObject);
begin
  if (not DataModule4.Zapros.Active) or DataModule4.Zapros.IsEmpty then
  begin
    MessageDlg('Нет записей для изменения.', mtInformation, [mbOK], 0);
    Exit;
  end;
  if not DataModule4.Glavnai.Active then
  begin
    MessageDlg('База данных не открыта.', mtError, [mbOK], 0);
    Exit;
  end;
  if DataModule4.Glavnai.Locate('Id_Поля',
    DataModule4.Zapros.FieldByName('Id_Поля').AsInteger, []) then
  begin
    DataModule4.Glavnai.Edit;
    if Dobavlen.ShowModal = mrOk then
      RefreshZapros
    else if DataModule4.Glavnai.State in [dsEdit, dsInsert] then
      DataModule4.Glavnai.Cancel;
  end
  else
    MessageDlg('Запись не найдена в основной таблице.', mtInformation, [mbOK], 0);
end;

procedure TForm3.Button5Click(Sender: TObject);
begin
  if (not DataModule4.Zapros.Active) or DataModule4.Zapros.IsEmpty then
  begin
    MessageDlg('Нет записей для удаления.', mtInformation, [mbOK], 0);
    Exit;
  end;
  if MessageDlg('Удалить выбранную запись?', mtConfirmation,
    [mbYes, mbNo], 0) <> mrYes then
    Exit;
  if DataModule4.Glavnai.Locate('Id_Поля',
    DataModule4.Zapros.FieldByName('Id_Поля').AsInteger, []) then
  begin
    try
      DataModule4.Glavnai.Delete;
      RefreshZapros;
    except
      on E: Exception do
        MessageDlg('Не удалось удалить запись: ' + E.Message,
          mtError, [mbOK], 0);
    end;
  end;
end;

procedure TForm3.BitBtn1Click(Sender: TObject);
var
  S: string;
begin
  S := Trim(Edit1.Text);
  if S = '' then
  begin
    RefreshZapros;
    Exit;
  end;
  if FindInZapros(S) then
    Exit;
  { в выбранном районе не нашли - ищем по всем записям }
  ShowAllRecords;
  if FindInZapros(S) then
    Exit;
  MessageDlg('Запись не найдена: ' + S, mtInformation, [mbOK], 0);
end;

procedure TForm3.BitBtn4Click(Sender: TObject);
begin
  ShowAllRecords;
end;

procedure TForm3.BitBtn5Click(Sender: TObject);
begin
  Hide;
  Form2.Show;
end;

end.
