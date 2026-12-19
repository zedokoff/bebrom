object Form4: TForm4
  Left = 150
  Top = 70
  Caption = #1057#1087#1088#1072#1074#1086#1095#1085#1080#1082': '#1050#1091#1083#1100#1090#1091#1088#1072
  ClientHeight = 500
  ClientWidth = 840
  Color = clBtnFace
  Constraints.MinHeight = 500
  Constraints.MinWidth = 840
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnResize = FormResize
  OnShow = FormShow
  DesignSize = (
    840
    500)
  PixelsPerInch = 96
  TextHeight = 13
  object ImgBack: TImage
    Left = 0
    Top = 0
    Width = 840
    Height = 500
    Align = alClient
  end
  object LabelHeader: TLabel
    Left = 16
    Top = 12
    Width = 227
    Height = 26
    Caption = #1057#1087#1088#1072#1074#1086#1095#1085#1080#1082' '#1082#1091#1083#1100#1090#1091#1088
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = 3158064
    Font.Height = -24
    Font.Name = 'Times New Roman'
    Font.Style = [fsBold]
    ParentFont = False
    ShowAccelChar = False
    Transparent = True
  end
  object LabelSearch: TLabel
    Left = 16
    Top = 62
    Width = 41
    Height = 14
    Caption = #1055#1086#1080#1089#1082':'
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Tahoma'
    Font.Style = [fsBold]
    ParentFont = False
    ShowAccelChar = False
    Transparent = True
  end
  object LabelTitle: TLabel
    Left = 430
    Top = 58
    Width = 390
    Height = 36
    AutoSize = False
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = 3158064
    Font.Height = -27
    Font.Name = 'Times New Roman'
    Font.Style = [fsBold]
    ParentFont = False
    ShowAccelChar = False
    Transparent = True
    WordWrap = True
  end
  object ImgCulture: TImage
    Left = 582
    Top = 182
    Width = 220
    Height = 140
    Center = True
    Proportional = True
    Stretch = True
    Visible = False
  end
  object LabelStat: TLabel
    Left = 430
    Top = 360
    Width = 390
    Height = 40
    AutoSize = False
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Tahoma'
    Font.Style = [fsBold]
    ParentFont = False
    ShowAccelChar = False
    Transparent = True
    WordWrap = True
  end
  object LabelCount: TLabel
    Left = 256
    Top = 465
    Width = 4
    Height = 14
    Anchors = [akLeft, akBottom]
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Tahoma'
    Font.Style = []
    ParentFont = False
    ShowAccelChar = False
    Transparent = True
  end
  object EditSearch: TEdit
    Left = 68
    Top = 58
    Width = 340
    Height = 21
    TabOrder = 0
    OnChange = EditSearchChange
  end
  object DBGrid1: TDBGrid
    Left = 16
    Top = 90
    Width = 392
    Height = 350
    Anchors = [akLeft, akTop, akBottom]
    DataSource = DS1
    Options = [dgTitles, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit]
    ReadOnly = True
    TabOrder = 1
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -11
    TitleFont.Name = 'Tahoma'
    TitleFont.Style = []
  end
  object ButtonBack: TButton
    Left = 16
    Top = 456
    Width = 104
    Height = 33
    Anchors = [akLeft, akBottom]
    Caption = #1053#1072#1079#1072#1076
    TabOrder = 2
    OnClick = ButtonBackClick
  end
  object ButtonRefresh: TButton
    Left = 136
    Top = 456
    Width = 104
    Height = 33
    Anchors = [akLeft, akBottom]
    Caption = #1054#1073#1085#1086#1074#1080#1090#1100
    TabOrder = 3
    OnClick = ButtonRefreshClick
  end
  object DS1: TDataSource
    DataSet = DataModule4.Kyltyra
    OnDataChange = DS1DataChange
    Left = 360
    Top = 8
  end
end
