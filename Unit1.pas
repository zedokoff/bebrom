unit Unit1;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, jpeg, ExtCtrls, Menus;

type
  TForm1 = class(TForm)
    Image1: TImage;
    Image2: TImage;
    MainMenu1: TMainMenu;
    N1: TMenuItem;
    N2: TMenuItem;
    N3: TMenuItem;
    N4: TMenuItem;
    N5: TMenuItem;
    procedure N5Click(Sender: TObject);
    procedure N1Click(Sender: TObject);
    procedure N2Click(Sender: TObject);
    procedure N3Click(Sender: TObject);
    procedure N4Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

uses Unit2, Unit6, Unit7;

{$R *.dfm}

procedure TForm1.N1Click(Sender: TObject);
begin
  Hide;
  Form2.Show;
end;

procedure TForm1.N2Click(Sender: TObject);
begin
  Hide;
  Form6.Show;
end;

procedure TForm1.N3Click(Sender: TObject);
begin
  Hide;
  Form7.Show;
end;

procedure TForm1.N4Click(Sender: TObject);
begin
  MessageDlg('Программа "Учет и контроль земельных участков".' + #13#10 +
    'Предназначена для учета земельных участков, их собственников, ' +
    'культур, состояния полей и результатов химического анализа.',
    mtInformation, [mbOK], 0);
end;

procedure TForm1.N5Click(Sender: TObject);
begin
  Close;
end;

end.
