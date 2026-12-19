unit Unit4;

{ ------------------------------------------------------------------
  Справочник «Культура».
  Открывается из главного меню (Form1 -> «Справочник»).

  Слева - таблица культур (все столбцы, кроме служебных Id_...),
  справа - карточка выбранной культуры:
    * название крупным шрифтом;
    * фотография культуры (если есть файл img\kultura\<Название>.jpg);
    * все остальные поля записи (строятся автоматически по таблице);
    * сводка: сколько участков занято этой культурой и их площадь.
  Над таблицей - строка быстрого поиска по названию.

  Фон окна - картинка img\kultura_fon.jpg (если её нет - берётся
  raioni.jpg, а если нет и её - обычный светлый фон).
  Картинка подсвечивается (смешивается с белым), чтобы текст читался.
  ------------------------------------------------------------------ }

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, Grids, DBGrids, DB, jpeg;

type
  TForm4 = class(TForm)
    ImgBack: TImage;
    LabelHeader: TLabel;
    LabelSearch: TLabel;
    EditSearch: TEdit;
    DBGrid1: TDBGrid;
    DS1: TDataSource;
    LabelTitle: TLabel;
    ImgCulture: TImage;
    LabelStat: TLabel;
    LabelCount: TLabel;
    ButtonBack: TButton;
    ButtonRefresh: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormDestroy(Sender: TObject);
    procedure EditSearchChange(Sender: TObject);
    procedure DS1DataChange(Sender: TObject; Field: TField);
    procedure ButtonBackClick(Sender: TObject);
    procedure ButtonRefreshClick(Sender: TObject);
  private
    FBackPic: TPicture;          { исходная фоновая картинка (может быть nil) }
    FBuilt: Boolean;             { карточка и столбцы уже построены }
    FTitleField: string;         { поле с названием культуры }
    FCaptions: array of TLabel;  { подписи полей карточки }
    FValues: array of TLabel;    { значения полей карточки }
    FFieldNames: array of string;

    procedure LoadBackground;
    procedure PaintBackground;
    procedure BuildGrid;
    procedure BuildCard;
    procedure UpdateCard;
    procedure UpdateStat;
    procedure UpdatePhoto;
    function IsServiceField(const Name: string): Boolean;
    function PrettyName(const Name: string): string;
    function FindTitleField: string;
  public
    { Public declarations }
  end;

var
  Form4: TForm4;

implementation

uses Dm, Unit1, ADODB;

{$R *.dfm}

const
  CARD_LEFT = 430;
  CARD_RIGHT_MARGIN = 20;
  PHOTO_W = 220;
  PHOTO_H = 140;

{ ---------------- Вспомогательные функции ---------------- }

{ Служебные поля (Id_...) пользователю не показываем }
function TForm4.IsServiceField(const Name: string): Boolean;
begin
  Result := UpperCase(Copy(Name, 1, 3)) = 'ID_';
end;

{ Id_Культуры -> «Id Культуры», Название_Культуры -> «Название Культуры» }
function TForm4.PrettyName(const Name: string): string;
begin
  Result := StringReplace(Name, '_', ' ', [rfReplaceAll]);
end;

{ Поле с названием культуры: Название_Культуры, иначе первое текстовое }
function TForm4.FindTitleField: string;
var
  I: Integer;
  F: TField;
  K: TDataSet;
begin
  K := DataModule4.Kyltyra;
  Result := '';
  F := K.FindField('Название_Культуры');
  if F <> nil then
  begin
    Result := F.FieldName;
    Exit;
  end;
  for I := 0 to K.FieldCount - 1 do
    if (not IsServiceField(K.Fields[I].FieldName)) and
       (K.Fields[I].DataType in [ftString, ftWideString, ftMemo, ftWideMemo,
                                 ftFmtMemo]) then
    begin
      Result := K.Fields[I].FieldName;
      Exit;
    end;
  { текстовых нет - берём первое неслужебное }
  for I := 0 to K.FieldCount - 1 do
    if not IsServiceField(K.Fields[I].FieldName) then
    begin
      Result := K.Fields[I].FieldName;
      Exit;
    end;
  if K.FieldCount > 0 then
    Result := K.Fields[0].FieldName;
