object Form7: TForm7
  Left = 150
  Top = 70
  Caption = #1057#1086#1073#1089#1090#1074#1077#1085#1085#1080#1082#1080' '#1050#1060#1061
  ClientHeight = 549
  ClientWidth = 604
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnClose = FormClose
  OnCreate = FormCreate
  DesignSize = (
    604
    549)
  PixelsPerInch = 96
  TextHeight = 13
  object Label1: TLabel
    Left = 8
    Top = 264
    Width = 128
    Height = 19
    Caption = #1055#1086#1080#1089#1082' '#1087#1086' '#1092#1072#1084#1080#1083#1080#1080
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentFont = False
  end
  object Label2: TLabel
    Left = 8
    Top = 300
    Width = 63
    Height = 19
    Caption = #1060#1072#1084#1080#1083#1080#1103
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentFont = False
  end
  object Label3: TLabel
    Left = 8
    Top = 336
    Width = 28
    Height = 19
    Caption = #1048#1084#1103
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentFont = False
  end
  object Label5: TLabel
    Left = 8
    Top = 372
    Width = 64
    Height = 19
    Caption = #1054#1090#1095#1077#1089#1090#1074#1086
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentFont = False
  end
  object Label6: TLabel
    Left = 8
    Top = 408
    Width = 56
    Height = 19
    Caption = #1058#1077#1083#1077#1092#1086#1085
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentFont = False
  end
  object Label7: TLabel
    Left = 8
    Top = 444
    Width = 89
    Height = 19
    Caption = #1054#1088#1075#1072#1085#1080#1079#1072#1094#1080#1103
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentFont = False
  end
  object DBGrid1: TDBGrid
    Left = 8
    Top = 8
    Width = 585
    Height = 240
    Anchors = [akLeft, akTop, akRight]
    DataSource = DataModule4.Cobstvenik
    TabOrder = 0
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -11
    TitleFont.Name = 'Tahoma'
    TitleFont.Style = []
    Columns = <
      item
        Expanded = False
        FieldName = #1060#1072#1084#1080#1083#1080#1103
        Width = 88
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1048#1084#1103
        Width = 70
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1054#1090#1095#1077#1089#1090#1074#1086
        Width = 98
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1058#1077#1083#1077#1092#1086#1085
        Width = 88
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1054#1088#1075#1072#1085#1080#1079#1072#1094#1080#1103
        Width = 189
        Visible = True
      end>
  end
  object Edit1: TEdit
    Left = 183
    Top = 265
    Width = 220
    Height = 21
    TabOrder = 1
    OnChange = Edit1Change
  end
  object DBEdit1: TDBEdit
    Left = 183
    Top = 310
    Width = 413
    Height = 21
    DataField = #1060#1072#1084#1080#1083#1080#1103
    DataSource = DataModule4.Cobstvenik
    TabOrder = 2
  end
  object DBEdit2: TDBEdit
    Left = 183
    Top = 337
    Width = 413
    Height = 21
    DataField = #1048#1084#1103
    DataSource = DataModule4.Cobstvenik
    TabOrder = 3
  end
  object DBEdit3: TDBEdit
    Left = 183
    Top = 373
    Width = 413
    Height = 21
    DataField = #1054#1090#1095#1077#1089#1090#1074#1086
    DataSource = DataModule4.Cobstvenik
    TabOrder = 4
  end
  object DBEdit4: TDBEdit
    Left = 183
    Top = 400
    Width = 413
    Height = 21
    Hint = #1060#1086#1088#1084#1072#1090': 8-914-121-12-12'
    DataField = #1058#1077#1083#1077#1092#1086#1085
    EditMask = '8-000-000-00-00;1;_'
    MaxLength = 15
    DataSource = DataModule4.Cobstvenik
    ParentShowHint = False
    ShowHint = True
    TabOrder = 5
  end
  object DBEdit5: TDBEdit
    Left = 183
    Top = 445
    Width = 413
    Height = 21
    DataField = #1054#1088#1075#1072#1085#1080#1079#1072#1094#1080#1103
    DataSource = DataModule4.Cobstvenik
    TabOrder = 6
  end
  object Button2: TButton
    Left = 8
    Top = 496
    Width = 104
    Height = 33
    Caption = #1044#1086#1073#1072#1074#1080#1090#1100
    TabOrder = 7
    OnClick = Button2Click
  end
  object Button3: TButton
    Left = 120
    Top = 496
    Width = 104
    Height = 33
    Caption = #1048#1079#1084#1077#1085#1080#1090#1100
    TabOrder = 8
    OnClick = Button3Click
  end
  object Button4: TButton
    Left = 232
    Top = 496
    Width = 104
    Height = 33
    Caption = #1059#1076#1072#1083#1080#1090#1100
    TabOrder = 9
    OnClick = Button4Click
  end
  object Button1: TButton
    Left = 480
    Top = 496
    Width = 104
    Height = 33
    Caption = #1053#1072#1079#1072#1076
    TabOrder = 10
    OnClick = Button1Click
  end
end
