unit Unit3;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ExtCtrls, DBCtrls, Buttons, StdCtrls, Grids, DBGrids;

type
  TForm3 = class(TForm)
    DBGrid1: TDBGrid;
    Button2: TButton;
    Button3: TButton;
    Button4: TButton;
    GroupBox1: TGroupBox;
    Edit1: TEdit;
    BitBtn1: TBitBtn;
    DBImage1: TDBImage;
    Panel1: TPanel;
    Button1: TButton;
    Button6: TButton;
    Button7: TButton;
    Button8: TButton;
    Button9: TButton;
    Button5: TButton;
    RadioButton1: TRadioButton;
    BitBtn2: TBitBtn;
    BitBtn3: TBitBtn;
    BitBtn4: TBitBtn;
    BitBtn5: TBitBtn;
    procedure Button7Click(Sender: TObject);
    procedure Button9Click(Sender: TObject);
    procedure BitBtn5Click(Sender: TObject);
    procedure BitBtn3Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form3: TForm3;

implementation

uses Dm, Unit1, Unit2, Unit4, Unit5;

{$R *.dfm}

procedure TForm3.Button7Click(Sender: TObject);
begin
Dobavlen.SHOW;
end;

procedure TForm3.Button9Click(Sender: TObject);
begin
Form2.Show;
Form3.Hide;
end;

procedure TForm3.BitBtn5Click(Sender: TObject);
begin
Form2.show;
Form3.close;
end;

procedure TForm3.BitBtn3Click(Sender: TObject);
begin
Dobavlen.SHOW;
end;

end.