end;

{ ---------------- Фон ---------------- }

procedure TForm4.LoadBackground;
var
  Dir, Path: string;
begin
  FreeAndNil(FBackPic);
  Dir := ExtractFilePath(Application.ExeName);
  Path := Dir + 'img\kultura_fon.jpg';
  if not FileExists(Path) then
    Path := Dir + 'raioni.jpg';
  if not FileExists(Path) then
    Exit;
  FBackPic := TPicture.Create;
  try
    FBackPic.LoadFromFile(Path);
  except
    FreeAndNil(FBackPic);
  end;
end;

{ Рисуем картинку на всё окно и «высветляем» её (смешиваем с белым),
  чтобы текст поверх фона был хорошо читаем }
procedure TForm4.PaintBackground;
const
  KEEP = 45;   { сколько процентов от исходной картинки оставить }
var
  Bmp: TBitmap;
  X, Y, W, H: Integer;
  P: PByte;
begin
  W := ClientWidth;
  H := ClientHeight;
  if (W <= 0) or (H <= 0) then
    Exit;
  if (FBackPic = nil) or (FBackPic.Graphic = nil) or FBackPic.Graphic.Empty then
  begin
    ImgBack.Picture.Assign(nil);
    Color := $00E3F0DC;   { светло-зелёный }
    Exit;
  end;

  Bmp := TBitmap.Create;
  try
    Bmp.PixelFormat := pf24bit;
    Bmp.Width := W;
    Bmp.Height := H;
    Bmp.Canvas.StretchDraw(Rect(0, 0, W, H), FBackPic.Graphic);
    for Y := 0 to H - 1 do
    begin
      P := Bmp.ScanLine[Y];
      for X := 0 to W * 3 - 1 do
      begin
        P^ := (P^ * KEEP + 255 * (100 - KEEP)) div 100;
        Inc(P);
      end;
    end;
    ImgBack.Picture.Assign(Bmp);
  finally
    Bmp.Free;
  end;
end;

{ ---------------- Построение интерфейса ---------------- }

{ Таблица: все столбцы, кроме служебных Id_... }
procedure TForm4.BuildGrid;
var
  I: Integer;
  K: TDataSet;
  Col: TColumn;
begin
  K := DataModule4.Kyltyra;
  DBGrid1.Columns.Clear;
  for I := 0 to K.FieldCount - 1 do
  begin
    if IsServiceField(K.Fields[I].FieldName) then
      Continue;
    if K.Fields[I].DataType in [ftBlob, ftGraphic, ftMemo, ftWideMemo,
                                ftFmtMemo, ftBytes, ftVarBytes] then
      Continue;
    Col := DBGrid1.Columns.Add;
    Col.FieldName := K.Fields[I].FieldName;
    Col.Title.Caption := PrettyName(K.Fields[I].FieldName);
    Col.Title.Font.Style := [fsBold];
    if SameText(K.Fields[I].FieldName, FTitleField) then
      Col.Width := 190
    else
      Col.Width := 110;
  end;
end;

{ Карточка: пара подписей (название поля + значение) для каждого поля }
procedure TForm4.BuildCard;
var
  I, N: Integer;
  K: TDataSet;
  Cap, Val: TLabel;
begin
  K := DataModule4.Kyltyra;
  N := 0;
  for I := 0 to K.FieldCount - 1 do
  begin
    if IsServiceField(K.Fields[I].FieldName) then
      Continue;
    if SameText(K.Fields[I].FieldName, FTitleField) then
      Continue;

    Cap := TLabel.Create(Self);
    Cap.Parent := Self;
    Cap.Transparent := True;
    Cap.Font.Name := 'Tahoma';
    Cap.Font.Size := 9;
    Cap.Font.Style := [fsBold];
    Cap.Font.Color := $00306030;
    Cap.Caption := PrettyName(K.Fields[I].FieldName);

    Val := TLabel.Create(Self);
    Val.Parent := Self;
    Val.Transparent := True;
    Val.Font.Name := 'Tahoma';
    Val.Font.Size := 12;
    Val.Font.Color := clBlack;
    Val.AutoSize := False;
    Val.WordWrap := True;

    SetLength(FCaptions, N + 1);
    SetLength(FValues, N + 1);
    SetLength(FFieldNames, N + 1);
    FCaptions[N] := Cap;
    FValues[N] := Val;
    FFieldNames[N] := K.Fields[I].FieldName;
    Inc(N);
  end;
