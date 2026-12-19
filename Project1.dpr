program Project1;

uses
  Forms,
  Unit1 in 'Unit1.pas' {Form1},
  Unit2 in 'Unit2.pas' {Form2},
  Unit3 in 'Unit3.pas' {Form3},
  Unit4 in 'Unit4.pas' {Form4},
  Dm in 'Dm.pas' {DataModule4: TDataModule},
  Unit5 in 'Unit5.pas' {Dobavlen},
  Unit6 in 'Unit6.pas' {Form6},
  Unit7 in 'Unit7.pas' {Form7};

{$R *.res}

begin
  Application.Initialize;
  { Модуль данных создаем первым, чтобы формы находили его при загрузке }
  AApplication.CreateForm(TDataModule4, DataModule4);
  AApplication.CreateForm(TForm1, Form1);
  AApplication.CreateForm(TForm2, Form2);
  AApplication.CreateForm(TForm3, Form3);
  AApplication.CreateForm(TDobavlen, Dobavlen);
  Application.CreateForm(TForm4, Form4);
  Application.CreateForm(TForm6, Form6);
  Application.CreateForm(TForm7, Form7);
  Application.CreateForm(TForm7, Form7);
  cation.Run;
end.
