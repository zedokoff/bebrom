object Dobavlen: TDobavlen
  Left = 220
  Top = 170
  Caption = #1044#1086#1073#1072#1074#1083#1077#1085#1080#1077' '#1091#1095#1072#1089#1090#1082#1072
  ClientHeight = 389
  ClientWidth = 700
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object Label3: TLabel
    Left = 16
    Top = 56
    Width = 137
    Height = 19
    Caption = #1050#1072#1076#1072#1089#1090#1088#1086#1074#1099#1081' '#1085#1086#1084#1077#1088
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentFont = False
  end
  object Label4: TLabel
    Left = 16
    Top = 88
    Width = 80
    Height = 19
    Caption = #1053#1086#1084#1077#1088' '#1087#1086#1083#1103
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentFont = False
  end
  object Label5: TLabel
    Left = 16
    Top = 120
    Width = 97
    Height = 19
    Caption = #1055#1083#1086#1097#1072#1076#1100', '#1082#1074'.'#1084
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentFont = False
  end
  object Label6: TLabel
    Left = 16
    Top = 152
    Width = 81
    Height = 19
    Caption = #1055#1083#1086#1097#1072#1076#1100', '#1075#1072
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentFont = False
  end
  object Label7: TLabel
    Left = 16
    Top = 184
    Width = 46
    Height = 19
    Caption = #1047#1072#1085#1103#1090#1086
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentFont = False
  end
  object Label8: TLabel
    Left = 16
    Top = 216
    Width = 59
    Height = 19
    Caption = #1050#1091#1083#1100#1090#1091#1088#1072
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentFont = False
  end
  object Label10: TLabel
    Left = 16
    Top = 248
    Width = 73
    Height = 19
    Caption = #1057#1086#1089#1090#1086#1103#1085#1080#1077
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentFont = False
  end
  object Label9: TLabel
    Left = 16
    Top = 280
    Width = 128
    Height = 19
    Caption = #1057#1086#1073#1089#1090#1074#1077#1085#1085#1080#1082' '#1050#1060#1061
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentFont = False
  end
  object Label1: TLabel
    Left = 16
    Top = 312
    Width = 42
    Height = 19
    Caption = #1056#1072#1081#1086#1085
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentFont = False
  end
  object DBEdit1: TDBEdit
    Left = 208
    Top = 52
    Width = 241
    Height = 21
    DataField = #1050#1072#1076#1072#1089#1090#1088#1086#1074#1099#1081'_'#1085#1086#1084#1077#1088
    DataSource = DataModule4.Glavnai_sors
    TabOrder = 0
  end
  object DBEdit2: TDBEdit
    Left = 208
    Top = 84
    Width = 241
    Height = 21
    DataField = #1053#1086#1084#1077#1088'_'#1087#1086#1083#1103
    DataSource = DataModule4.Glavnai_sors
    TabOrder = 1
  end
  object DBEdit3: TDBEdit
    Left = 208
    Top = 116
    Width = 241
    Height = 21
    DataField = #1055#1083#1086#1097#1072#1076#1100'_S'#1082#1084'2'
    DataSource = DataModule4.Glavnai_sors
    TabOrder = 2
  end
  object DBEdit4: TDBEdit
    Left = 208
    Top = 148
    Width = 241
    Height = 21
    DataField = #1055#1083#1086#1097#1072#1076#1100'_S'#1075#1072
    DataSource = DataModule4.Glavnai_sors
    TabOrder = 3
  end
  object DBCheckBox1: TDBCheckBox
    Left = 208
    Top = 181
    Width = 97
    Height = 25
    Caption = #1047#1072#1085#1103#1090#1086
    DataField = #1047#1072#1085#1103#1090#1086
    DataSource = DataModule4.Glavnai_sors
    TabOrder = 4
    ValueChecked = '1'
    ValueUnchecked = '0'
  end
  object DBComboBox1: TDBLookupComboBox
    Left = 208
    Top = 212
    Width = 241
    Height = 21
    DataField = #1050#1091#1083#1100#1090#1091#1088#1072
    DataSource = DataModule4.Glavnai_sors
    KeyField = 'Id_'#1050#1091#1083#1100#1090#1091#1088#1099
    ListField = #1053#1072#1079#1074#1072#1085#1080#1077'_'#1050#1091#1083#1100#1090#1091#1088#1099
    ListSource = DataModule4.Kyltyra_sors
    TabOrder = 5
  end
  object DBComboBox2: TDBLookupComboBox
    Left = 208
    Top = 244
    Width = 241
    Height = 21
    DataField = #1057#1086#1089#1090#1086#1103#1085#1080#1077
    DataSource = DataModule4.Glavnai_sors
    KeyField = 'Id_'#1057#1086#1089#1090#1086#1103#1085#1080#1077
    ListField = #1053#1072#1079#1074#1072#1085#1080#1077'_'#1089#1086#1089#1090#1086#1103#1085#1080#1077
    ListSource = DataModule4.Sostoinie_sors
    TabOrder = 6
  end
  object DBComboBox3: TDBLookupComboBox
    Left = 208
    Top = 276
    Width = 241
    Height = 21
    DataField = #1057#1086#1073#1089#1090#1074#1077#1085#1080#1082'_'#1050#1060#1061
    DataSource = DataModule4.Glavnai_sors
    KeyField = 'Id_'#1057#1086#1073#1089#1090#1074#1077#1085#1080#1082#1050#1060#1061
    ListField = #1060#1072#1084#1080#1083#1080#1103
    ListSource = DataModule4.Cobstvenik
    TabOrder = 7
  end
  object DBComboBox4: TDBLookupComboBox
    Left = 208
    Top = 308
    Width = 241
    Height = 21
    DataField = #1056#1072#1081#1086#1085#1099'_'#1041#1080#1088#1086#1073#1080#1076#1078#1072#1085#1072
    DataSource = DataModule4.Glavnai_sors
    KeyField = 'Id_'#1088#1072#1081#1086#1085#1072
    ListField = #1056#1072#1081#1086#1085#1099
    ListSource = DataModule4.Raion_sors
    TabOrder = 8
  end
  object Button1: TButton
    Left = 208
    Top = 336
    Width = 117
    Height = 33
    Caption = #1057#1086#1093#1088#1072#1085#1080#1090#1100
    TabOrder = 9
    OnClick = Button1Click
  end
  object Button2: TButton
    Left = 332
    Top = 336
    Width = 117
    Height = 33
    Caption = #1054#1090#1084#1077#1085#1072
    TabOrder = 10
    OnClick = Button2Click
  end
  object GroupBox1: TGroupBox
    Left = 472
    Top = 52
    Width = 212
    Height = 300
    Caption = #1050#1072#1088#1090#1080#1085#1082#1072' '#1091#1095#1072#1089#1090#1082#1072
    TabOrder = 11
    object ImgPreview: TImage
      Left = 6
      Top = 18
      Width = 200
      Height = 130
      Center = True
      Proportional = True
      Stretch = True
    end
    object LblPicInfo: TLabel
      Left = 6
      Top = 224
      Width = 200
      Height = 32
      AutoSize = False
      Caption = #1050#1072#1088#1090#1080#1085#1082#1072' '#1085#1077' '#1074#1099#1073#1088#1072#1085#1072
      WordWrap = True
    end
    object LblPicHint: TLabel
      Left = 6
      Top = 258
      Width = 200
      Height = 36
      AutoSize = False
      Caption = #1041#1091#1076#1077#1090' '#1087#1086#1082#1072#1079#1072#1085#1072' '#1074' '#1086#1082#1085#1077' '#171#1059#1095#1072#1089#1090#1082#1080#187' '#1074' '#1088#1072#1084#1082#1077' '#171#1052#1077#1089#1090#1085#1086#1089#1090#1100#187
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clGrayText
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
      WordWrap = True
    end
    object Button3: TButton
      Left = 6
      Top = 156
      Width = 200
      Height = 28
      Caption = #1042#1099#1073#1088#1072#1090#1100' '#1082#1072#1088#1090#1080#1085#1082#1091'...'
      TabOrder = 0
      OnClick = Button3Click
    end
    object Button4: TButton
      Left = 6
      Top = 188
      Width = 200
      Height = 28
      Caption = #1059#1073#1088#1072#1090#1100' '#1082#1072#1088#1090#1080#1085#1082#1091
      Enabled = False
      TabOrder = 1
      OnClick = Button4Click
    end
  end
end