end;

{ Фотография культуры: img\kultura\<Название>.jpg (или .bmp) }
procedure TForm4.UpdatePhoto;
var
  Dir, Nm, Path: string;
  I: Integer;
begin
  ImgCulture.Picture.Assign(nil);
  ImgCulture.Visible := False;
  if (FTitleField = '') or DataModule4.Kyltyra.IsEmpty then
    Exit;

  Nm := Trim(DataModule4.Kyltyra.FieldByName(FTitleField).AsString);
  if Nm = '' then
    Exit;
  for I := 1 to Length(Nm) do
    if Pos(Nm[I], '\/:*?"<>|') > 0 then
      Nm[I] := '_';

  Dir := ExtractFilePath(Application.ExeName) + 'img\kultura\';
  Path := Dir + Nm + '.jpg';
  if not FileExists(Path) then
    Path := Dir + Nm + '.jpeg';
  if not FileExists(Path) then
    Path := Dir + Nm + '.bmp';
  if not FileExists(Path) then
    Exit;
  try
    ImgCulture.Picture.LoadFromFile(Path);
    ImgCulture.Visible := True;
  except
    ImgCulture.Picture.Assign(nil);
    ImgCulture.Visible := False;
  end;
end;

{ Сводка по участкам, на которых выращивается выбранная культура }
procedure TForm4.UpdateStat;
var
  Q: TADOQuery;
  IdF: TField;
  Cnt: Integer;
  Area: Double;
begin
  LabelStat.Caption := '';
  IdF := DataModule4.Kyltyra.FindField('Id_Культуры');
  if (IdF = nil) or DataModule4.Kyltyra.IsEmpty or
     (DataModule4.PoleTable = '') then
    Exit;

  Q := TADOQuery.Create(nil);
  try
    try
      Q.Connection := DataModule4.ADOConnection1;
      Q.SQL.Text :=
        'SELECT COUNT(*) AS N, SUM(`Площадь_Sга`) AS S FROM `' +
        DataModule4.PoleTable + '` WHERE `Культура` = ' +
        QuotedStr(IdF.AsString);
      Q.Open;
      Cnt := Q.FieldByName('N').AsInteger;
      if Q.FieldByName('S').IsNull then
        Area := 0
      else
        Area := Q.FieldByName('S').AsFloat;
      if Cnt = 0 then
        LabelStat.Caption := 'Эта культура пока не занята ни на одном участке.'
      else
        LabelStat.Caption :=
          'Участков с этой культурой: ' + IntToStr(Cnt) + #13#10 +
          'Общая площадь: ' + FormatFloat('#,##0.##', Area) + ' га';
    except
      LabelStat.Caption := '';
    end;
  finally
    Q.Free;
  end;
end;

{ Обновить правую часть окна под текущую запись }
procedure TForm4.UpdateCard;
var
  I, Y, Right: Integer;
  K: TDataSet;
  F: TField;
  S: string;
