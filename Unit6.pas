unit Unit6;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, Mask, DBCtrls, Grids, DBGrids, DB;

type
  TForm6 = class(TForm)
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    DBGrid1: TDBGrid;
    DBEdit1: TDBEdit;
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
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form6: TForm6;

implementation

uses Dm, Unit1;

{$R *.dfm}

procedure TForm6.Button1Click(Sender: TObject);
begin
  if not DataModule4.Xim_analis.Active then
  begin
    MessageDlg('База данных не открыта.', mtError, [mbOK], 0);
    Exit;
  end;
  DataModule4.Xim_analis.Append;
  DBEdit1.SetFocus;
end;

procedure TForm6.Button2Click(Sender: TObject);
begin
  if not (DataModule4.Xim_analis.State in [dsEdit, dsInsert]) then
    DataModule4.Xim_analis.Edit;
  DBEdit1.SetFocus;
end;

procedure TForm6.Button4Click(Sender: TObject);
begin
  if not DataModule4.Xim_analis.Active or DataModule4.Xim_analis.IsEmpty then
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
      MessageDlg('Не удалось удалить запись: ' + E.Message,
        mtError, [mbOK], 0);
  end;
end;

procedure TForm6.Button3Click(Sender: TObject);
begin
  try
    if DataModule4.Xim_analis.State in [dsEdit, dsInsert] then
      DataModule4.Xim_analis.Post;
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

end.
