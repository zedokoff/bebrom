unit Unit5;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, ExtDlgs, DBCtrls, DB, Mask,
  jpeg, pngimage;   // <-- ДОБАВЛЕНО: ExtCtrls/ExtDlgs (картинка, диалог), jpeg/pngimage (форматы)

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
    GroupBox1: TGroupBox;    // <-- ДОБАВЛЕНО: рамка «Картинка участка»
    ImgPreview: TImage;      // <-- ДОБАВЛЕНО: предпросмотр выбранной картинки
    Button3: TButton;        // <-- ДОБАВЛЕНО: «Выбрать картинку...»
    Button4: TButton;        // <-- ДОБАВЛЕНО: «Убрать картинку»
    LblPicInfo: TLabel;      // <-- ДОБАВЛЕНО: имя выбранного файла
    LblPicHint: TLabel;      // <-- ДОБАВЛЕНО: подсказка, куда сохранится файл
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);   // <-- ДОБАВЛЕНО
    procedure Button4Click(Sender: TObject);   // <-- ДОБАВЛЕНО
    procedure FormShow(Sender: TObject);
  private
    { ---- ДОБАВЛЕНО: картинка участка (показывается в Unit3 в рамке «Местность») ---- }
    FPicSource: string;       // полный путь к выбранному файлу ('' - картинка не выбрана)
    function KadImageFile(const Kad: string): string;
    procedure ClearPicture;
    function SavePicture(const Kad: string): Boolean;
  public
    { Public declarations }
  end;

var
  Dobavlen: TDobavlen;

implementation

uses Dm;

{$R *.dfm}

{ ====================================================================
  ДОБАВЛЕНО: картинка участка

  Окно «Участки» (Unit3) ищет иконку местности в таком порядке:
    1) img\kad\<Кадастровый номер>.jpg   (':' '/' '\' -> '_', пробелы убираются)
    2) img\raion_N.jpg
    3) img\raion_0.jpg
  Поэтому выбранная здесь картинка сохраняется ровно в п. 1 - и после
  добавления участка сразу появляется в Unit3 при выборе этой записи.
  Правило построения имени файла - то же, что в TForm3.UpdateMapIcon.
  ==================================================================== }

{ Полный путь к файлу картинки участка; '' - если из номера нельзя
  получить допустимое имя файла }
function TDobavlen.KadImageFile(const Kad: string): string;
var
  Safe: string;
  I: Integer;
