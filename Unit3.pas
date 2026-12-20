unit Unit3;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ExtCtrls, Buttons, StdCtrls, Grids, DBGrids, DB,
  jpeg, Printers;   // <-- ДОБАВЛЕНО: jpeg (иконки карты), Printers (печать отчёта)

type
  { ===== ДОБАВЛЕНО: окно предварительного просмотра отчёта =====
    Создаётся целиком из кода, поэтому отдельный Unit/форма не нужны. }
  TReportPageEvent = procedure(Bmp: TBitmap; PageNo: Integer) of object;

  TReportPreview = class(TForm)
  private
    FImg: TImage;
    FInfo: TLabel;
    FBtnPrev, FBtnNext, FBtnPrint, FBtnClose: TButton;
    FPage, FCount: Integer;
    FOnPaintPage: TReportPageEvent;
    FOnPrint: TNotifyEvent;
    procedure ShowPage(N: Integer);
    procedure PrevClick(Sender: TObject);
    procedure NextClick(Sender: TObject);
    procedure PrintClick(Sender: TObject);
    procedure CloseClick(Sender: TObject);
  public
    constructor CreatePreview(AOwner: TComponent; APageCount: Integer;
      APaint: TReportPageEvent; APrint: TNotifyEvent);
  end;

  TForm3 = class(TForm)
    DBGrid1: TDBGrid;
    Button5: TButton;
    GroupBox1: TGroupBox;
    Edit1: TEdit;
    BitBtn1: TBitBtn;
    Panel1: TPanel;
    BitBtn2: TBitBtn;
    BitBtn3: TBitBtn;
    BitBtn5: TBitBtn;
    BitBtn4: TBitBtn;
    BitBtn6: TBitBtn;        // <-- ДОБАВЛЕНО: кнопка «Отчёт»
    GroupBox2: TGroupBox;    // <-- ДОБАВЛЕНО: рамка справа от таблицы
    ImgMap: TImage;          // <-- ДОБАВЛЕНО: иконка местности
    LblMap: TLabel;          // <-- ДОБАВЛЕНО: подпись под иконкой (РАЙОН)
    LblKad: TLabel;          // <-- ИСПРАВЛЕНО: вторая строка подписи (кадастровый номер)
    procedure BitBtn1Click(Sender: TObject);
    procedure BitBtn4Click(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
    procedure BitBtn3Click(Sender: TObject);
    procedure BitBtn5Click(Sender: TObject);
    procedure BitBtn6Click(Sender: TObject);   // <-- ДОБАВЛЕНО
    procedure Button5Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    function DistrictKey: string;
    function FindInZapros(const S: string): Boolean;
    procedure RefreshZapros;
    procedure ShowAllRecords;
    function SyncFromServer: Boolean;   // <-- ДОБАВЛЕНО: обновить данные из MySQL

  private
    { ---- ДОБАВЛЕНО: иконка местности ---- }
    FShowAll: Boolean;        // True, когда показаны «Все районы»
    FLastIcon: string;        // какой файл уже загружен (чтобы не читать повторно)
    function ImgDir: string;
    function DistrictIndex(const S: string): Integer;
    function RecordDistrict: Integer;
    function RecordDistrictName: string;                                   // <-- ИСПРАВЛЕНО
    function DistrictTitle(Idx: Integer; const DbName: string): string;    // <-- ИСПРАВЛЕНО
    procedure LoadMapPicture(const FileName: string);
    procedure UpdateMapIcon;
    procedure ZaprosDataChange(Sender: TObject; Field: TField);

  private
    { ---- ДОБАВЛЕНО: отчёт A4 (чёрно-белый) ---- }
    FRepHead: array of string;            // заголовки столбцов
    FRepMm: array of Double;              // ширины столбцов, мм
    FRepAlign: array of Integer;          // 0 - слева, 1 - по центру, 2 - справа
    FRepRows: array of array of string;   // данные таблицы
    FRepSumHa: Double;
    FRepHasHa: Boolean;
    function CollectReportData: Boolean;
    function ReportPageCount: Integer;
    function ReportRaionTitle: string;
    procedure RenderPage(C: TCanvas; PageNo, DpiX, DpiY, OffX, OffY: Integer);
    procedure PaintPreviewPage(Bmp: TBitmap; PageNo: Integer);
    procedure SetPrinterA4Landscape;
    procedure PrintReport(Sender: TObject);
  public
    RaionName: string;
  end;

var
  Form3: TForm3;

implementation

uses Dm, Unit2, Unit5;

{$R *.dfm}

const
  { ---- макет листа A4 (альбомная ориентация), размеры в миллиметрах ---- }
  PAGE_W_MM = 297.0;
  PAGE_H_MM = 210.0;
  MARG_L    = 20.0;    // слева больше - под подшивку
  MARG_R    = 10.0;
  MARG_T    = 12.0;
  MARG_B    = 10.0;
  HEAD_H    = 24.0;    // блок заголовка отчёта
  TBLHEAD_H = 10.0;    // шапка таблицы
  ROW_H     = 6.5;     // высота строки таблицы
  FOOT_H    = 14.0;    // место под «Итого» и номер страницы
  NUM_W     = 12.0;    // ширина столбца «№ п/п»

  { ---- коды GetDeviceCaps (на случай, если их нет в вашем Windows.pas) ---- }
  CAP_OFFSET_X = 112;   // PHYSICALOFFSETX
  CAP_OFFSET_Y = 113;   // PHYSICALOFFSETY

  { ---- размер страницы предпросмотра: A4 при 96 dpi ---- }
  PREV_DPI = 96;
  PREV_W   = 1122;
  PREV_H   = 794;

{ ====================================================================
  Окно предварительного просмотра
  ==================================================================== }

constructor TReportPreview.CreatePreview(AOwner: TComponent;
  APageCount: Integer; APaint: TReportPageEvent; APrint: TNotifyEvent);
var
  Pnl: TPanel;
  Box: TScrollBox;

  function MakeBtn(const Cap: string; X, W: Integer;
    Click: TNotifyEvent): TButton;
  begin
    Result := TButton.Create(Self);
    Result.Parent := Pnl;
    Result.SetBounds(X, 8, W, 26);
    Result.Caption := Cap;
    Result.OnClick := Click;
  end;

begin
  inherited CreateNew(AOwner);
  Caption := 'Предварительный просмотр отчёта (лист A4)';
  Position := poScreenCenter;
  ClientWidth := 1160;
  ClientHeight := 760;
  FCount := APageCount;
  if FCount < 1 then
    FCount := 1;
  FOnPaintPage := APaint;
  FOnPrint := APrint;

  Pnl := TPanel.Create(Self);
  Pnl.Parent := Self;
  Pnl.Align := alTop;
  Pnl.Height := 42;
  Pnl.BevelOuter := bvNone;

  FBtnPrev := MakeBtn('< Назад', 8, 80, PrevClick);
  FBtnNext := MakeBtn('Вперёд >', 94, 80, NextClick);

  FInfo := TLabel.Create(Self);
  FInfo.Parent := Pnl;
  FInfo.SetBounds(190, 14, 150, 16);

  FBtnPrint := MakeBtn('Печать...', 360, 100, PrintClick);
  FBtnClose := MakeBtn('Закрыть', 466, 90, CloseClick);

  Box := TScrollBox.Create(Self);
  Box.Parent := Self;
  Box.Align := alClient;
  Box.Color := clBtnShadow;

  FImg := TImage.Create(Self);
  FImg.Parent := Box;
  FImg.SetBounds(12, 12, PREV_W, PREV_H);

  ShowPage(1);
end;

procedure TReportPreview.ShowPage(N: Integer);
var
  Bmp: TBitmap;
begin
  if N < 1 then
    N := 1;
  if N > FCount then
    N := FCount;
  FPage := N;
  Bmp := TBitmap.Create;
  try
    Bmp.PixelFormat := pf24bit;
    Bmp.Width := PREV_W;
    Bmp.Height := PREV_H;
    if Assigned(FOnPaintPage) then
      FOnPaintPage(Bmp, FPage);
    FImg.Picture.Bitmap.Assign(Bmp);
  finally
    Bmp.Free;
  end;
  FInfo.Caption := Format('Страница %d из %d', [FPage, FCount]);
  FBtnPrev.Enabled := FPage > 1;
  FBtnNext.Enabled := FPage < FCount;
end;

procedure TReportPreview.PrevClick(Sender: TObject);
begin
  ShowPage(FPage - 1);
end;

procedure TReportPreview.NextClick(Sender: TObject);
begin
  ShowPage(FPage + 1);
end;

procedure TReportPreview.PrintClick(Sender: TObject);
begin
  if Assigned(FOnPrint) then
    FOnPrint(Self);
end;

procedure TReportPreview.CloseClick(Sender: TObject);
begin
  Close;
end;

{ ====================================================================
  Форма 3: исходный код + доработки
  ==================================================================== }

{ Из названия района берем первое слово: "Опытное Поле" -> "Опытное",
  "Бирофельд-александровка" -> "Бирофельд" }
function TForm3.DistrictKey: string;
var
  S: string;
  P: Integer;
begin
  S := Trim(RaionName);
  P := Pos('-', S);
  if P > 0 then
    S := Trim(Copy(S, 1, P - 1));
  P := Pos(' ', S);
  if P > 0 then
    S := Copy(S, 1, P - 1);
  Result := S;
end;

{ Перечитать данные из MySQL (Open Server): справочники, таблицу участков и
  список участков выбранного района (или всех районов). Позиция в таблице
  сохраняется. }
function TForm3.SyncFromServer: Boolean;
begin
  Result := DataModule4.RefreshPoles;
  if not Result then
    Exit;
  if FShowAll then
    ShowAllRecords
  else
    RefreshZapros;
end;

procedure TForm3.RefreshZapros;
begin
  try
    DataModule4.OpenZapros(DistrictKey);
    Panel1.Caption := RaionName;
    FShowAll := False;                       // <-- ДОБАВЛЕНО
    UpdateMapIcon;                           // <-- ИСПРАВЛЕНО: подпись района после смены режима
  except
    on E: Exception do
      MessageDlg('Не удалось загрузить список участков: ' + E.Message,
        mtError, [mbOK], 0);
  end;
end;

procedure TForm3.ShowAllRecords;
begin
  try
    DataModule4.OpenZapros('');
    Panel1.Caption := 'Все районы';
    FShowAll := True;                        // <-- ДОБАВЛЕНО
    UpdateMapIcon;                           // <-- ИСПРАВЛЕНО: подпись района после смены режима
  except
    on E: Exception do
      MessageDlg('Не удалось загрузить список участков: ' + E.Message,
        mtError, [mbOK], 0);
  end;
end;

function TForm3.FindInZapros(const S: string): Boolean;
var
  N, Code: Integer;
begin
  Result := False;
  if not DataModule4.Zapros.Active then
    Exit;
  if DataModule4.Zapros.Locate('Кадастровый_номер', S, [loPartialKey]) then
  begin
    Result := True;
    Exit;
  end;
  Val(S, N, Code);
  if Code = 0 then
    Result := DataModule4.Zapros.Locate('Номер_поля', N, []);
end;

procedure TForm3.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caHide;
  Form2.Show;
end;

procedure TForm3.FormShow(Sender: TObject);
begin
  if RaionName = '' then
    RaionName := 'Опытное Поле';
  { ДОБАВЛЕНО: при каждом переходе по строке таблицы обновляем иконку }
  DataModule4.Zapros_sors.OnDataChange := ZaprosDataChange;
  { ОБНОВЛЕНИЕ: при каждом открытии формы заново читаем данные из MySQL
    (Open Server) - справочники, участки и запрос по району }
  FShowAll := False;                         { показываем район, выбранный на форме 2 }
  SyncFromServer;
  UpdateMapIcon;                             // <-- ДОБАВЛЕНО
end;

{ «Добавить» }
procedure TForm3.BitBtn3Click(Sender: TObject);
begin
  if not DataModule4.Glavnai.Active then
  begin
    MessageDlg('База данных не открыта.', mtError, [mbOK], 0);
    Exit;
  end;
  { актуализируем справочники и таблицу перед открытием формы }
  if not DataModule4.RefreshPoles then
    Exit;
  try
    DataModule4.Glavnai.Append;
  except
    on E: Exception do
    begin
      DataModule4.ShowDbError('Не удалось добавить запись.', E);
      Exit;
    end;
  end;

  if Dobavlen.ShowModal = mrOk then
  begin
    { запись сохранена - перечитываем таблицу и список участков из MySQL }
    FLastIcon := '';                         // <-- ДОБАВЛЕНО: картинка участка могла появиться/измениться на диске
    SyncFromServer;
    if (not DataModule4.Zapros.IsEmpty) then
    begin
      DataModule4.Zapros.Last;               // новая запись - в конце списка
      UpdateMapIcon;                         // <-- ДОБАВЛЕНО: сразу показать картинку нового участка
    end;
  end
  else
  begin
    if DataModule4.Glavnai.State in [dsEdit, dsInsert] then
      DataModule4.Glavnai.Cancel;
    SyncFromServer;
  end;
end;

{ «Изменить» }
procedure TForm3.BitBtn2Click(Sender: TObject);
var
  Id: Integer;
begin
  if (not DataModule4.Zapros.Active) or DataModule4.Zapros.IsEmpty then
  begin
    MessageDlg('Нет записей для изменения.', mtInformation, [mbOK], 0);
    Exit;
  end;
  if not DataModule4.Glavnai.Active then
  begin
    MessageDlg('База данных не открыта.', mtError, [mbOK], 0);
    Exit;
  end;

  Id := DataModule4.Zapros.FieldByName('Id_Поля').AsInteger;

  { актуализируем данные: запись могли изменить или удалить в phpMyAdmin }
  if not SyncFromServer then
    Exit;

  if (not DataModule4.Zapros.Locate('Id_Поля', Id, [])) or
     (not DataModule4.Glavnai.Locate('Id_Поля', Id, [])) then
  begin
    MessageDlg('Запись уже удалена в базе данных. Список обновлён.',
      mtInformation, [mbOK], 0);
    Exit;
  end;

  try
    DataModule4.Glavnai.Edit;
  except
    on E: Exception do
    begin
      DataModule4.ShowDbError('Не удалось начать изменение записи.', E);
      Exit;
    end;
  end;

  if Dobavlen.ShowModal <> mrOk then
  begin
    if DataModule4.Glavnai.State in [dsEdit, dsInsert] then
      DataModule4.Glavnai.Cancel;
  end;
  { после изменения (или отмены) заново читаем данные из MySQL }
  SyncFromServer;
  DataModule4.Zapros.Locate('Id_Поля', Id, []);
end;

{ «Удалить» }
procedure TForm3.Button5Click(Sender: TObject);
var
  Id: Integer;
begin
  if (not DataModule4.Zapros.Active) or DataModule4.Zapros.IsEmpty then
  begin
    MessageDlg('Нет записей для удаления.', mtInformation, [mbOK], 0);
    Exit;
  end;

  Id := DataModule4.Zapros.FieldByName('Id_Поля').AsInteger;

  { актуализируем данные перед удалением }
  if not SyncFromServer then
    Exit;
  if not DataModule4.Zapros.Locate('Id_Поля', Id, []) then
  begin
    MessageDlg('Запись уже удалена в базе данных. Список обновлён.',
      mtInformation, [mbOK], 0);
    Exit;
  end;

  if MessageDlg('Удалить выбранную запись?', mtConfirmation,
    [mbYes, mbNo], 0) <> mrYes then
    Exit;

  if not DataModule4.Glavnai.Locate('Id_Поля', Id, []) then
  begin
    MessageDlg('Запись не найдена в основной таблице.', mtInformation,
      [mbOK], 0);
    Exit;
  end;

  try
    DataModule4.Glavnai.Delete;
  except
    on E: Exception do
      DataModule4.ShowDbError('Не удалось удалить запись.', E);
  end;
  { в любом случае (успех или ошибка) - заново читаем данные из MySQL }
  SyncFromServer;
end;

{ «Найти» }
procedure TForm3.BitBtn1Click(Sender: TObject);
var
  S: string;
begin
  S := Trim(Edit1.Text);
  { поиск всегда идёт по свежим данным из MySQL }
  if not SyncFromServer then
    Exit;
  if S = '' then
    Exit;
  if FindInZapros(S) then
    Exit;
  { В выбранном районе не нашли - ищем по всем записям }
  ShowAllRecords;
  if FindInZapros(S) then
    Exit;
  MessageDlg('Запись не найдена: ' + S, mtInformation, [mbOK], 0);
end;

procedure TForm3.BitBtn4Click(Sender: TObject);
begin
  ShowAllRecords;
end;

procedure TForm3.BitBtn5Click(Sender: TObject);
begin
  Hide;
  Form2.Show;
end;

{ ====================================================================
  ДОБАВЛЕНО: иконка местности, зависящая от выбранной записи
  Порядок поиска картинки:
    1) img\kad\<Кадастровый номер>.jpg   (двоеточия заменяются на «_»)
    2) img\raion_N.jpg                   (N = 1..5 - район записи)
    3) img\raion_0.jpg                   (вся карта ЕАО)
  ==================================================================== }

