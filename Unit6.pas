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
 procedure TForm6.FormClose(Sender: TObject; var Action: TCloseAction);
 begin
   { не оставляем запись в режиме редактирования }
   if DataModule4.Xim_analis.State in [dsEdit, dsInsert] then
     DataModule4.Xim_analis.Cancel;

   Action := caHide;               // просто прячем форму
   if not Application.Terminated then
     Form1.Show;                   // и показываем предыдущее окно
 end;
{ «Добавить» }
procedure TForm6.Button1Click(Sender: TObject);
begin
  if not DataModule4.Xim_analis.Active then
  begin
    MessageDlg('База данных не открыта.', mtError, [mbOK], 0);
    Exit;
  end;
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
      MessageDlg('Не удалось добавить запись: ' + E.Message,
        mtError, [mbOK], 0);
      Exit;
    end;
  end;
  DBLookupComboBox1.SetFocus;
end;

{ «Изменить» }
procedure TForm6.Button2Click(Sender: TObject);
begin
  if not DataModule4.Xim_analis.Active then
  begin
    MessageDlg('База данных не открыта.', mtError, [mbOK], 0);
    Exit;
  end;
  if DataModule4.Xim_analis.IsEmpty then
  begin
    MessageDlg('Нет записей для изменения.', mtInformation, [mbOK], 0);
    Exit;
  end;
  if not (DataModule4.Xim_analis.State in [dsEdit, dsInsert]) then
    DataModule4.Xim_analis.Edit;
  DBLookupComboBox1.SetFocus;
end;

{ «Удалить» }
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

{procedure TForm6.FormClose(Sender: TObject; var Action: TCloseAction);
begin

end;

procedure TForm6.FormClose(Sender: TObject; var Action: TCloseAction);
begin

end;

procedure TForm6.FormClose(Sender: TObject; var Action: TCloseAction);
begin

end;

procedure TForm6.FormClose(Sender: TObject; var Action: TCloseAction);
begin

end;

 «Назад» — сохраняет запись и возвращает на главную форму }
procedure TForm6.Button3Click(Sender: TObject);
var
  Kad: string;
begin
  if DataModule4.Xim_analis.State in [dsEdit, dsInsert] then
  begin
    { Номер поля выбирается из списка; в таблицу при этом записывается
      код участка (Id_Поля), который требует связь между таблицами }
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
    { Кадастровый номер, если не введён, берём из карточки участка }
    if DataModule4.Glavnai.Locate('Id_Поля',
      DataModule4.Xim_analis.FieldByName('Номер_Поля').AsInteger, []) then
    begin
      Kad := DataModule4.Xim_analis.FieldByName('Кадастровый_номер').AsString;
      if Trim(Kad) = '' then
        DataModule4.Xim_analis.FieldByName('Кадастровый_номер').AsString :=
          DataModule4.Glavnai.FieldByName('Кадастровый_номер').AsString;
    end;
    try
      DataModule4.Xim_analis.Post;
    except
      on E: Exception do
      begin
        MessageDlg('Ошибка сохранения записи: ' + E.Message,
          mtError, [mbOK], 0);
        Exit;
      end;
    end;
  end;
  Hide;
  Form1.Show;
end;

end.