begin
  Result := '';
  Safe := Trim(Kad);
  Safe := StringReplace(Safe, ':', '_', [rfReplaceAll]);
  Safe := StringReplace(Safe, '/', '_', [rfReplaceAll]);
  Safe := StringReplace(Safe, '\', '_', [rfReplaceAll]);
  Safe := StringReplace(Safe, ' ', '', [rfReplaceAll]);
  if Safe = '' then
    Exit;
  for I := 1 to Length(Safe) do
    if CharInSet(Safe[I], ['*', '?', '"', '<', '>', '|']) then
      Exit;
  Result := ExtractFilePath(Application.ExeName) + 'img\kad\' + Safe + '.jpg';
end;

procedure TDobavlen.ClearPicture;
begin
  FPicSource := '';
  ImgPreview.Picture.Assign(nil);
  LblPicInfo.Caption := 'Картинка не выбрана';
  Button4.Enabled := False;
end;

{ Копирует (JPG) или конвертирует (PNG, BMP и др.) выбранную картинку в
  img\kad\<кадастровый номер>.jpg }
function TDobavlen.SavePicture(const Kad: string): Boolean;
var
  Dst, Ext: string;
  Pic: TPicture;
  Bmp: TBitmap;
  Jpg: TJPEGImage;
begin
  Result := False;
  if FPicSource = '' then
    Exit;
  Dst := KadImageFile(Kad);
  if Dst = '' then
    Exit;
  if not ForceDirectories(ExtractFilePath(Dst)) then
    Exit;

  { выбрали тот же самый файл, который уже лежит в img\kad - делать нечего }
  if SameText(ExpandFileName(FPicSource), ExpandFileName(Dst)) then
  begin
    Result := True;
    Exit;
  end;

  if FileExists(Dst) then
    if MessageDlg('Для участка ' + Kad + ' уже есть картинка.' + #13#10 +
      'Заменить её новой?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    begin
      Result := True;     { пользователь оставил старую картинку }
      Exit;
    end;

  try
    Ext := LowerCase(ExtractFileExt(FPicSource));
    if (Ext = '.jpg') or (Ext = '.jpeg') then
      Result := CopyFile(PChar(FPicSource), PChar(Dst), False)
    else
    begin
      Pic := TPicture.Create;
      try
        Pic.LoadFromFile(FPicSource);
        Bmp := TBitmap.Create;
        try
          Bmp.PixelFormat := pf24bit;
          Bmp.Width := Pic.Width;
          Bmp.Height := Pic.Height;
          Bmp.Canvas.Brush.Color := clWhite;     { прозрачные места PNG - белые }
          Bmp.Canvas.FillRect(Rect(0, 0, Bmp.Width, Bmp.Height));
          Bmp.Canvas.Draw(0, 0, Pic.Graphic);
          Jpg := TJPEGImage.Create;
          try
            Jpg.Assign(Bmp);
            Jpg.CompressionQuality := 90;
            Jpg.Compress;
            Jpg.SaveToFile(Dst);
            Result := True;
          finally
            Jpg.Free;
          end;
        finally
          Bmp.Free;
        end;
      finally
        Pic.Free;
      end;
    end;
  except
    Result := False;
  end;
end;

{ «Выбрать картинку...» }
procedure TDobavlen.Button3Click(Sender: TObject);
var
  Dlg: TOpenPictureDialog;
begin
  Dlg := TOpenPictureDialog.Create(Self);
  try
    Dlg.Title := 'Выберите картинку участка';
    Dlg.Filter :=
      'Картинки (*.jpg;*.jpeg;*.png;*.bmp)|*.jpg;*.jpeg;*.png;*.bmp|' +
      'JPEG (*.jpg;*.jpeg)|*.jpg;*.jpeg|' +
      'PNG (*.png)|*.png|' +
      'Bitmap (*.bmp)|*.bmp';
    Dlg.Options := [ofFileMustExist, ofPathMustExist, ofHideReadOnly];
    if not Dlg.Execute then
      Exit;

    try
      ImgPreview.Picture.LoadFromFile(Dlg.FileName);
    except
      on E: Exception do
      begin
        ClearPicture;
        MessageDlg('Не удалось открыть картинку: ' + E.Message, mtError, [mbOK], 0);
        Exit;
      end;
    end;

    FPicSource := Dlg.FileName;
    LblPicInfo.Caption := ExtractFileName(FPicSource);
    Button4.Enabled := True;
  finally
    Dlg.Free;
  end;
end;

{ «Убрать картинку» }
procedure TDobavlen.Button4Click(Sender: TObject);
begin
  ClearPicture;
end;

{ При каждом открытии формы заново читаем справочники из MySQL
  (Культура, Состояние, Собственники КФХ, Районы), чтобы в выпадающих
  списках были данные, добавленные в Open Server / phpMyAdmin }
procedure TDobavlen.FormShow(Sender: TObject);
begin
  ClearPicture;                              // <-- ДОБАВЛЕНО: новая запись - картинка не выбрана

  if not DataModule4.Glavnai.Active then
    Exit;

  DataModule4.RefreshLookups;

  if not (DataModule4.Glavnai.State in [dsEdit, dsInsert]) then
    DataModule4.Glavnai.Append;
end;

procedure TDobavlen.Button1Click(Sender: TObject);
var
  Kad: string;                               // <-- ДОБАВЛЕНО
begin
  if not (DataModule4.Glavnai.State in [dsEdit, dsInsert]) then
  begin
    ModalResult := mrCancel;
    Exit;
  end;

  Kad := Trim(DataModule4.Glavnai.FieldByName('Кадастровый_номер').AsString);
  if Kad = '' then
  begin
    MessageDlg('Введите кадастровый номер участка.', mtWarning, [mbOK], 0);
    DBEdit1.SetFocus;
    Exit;
  end;

  { ДОБАВЛЕНО: картинку называем по кадастровому номеру - проверяем заранее,
    чтобы не сохранять участок, для которого картинку записать невозможно }
  if (FPicSource <> '') and (KadImageFile(Kad) = '') then
  begin
    MessageDlg('Кадастровый номер содержит символы, недопустимые в имени файла' +
      ' (* ? " < > |).' + #13#10 + 'Исправьте номер или уберите картинку.',
      mtWarning, [mbOK], 0);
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

  { ДОБАВЛЕНО: запись в базе уже сохранена - теперь кладём картинку в img\kad }
  if (FPicSource <> '') and (not SavePicture(Kad)) then
    MessageDlg('Участок сохранён, но картинку записать не удалось.' + #13#10 +
      'Проверьте, что папка img\kad доступна для записи.', mtWarning, [mbOK], 0);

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

