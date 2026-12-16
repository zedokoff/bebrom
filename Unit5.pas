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

procedure TDobavlen.FormShow(Sender: TObject);
begin
  if not DataModule4.Glavnai.Active then
    Exit;
  if not (DataModule4.Glavnai.State in [dsEdit, dsInsert]) then
    DataModule4.Glavnai.Append;
end;

procedure TDobavlen.Button1Click(Sender: TObject);
begin
  try
    DataModule4.Glavnai.Post;
    ModalResult := mrOk;
  except
    on E: Exception do
      MessageDlg('Ошибка сохранения записи: ' + E.Message,
        mtError, [mbOK], 0);
  end;
end;

procedure TDobavlen.Button2Click(Sender: TObject);
begin
  if DataModule4.Glavnai.State in [dsEdit, dsInsert] then
    DataModule4.Glavnai.Cancel;
  ModalResult := mrCancel;
end;

end.
