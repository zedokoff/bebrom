unit Unit2;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  StdCtrls, jpeg, ExtCtrls, Vcl.Imaging.pngimage;

type
  TForm2 = class(TForm)
    Button6: TButton;
    Button5: TButton;
    Button4: TButton;
    Button3: TButton;
    Button2: TButton;
    Button1: TButton;
    Image1: TImage;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure Button4Click(Sender: TObject);
    procedure Button5Click(Sender: TObject);
    procedure Button6Click(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    procedure OpenDistrict(Sender: TObject);
  public
    { Public declarations }
  end;

var
  Form2: TForm2;

implementation

uses Unit3, Unit1;

{$R *.dfm}

procedure TForm2.OpenDistrict(Sender: TObject);
begin
  Form3.RaionName := (Sender as TButton).Caption;
  Hide;
  Form3.Show;
end;

procedure TForm2.Button1Click(Sender: TObject);
begin
  OpenDistrict(Sender);
end;

procedure TForm2.Button2Click(Sender: TObject);
begin
  OpenDistrict(Sender);
end;

procedure TForm2.Button3Click(Sender: TObject);
begin
  OpenDistrict(Sender);
end;

procedure TForm2.Button4Click(Sender: TObject);
begin
  OpenDistrict(Sender);
end;

procedure TForm2.Button5Click(Sender: TObject);
begin
  OpenDistrict(Sender);
end;

procedure TForm2.Button6Click(Sender: TObject);
begin
  Hide;
  Form1.Show;
end;

procedure TForm2.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caHide;
  Form1.Show;
end;

end.