begin
  if not FBuilt then
    Exit;
  K := DataModule4.Kyltyra;
  Right := ClientWidth - CARD_RIGHT_MARGIN;

  if K.IsEmpty then
    LabelTitle.Caption := 'Нет данных'
  else
    LabelTitle.Caption := K.FieldByName(FTitleField).AsString;
  LabelTitle.Left := CARD_LEFT;
  LabelTitle.Width := Right - CARD_LEFT;

  UpdatePhoto;

  Y := 105;
  if ImgCulture.Visible then
  begin
    ImgCulture.SetBounds(CARD_LEFT, Y, PHOTO_W, PHOTO_H);
    Y := Y + PHOTO_H + 12;
  end;

  for I := 0 to High(FFieldNames) do
  begin
    F := K.FindField(FFieldNames[I]);
    if (F = nil) or K.IsEmpty then
      S := ''
    else if F.IsNull then
      S := '-'
    else if F.DataType = ftBoolean then
    begin
      if F.AsBoolean then S := 'Да' else S := 'Нет';
    end
    else
      S := F.DisplayText;
    if (S = '') and not K.IsEmpty then
      S := '-';

    FCaptions[I].SetBounds(CARD_LEFT, Y, Right - CARD_LEFT, 16);
    Inc(Y, 17);
    FValues[I].Caption := S;
    FValues[I].SetBounds(CARD_LEFT, Y, Right - CARD_LEFT, 22);
    { высота значения - по количеству строк текста }
    Canvas.Font.Assign(FValues[I].Font);
    FValues[I].Height :=
      ((Canvas.TextWidth(S) div (Right - CARD_LEFT)) + 1) *
      (Canvas.TextHeight('Wg') + 2) + 4;
    Inc(Y, FValues[I].Height + 6);
  end;

  LabelStat.SetBounds(CARD_LEFT, Y + 6, Right - CARD_LEFT, 40);

  if K.Active then
    LabelCount.Caption := 'Всего культур: ' + IntToStr(K.RecordCount)
  else
    LabelCount.Caption := '';
  UpdateStat;
end;

{ ---------------- События формы ---------------- }

procedure TForm4.FormCreate(Sender: TObject);
begin
  FBuilt := False;
  LoadBackground;
end;

procedure TForm4.FormDestroy(Sender: TObject);
begin
  FBackPic.Free;
end;

procedure TForm4.FormShow(Sender: TObject);
begin
  { ОБНОВЛЕНИЕ: при каждом открытии справочника читаем «Культура» из MySQL заново }
  if DataModule4.EnsureConnection then
    try
      DataModule4.RefreshTable(DataModule4.Kyltyra);
    except
      on E: Exception do
        DataModule4.ShowDbError('Не удалось обновить справочник «Культура».', E);
    end;

  if not DataModule4.Kyltyra.Active then
  begin
    MessageDlg('Таблица «Культура» не открыта.', mtError, [mbOK], 0);
    Exit;
  end;
  if not FBuilt then
  begin
    FTitleField := FindTitleField;
    BuildGrid;
    BuildCard;
    FBuilt := True;
  end;
  PaintBackground;
  EditSearch.Clear;
  UpdateCard;
end;

procedure TForm4.FormResize(Sender: TObject);
begin
  if Visible then
  begin
    PaintBackground;
    UpdateCard;
  end;
end;

procedure TForm4.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caHide;
  if not Application.Terminated then
    Form1.Show;
end;

procedure TForm4.DS1DataChange(Sender: TObject; Field: TField);
begin
  { реагируем только на смену записи, а не на правку отдельного поля }
  if (Field = nil) and Visible then
    UpdateCard;
end;

procedure TForm4.EditSearchChange(Sender: TObject);
begin
  if (not DataModule4.Kyltyra.Active) or (FTitleField = '') then
    Exit;
  if Trim(EditSearch.Text) = '' then
    Exit;
  DataModule4.Kyltyra.Locate(FTitleField, Trim(EditSearch.Text),
    [loCaseInsensitive, loPartialKey]);
end;

procedure TForm4.ButtonRefreshClick(Sender: TObject);
begin
  { кнопка «Обновить»: перечитать справочник из MySQL (позиция сохраняется) }
  if DataModule4.EnsureConnection then
    try
      DataModule4.RefreshTable(DataModule4.Kyltyra);
    except
      on E: Exception do
        DataModule4.ShowDbError('Не удалось обновить справочник «Культура».', E);
    end;
  UpdateCard;
end;

procedure TForm4.ButtonBackClick(Sender: TObject);
begin
  Close;
end;

end.