function TForm3.ImgDir: string;
begin
  Result := ExtractFilePath(Application.ExeName) + 'img\';
end;

const
  { ИСПРАВЛЕНО: полные названия районов для подписи (индекс = номер в raion_N.jpg) }
  DistrictNames: array[1..5] of string = (
    'Биробиджанский район', 'Смидовичский район', 'Ленинский район',
    'Октябрьский район', 'Облученский район');

{ По тексту определяем номер района (0 - не определён) }
function TForm3.DistrictIndex(const S: string): Integer;
var
  L: string;
begin
  L := AnsiLowerCase(S);
  Result := 0;
  if Pos('биробиджан', L) > 0 then
    Result := 1
  else if Pos('смидович', L) > 0 then
    Result := 2
  else if Pos('ленин', L) > 0 then
    Result := 3
  else if Pos('октябр', L) > 0 then
    Result := 4
  else if Pos('облучен', L) > 0 then
    Result := 5;
end;

{ Район текущей записи: сначала основной столбец «Районы_Биробиджана»,
  затем (если он не распознан) дополнительный столбец справочника районов,
  в конце - район, выбранный на предыдущей форме.
  ИСПРАВЛЕНО: раньше столбцы перебирались с конца, и дополнительный столбец
  мог «перебить» основной и дать неверный район. }
