unit Unit5;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, DBCtrls, DB, Mask;

type
  TDobavlen = class(TForm)
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    Label9: TLabel;
    Label10: TLabel;
    DBEdit1: TDBEdit;
    DBEdit2: TDBEdit;
    DBEdit3: TDBEdit;
    DBEdit4: TDBEdit;
    Button2: TButton;
    Button1: TButton;
    DBCheckBox1: TDBCheckBox;
    Label1: TLabel;
    DBComboBox1: TDBLookupComboBox;
    DBComboBox2: TDBLookupComboBox;
    DBComboBox3: TDBLookupComboBox;
    DBComboBox4: TDBLookupComboBox;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Dobavlen: TDobavlen;

implementation

uses Dm;

{$R *.dfm}

{ При каждом открытии формы заново читаем справочники из MySQL
  (Культура, Состояние, Собственники КФХ, Районы), чтобы в выпадающих
  списках были данные, добавленные в Open Server / phpMyAdmin }
procedure TDobavlen.FormShow(Sender: TObject);
begin
  if not DataModule4.Glavnai.Active then
    Exit;

  DataModule4.RefreshLookups;

  if not (DataModule4.Glavnai.State in [dsEdit, dsInsert]) then
    DataModule4.Glavnai.Append;
end;

procedure TDobavlen.Button1Click(Sender: TObject);
begin
  if not (DataModule4.Glavnai.State in [dsEdit, dsInsert]) then
  begin
    ModalResult := mrCancel;
    Exit;
  end;

  if Trim(DataModule4.Glavnai.FieldByName('Кадастровый_номер').AsString) = '' then
  begin
    MessageDlg('Введите кадастровый номер участка.', mtWarning, [mbOK], 0);
    DBEdit1.SetFocus;
    Exit;
  end;

  try
    DataModule4.Glavnai.Post;
  except
    on E: Exception do
    begin
      { форма остаётся открытой - пользователь может исправить данные }
      DataModule4.ShowDbError('Ошибка сохранения записи.', E);
      Exit;
    end;
  end;
  { Обновление данных из MySQL выполняет вызывающая форма (Unit3) }
  ModalResult := mrOk;
end;

procedure TDobavlen.Button2Click(Sender: TObject);
begin
  if DataModule4.Glavnai.State in [dsEdit, dsInsert] then
    DataModule4.Glavnai.Cancel;
  ModalResult := mrCancel;
end;

end.