function TForm3.RecordDistrict: Integer;
var
  Z: TDataSet;
  F: TField;
  I: Integer;
begin
  Result := 0;
  Z := DataModule4.Zapros;
  if Z.Active and (not Z.IsEmpty) then
  begin
    F := Z.FindField('Районы_Биробиджана');
    if F <> nil then
      for I := F.Index to Z.FieldCount - 1 do
      begin
        Result := DistrictIndex(Z.Fields[I].AsString);
        if Result > 0 then
          Exit;
      end;
  end;
  if not FShowAll then
    Result := DistrictIndex(RaionName);
end;

{ Название района ТАК, КАК ОНО ЗАПИСАНО В БАЗЕ (для подписи под картинкой) }
function TForm3.RecordDistrictName: string;
var
  F: TField;
begin
  Result := '';
  if DataModule4.Zapros.Active and (not DataModule4.Zapros.IsEmpty) then
  begin
    F := DataModule4.Zapros.FindField('Районы_Биробиджана');
    if (F <> nil) and (not F.IsNull) then
      Result := Trim(F.AsString);
  end;
  if (Result = '') and (not FShowAll) then
    Result := Trim(RaionName);
end;

{ Текст подписи района: известный район - полное название; неизвестный -
  то, что записано в базе; если в базе пусто - явная пометка.
  ИСПРАВЛЕНО: раньше при нераспознанном районе всегда писалось
  «Еврейская автономная область», что вводило в заблуждение. }
function TForm3.DistrictTitle(Idx: Integer; const DbName: string): string;
begin
  if (Idx >= 1) and (Idx <= 5) then
    Result := DistrictNames[Idx]
  else if DbName <> '' then
    Result := DbName
  else
    Result := 'Район не указан';
end;

procedure TForm3.LoadMapPicture(const FileName: string);
begin
  if FileName = FLastIcon then
    Exit;
  FLastIcon := FileName;
  try
    if FileExists(FileName) then
      ImgMap.Picture.LoadFromFile(FileName)
    else
      ImgMap.Picture.Assign(nil);
  except
    ImgMap.Picture.Assign(nil);
  end;
end;

{ ИСПРАВЛЕНО: подпись района выводится ВСЕГДА - и для картинки района, и для
  собственной картинки участка (раньше при картинке участка район пропадал).
  Картинка выбирается отдельно:
    1) img\kad\<кадастровый номер>.jpg
    2) img\raion_N.jpg   (если файла нет - img\raion_0.jpg)
    3) img\raion_0.jpg }
procedure TForm3.UpdateMapIcon;
var
  Z: TDataSet;
  Kad, Safe, FN, DbName: string;
  Idx: Integer;
  F: TField;
  HasRec: Boolean;
begin
  Z := DataModule4.Zapros;
  HasRec := Z.Active and (not Z.IsEmpty);
  Kad := '';
  DbName := '';
  Idx := 0;

  if HasRec then
  begin
    DbName := RecordDistrictName;
    Idx := RecordDistrict;
    F := Z.FindField('Кадастровый_номер');
    if F <> nil then
      Kad := Trim(F.AsString);
  end
  else if not FShowAll then
    Idx := DistrictIndex(RaionName);     { список пуст - показываем выбранный район }

  { --- подпись под картинкой: район (крупно) + кадастровый номер --- }
  if HasRec or (Idx > 0) then
    LblMap.Caption := DistrictTitle(Idx, DbName)
  else
    LblMap.Caption := 'Еврейская автономная область';
  if Kad <> '' then
    LblKad.Caption := 'Участок ' + Kad
  else
    LblKad.Caption := '';

  { --- картинка --- }
  FN := '';
  if Kad <> '' then
  begin
    Safe := StringReplace(Kad, ':', '_', [rfReplaceAll]);
    Safe := StringReplace(Safe, '/', '_', [rfReplaceAll]);
    Safe := StringReplace(Safe, '\', '_', [rfReplaceAll]);
    Safe := StringReplace(Safe, ' ', '', [rfReplaceAll]);
    FN := ImgDir + 'kad\' + Safe + '.jpg';
    if not FileExists(FN) then
      FN := '';
  end;
  if FN = '' then
  begin
    FN := ImgDir + 'raion_' + IntToStr(Idx) + '.jpg';
    if (Idx > 0) and (not FileExists(FN)) then
      FN := ImgDir + 'raion_0.jpg';
  end;
  LoadMapPicture(FN);
end;

procedure TForm3.ZaprosDataChange(Sender: TObject; Field: TField);
begin
  { Field = nil - перешли на другую запись (а не правят значение поля) }
  if Field = nil then
    UpdateMapIcon;
end;

{ ====================================================================
  ДОБАВЛЕНО: отчёт (A4, чёрно-белый) по данным таблицы
  ==================================================================== }

function TForm3.ReportRaionTitle: string;
begin
  if FShowAll then
    Result := 'Все районы'
  else
    Result := Trim(RaionName);
end;

{ Забираем данные из набора записей в массивы - выводим ровно то,
  что сейчас видно в DBGrid1 (те же столбцы и тот же фильтр района) }
function TForm3.CollectReportData: Boolean;
var
  Z: TDataSet;
  I, N, ColCnt, Row: Integer;
  Cols: array of TField;
  Wts: array of Integer;
  SumW, Usable: Double;
  Bm: TBookmark;
  HaFld, Fld: TField;
  B: Boolean;
  S: string;
begin
  Result := False;
  Z := DataModule4.Zapros;
  if (not Z.Active) or Z.IsEmpty then
  begin
    MessageDlg('Нет данных для отчёта.', mtInformation, [mbOK], 0);
    Exit;
  end;

  { --- какие столбцы выводить --- }
  ColCnt := 0;
  SetLength(Cols, DBGrid1.Columns.Count);
  SetLength(Wts, DBGrid1.Columns.Count);
  SetLength(FRepHead, DBGrid1.Columns.Count + 1);
  FRepHead[0] := '№ п/п';
  for I := 0 to DBGrid1.Columns.Count - 1 do
    if DBGrid1.Columns[I].Visible and (DBGrid1.Columns[I].Field <> nil) then
    begin
      Cols[ColCnt] := DBGrid1.Columns[I].Field;
      Wts[ColCnt] := DBGrid1.Columns[I].Width;
      FRepHead[ColCnt + 1] := StringReplace(DBGrid1.Columns[I].Title.Caption,
        '_', ' ', [rfReplaceAll]);
      Inc(ColCnt);
    end;
  if ColCnt = 0 then
    Exit;
  SetLength(FRepHead, ColCnt + 1);

  { --- ширины столбцов (мм) и выравнивание --- }
  SetLength(FRepMm, ColCnt + 1);
  SetLength(FRepAlign, ColCnt + 1);
  Usable := PAGE_W_MM - MARG_L - MARG_R - NUM_W;
  SumW := 0;
  for I := 0 to ColCnt - 1 do
    SumW := SumW + Wts[I];
  FRepMm[0] := NUM_W;
  FRepAlign[0] := 1;
  for I := 0 to ColCnt - 1 do
  begin
    FRepMm[I + 1] := Usable * Wts[I] / SumW;
    if Cols[I] is TBooleanField then
      FRepAlign[I + 1] := 1
    else if (Cols[I] is TNumericField) then
      FRepAlign[I + 1] := 2
    else
      FRepAlign[I + 1] := 0;
  end;

  { --- строки --- }
  FRepSumHa := 0;
  HaFld := Z.FindField('Площадь_Sга');
  FRepHasHa := (HaFld <> nil) and (HaFld is TNumericField);
  N := 0;
  SetLength(FRepRows, 0);

  Z.DisableControls;
  Bm := Z.GetBookmark;
  try
    Z.First;
    while not Z.Eof do
    begin
      if N >= Length(FRepRows) then
        SetLength(FRepRows, N + 256);
      SetLength(FRepRows[N], ColCnt + 1);
      FRepRows[N][0] := IntToStr(N + 1);
      for I := 0 to ColCnt - 1 do
      begin
        Fld := Cols[I];
        if Fld.IsNull then
          S := ''
        else if Fld is TBooleanField then
        begin
          if Fld.AsBoolean then S := 'Да' else S := 'Нет';
        end
        else if SameText(Fld.FieldName, 'Занято') and (Fld is TNumericField) then
        begin
          B := Fld.AsFloat <> 0;
          if B then S := 'Да' else S := 'Нет';
        end
        else
          S := Fld.DisplayText;
        FRepRows[N][I + 1] := S;
      end;
      if FRepHasHa and (not HaFld.IsNull) then
        FRepSumHa := FRepSumHa + HaFld.AsFloat;
      Inc(N);
      Z.Next;
    end;
  finally
    if Z.BookmarkValid(Bm) then
      Z.GotoBookmark(Bm);
    Z.FreeBookmark(Bm);
    Z.EnableControls;
  end;
  SetLength(FRepRows, N);
  Row := N;
  Result := Row > 0;
end;

function TForm3.ReportPageCount: Integer;
var
  RPP: Integer;
begin
  RPP := Trunc((PAGE_H_MM - MARG_T - MARG_B - HEAD_H - TBLHEAD_H - FOOT_H) / ROW_H);
  Result := (Length(FRepRows) + RPP - 1) div RPP;
  if Result < 1 then
    Result := 1;
end;

{ Рисует одну страницу отчёта на любом Canvas (экран / принтер).
  DpiX, DpiY - разрешение; OffX, OffY - непечатаемое поле принтера в пикселях
  (для экрана 0). Всё - только чёрное на белом. }
procedure TForm3.RenderPage(C: TCanvas; PageNo, DpiX, DpiY, OffX, OffY: Integer);
var
  RPP, First, Last, ColCnt, I, J, PenW, PadPx, XL, XR, TblTop, YT, YB, YMid: Integer;
  XPos: array of Integer;
  Cum: Double;
  S, S1, S2, Tot: string;

  function MX(Mm: Double): Integer;
  begin
    Result := Round(Mm * DpiX / 25.4) - OffX;
  end;

  function MY(Mm: Double): Integer;
  begin
    Result := Round(Mm * DpiY / 25.4) - OffY;
  end;

  function FH(Pt: Double): Integer;     // высота шрифта в пикселях
  begin
    Result := -Round(Pt * DpiY / 72);
  end;

  { текст в прямоугольнике с обрезкой; Align: 0 слева, 1 центр, 2 справа }
  procedure Txt(L, T, R, B: Integer; const Text: string; Align: Integer);
  var
    X, Y, W: Integer;
  begin
    W := C.TextWidth(Text);
    case Align of
      1: X := L + ((R - L) - W) div 2;
      2: X := R - PadPx - W;
    else
      X := L + PadPx;
    end;
    Y := T + ((B - T) - C.TextHeight('Wg')) div 2;
    C.TextRect(Rect(L + 1, T + 1, R, B), X, Y, Text);
  end;

  procedure HLine(Y: Integer);
  begin
    C.MoveTo(XL, Y);
    C.LineTo(XR, Y);
  end;

begin
  RPP := Trunc((PAGE_H_MM - MARG_T - MARG_B - HEAD_H - TBLHEAD_H - FOOT_H) / ROW_H);
  First := (PageNo - 1) * RPP;
  Last := First + RPP - 1;
  if Last > High(FRepRows) then
    Last := High(FRepRows);
  ColCnt := Length(FRepHead);

  PenW := Round(0.2 * DpiX / 25.4);
  if PenW < 1 then
    PenW := 1;
  PadPx := Round(1.2 * DpiX / 25.4);

  { --- белый лист, чёрное перо, прозрачная кисть для текста --- }
  C.Brush.Style := bsSolid;
  C.Brush.Color := clWhite;
  C.FillRect(Rect(MX(0), MY(0), MX(PAGE_W_MM), MY(PAGE_H_MM)));
  C.Pen.Color := clBlack;
  C.Pen.Style := psSolid;
  C.Pen.Width := PenW;
  C.Font.Name := 'Arial';
  C.Font.Color := clBlack;
  C.Brush.Style := bsClear;

  XL := MX(MARG_L);
  XR := MX(PAGE_W_MM - MARG_R);

  { --- заголовок --- }
  C.Font.Style := [fsBold];
  C.Font.Height := FH(15);
  Txt(XL, MY(MARG_T), XR, MY(MARG_T + 8), 'ОТЧЁТ ПО ЗЕМЕЛЬНЫМ УЧАСТКАМ', 1);
  C.Font.Style := [];
  C.Font.Height := FH(10.5);
  Txt(XL, MY(MARG_T + 9), XR, MY(MARG_T + 15), 'Район: ' + ReportRaionTitle, 0);
  Txt(XL, MY(MARG_T + 9), XR, MY(MARG_T + 15),
    'Дата формирования: ' + FormatDateTime('dd.mm.yyyy hh:nn', Now), 2);
  Txt(XL, MY(MARG_T + 15), XR, MY(MARG_T + 21),
    'Всего записей: ' + IntToStr(Length(FRepRows)), 0);

  { --- координаты столбцов --- }
  SetLength(XPos, ColCnt + 1);
  Cum := MARG_L;
  XPos[0] := MX(Cum);
  for I := 0 to ColCnt - 1 do
  begin
    Cum := Cum + FRepMm[I];
    XPos[I + 1] := MX(Cum);
  end;
  XR := XPos[ColCnt];

  TblTop := Round(MARG_T + HEAD_H);

  { --- шапка таблицы --- }
  C.Font.Style := [fsBold];
  C.Font.Height := FH(9);
  YT := MY(TblTop);
  YB := MY(TblTop + TBLHEAD_H);
  YMid := (YT + YB) div 2;
  for J := 0 to ColCnt - 1 do
  begin
    S := FRepHead[J];
    if (C.TextWidth(S) > XPos[J + 1] - XPos[J] - 2 * PadPx) and (Pos(' ', S) > 0) then
    begin
      S1 := Copy(S, 1, Pos(' ', S) - 1);
      S2 := Copy(S, Pos(' ', S) + 1, MaxInt);
      Txt(XPos[J], YT, XPos[J + 1], YMid, S1, 1);
      Txt(XPos[J], YMid, XPos[J + 1], YB, S2, 1);
    end
    else
      Txt(XPos[J], YT, XPos[J + 1], YB, S, 1);
  end;

  { --- строки --- }
  C.Font.Style := [];
  C.Font.Height := FH(9);
  for I := First to Last do
  begin
    YT := MY(TblTop + TBLHEAD_H + (I - First) * ROW_H);
    YB := MY(TblTop + TBLHEAD_H + (I - First + 1) * ROW_H);
    for J := 0 to ColCnt - 1 do
      Txt(XPos[J], YT, XPos[J + 1], YB, FRepRows[I][J], FRepAlign[J]);
    HLine(YB);
  end;

  { --- линии сетки --- }
  C.Pen.Width := PenW * 2;
  HLine(MY(TblTop));
  HLine(MY(TblTop + TBLHEAD_H));
  C.Pen.Width := PenW;
  if Last >= First then
    YB := MY(TblTop + TBLHEAD_H + (Last - First + 1) * ROW_H)
  else
    YB := MY(TblTop + TBLHEAD_H);
  for J := 0 to ColCnt do
  begin
    C.MoveTo(XPos[J], MY(TblTop));
    C.LineTo(XPos[J], YB);
  end;
  C.Pen.Width := PenW * 2;
  HLine(YB);
  C.Pen.Width := PenW;

  { --- итоги - на последней странице --- }
  if PageNo = ReportPageCount then
  begin
    Tot := 'Итого участков: ' + IntToStr(Length(FRepRows));
    if FRepHasHa then
      Tot := Tot + '.   Общая площадь: ' + FormatFloat('#,##0.00', FRepSumHa) + ' га';
    C.Font.Style := [fsBold];
    C.Font.Height := FH(10);
    Txt(XL, YB + MY(2) - MY(0), XR, YB + MY(9) - MY(0), Tot, 0);
  end;

  { --- номер страницы --- }
  C.Font.Style := [];
  C.Font.Height := FH(8);
  Txt(XL, MY(PAGE_H_MM - MARG_B - 5), XR, MY(PAGE_H_MM - MARG_B),
    'Страница ' + IntToStr(PageNo) + ' из ' + IntToStr(ReportPageCount), 2);
end;

procedure TForm3.PaintPreviewPage(Bmp: TBitmap; PageNo: Integer);
begin
  RenderPage(Bmp.Canvas, PageNo, PREV_DPI, PREV_DPI, 0, 0);
end;

{ Просим принтер печатать на A4, альбомная ориентация }
procedure TForm3.SetPrinterA4Landscape;
var
  Device, Driver, Port: array[0..255] of Char;
  HDevMode: THandle;
  DevMode: PDeviceMode;
begin
  Printer.GetPrinter(Device, Driver, Port, HDevMode);
  if HDevMode <> 0 then
  begin
    DevMode := GlobalLock(HDevMode);
    if DevMode <> nil then
    try
      DevMode^.dmFields := DevMode^.dmFields or DM_PAPERSIZE or DM_ORIENTATION;
      DevMode^.dmPaperSize := DMPAPER_A4;
      DevMode^.dmOrientation := DMORIENT_LANDSCAPE;
    finally
      GlobalUnlock(HDevMode);
    end;
    Printer.SetPrinter(Device, Driver, Port, HDevMode);
  end;
end;

procedure TForm3.PrintReport(Sender: TObject);
var
  Dlg: TPrintDialog;
  P, Pages, DpiX, DpiY, OffX, OffY: Integer;
begin
  if Printer.Printers.Count = 0 then
  begin
    MessageDlg('В системе не установлен ни один принтер.', mtError, [mbOK], 0);
    Exit;
  end;
  Dlg := TPrintDialog.Create(Self);
  try
    if not Dlg.Execute then
      Exit;
  finally
    Dlg.Free;
  end;

  SetPrinterA4Landscape;
  Printer.Title := 'Отчёт по земельным участкам';
  Printer.BeginDoc;
  try
    DpiX := GetDeviceCaps(Printer.Canvas.Handle, LOGPIXELSX);
    DpiY := GetDeviceCaps(Printer.Canvas.Handle, LOGPIXELSY);
    OffX := GetDeviceCaps(Printer.Canvas.Handle, CAP_OFFSET_X);
    OffY := GetDeviceCaps(Printer.Canvas.Handle, CAP_OFFSET_Y);
    Pages := ReportPageCount;
    for P := 1 to Pages do
    begin
      if P > 1 then
        Printer.NewPage;
      RenderPage(Printer.Canvas, P, DpiX, DpiY, OffX, OffY);
    end;
    Printer.EndDoc;
  except
    Printer.Abort;
    raise;
  end;
end;

{ Кнопка «Отчёт»: собрать данные и показать предпросмотр }
procedure TForm3.BitBtn6Click(Sender: TObject);
var
  Dlg: TReportPreview;
begin
  if not CollectReportData then
    Exit;
  Dlg := TReportPreview.CreatePreview(Self, ReportPageCount,
    PaintPreviewPage, PrintReport);
  try
    Dlg.ShowModal;
  finally
    Dlg.Free;
  end;
end;

end.


