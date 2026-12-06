object Dobavlen: TDobavlen
  Left = 1036
  Top = 199
  Width = 464
  Height = 610
  Caption = #1044#1086#1073#1072#1074#1083#1077#1085#1080#1077
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  Visible = True
  PixelsPerInch = 96
  TextHeight = 13
  object Label3: TLabel
    Left = 16
    Top = 64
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
    Top = 96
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
    Top = 128
    Width = 64
    Height = 19
    Caption = #1055#1083#1086#1097#1072#1076#1100' '
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentFont = False
  end
  object Label6: TLabel
    Left = 16
    Top = 160
    Width = 135
    Height = 19
    Caption = #1055#1083#1086#1097#1072#1076#1100' '#1074' '#1043#1077#1082#1090#1072#1088#1072#1093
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
    Width = 62
    Height = 19
    Caption = #1050#1091#1083#1100#1090#1091#1088#1072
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
    Width = 120
    Height = 19
    Caption = #1057#1086#1073#1089#1090#1074#1077#1085#1080#1082' '#1050#1060#1061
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
    Left = 248
    Top = 56
    Width = 105
    Height = 21
    DataField = #1050#1072#1076#1072#1089#1090#1088#1086#1074#1099#1081'_'#1085#1086#1084#1077#1088
    DataSource = DataModule4.Zapros_sors
    TabOrder = 0
  end
  object DBEdit2: TDBEdit
    Left = 248
    Top = 88
    Width = 105
    Height = 21
    DataField = #1053#1086#1084#1077#1088'_'#1087#1086#1083#1103
    DataSource = DataModule4.Zapros_sors
    TabOrder = 1
  end
  object DBEdit3: TDBEdit
    Left = 248
    Top = 120
    Width = 105
    Height = 21
    DataField = #1055#1083#1086#1097#1072#1076#1100'_S'#1082#1084'2'
    DataSource = DataModule4.Zapros_sors
    TabOrder = 2
  end
  object DBEdit4: TDBEdit
    Left = 248
    Top = 152
    Width = 105
    Height = 21
    DataField = #1055#1083#1086#1097#1072#1076#1100'_S'#1075#1072
    DataSource = DataModule4.Zapros_sors
    TabOrder = 3
  end
  object Button2: TButton
    Left = 288
    Top = 474
    Width = 121
    Height = 47
    Caption = #1053#1072#1079#1072#1076
    Constraints.MaxHeight = 725
    Constraints.MaxWidth = 718
    TabOrder = 4
    OnClick = Button2Click
  end
  object Button1: TButton
    Left = 24
    Top = 472
    Width = 137
    Height = 41
    Caption = 'Ok'
    TabOrder = 5
  end
  object DBCheckBox1: TDBCheckBox
    Left = 248
    Top = 184
    Width = 89
    Height = 25
    Caption = 'DBCheckBox1'
    DataField = #1047#1072#1085#1103#1090#1086
    DataSource = DataModule4.Zapros_sors
    TabOrder = 6
    ValueChecked = 'True'
    ValueUnchecked = 'False'
  end
  object DBComboBox1: TDBComboBox
    Left = 248
    Top = 216
    Width = 105
    Height = 21
    DataField = #1053#1072#1079#1074#1072#1085#1080#1077'_'#1050#1091#1083#1100#1090#1091#1088#1099
    DataSource = DataModule4.Zapros_sors
    ItemHeight = 13
    Items.Strings = (
      #1055#1086#1084#1080#1076#1086#1088
      #1050#1091#1082#1091#1088#1091#1079#1072)
    TabOrder = 7
  end
  object DBComboBox2: TDBComboBox
    Left = 248
    Top = 248
    Width = 105
    Height = 21
    DataField = #1053#1072#1079#1074#1072#1085#1080#1077'_'#1089#1086#1089#1090#1086#1103#1085#1080#1077
    DataSource = DataModule4.Zapros_sors
    ItemHeight = 13
    Items.Strings = (
      #1047#1072#1073#1088#1086#1096#1077#1085#1086
      #1047#1072#1088#1086#1089#1083#1086
      #1047#1072#1090#1086#1087#1080#1083#1086)
    TabOrder = 8
  end
  object DBComboBox3: TDBComboBox
    Left = 248
    Top = 280
    Width = 105
    Height = 21
    DataField = #1054#1088#1075#1072#1085#1080#1079#1072#1094#1099#1103
    DataSource = DataModule4.Zapros_sors
    ItemHeight = 13
    Items.Strings = (
      #1057#1086#1083#1085#1077#1095#1085#1086#1077
      #1050#1088#1072#1089#1085#1086#1077' '#1087#1086#1083#1077)
    TabOrder = 9
  end
  object DBComboBox4: TDBComboBox
    Left = 248
    Top = 312
    Width = 105
    Height = 21
    DataField = #1056#1072#1081#1086#1085#1099
    DataSource = DataModule4.Zapros_sors
    ItemHeight = 13
    Items.Strings = (
      #1051#1077#1085#1080#1089#1082#1080#1081
      #1054#1087#1099#1090#1085#1086#1077'-'#1055#1086#1083#1077
      #1073#1080#1088#1086#1092#1077#1083#1100#1076'-'#1072#1083#1077#1082#1089#1072#1085#1076#1088#1086#1074#1082#1072)
    TabOrder = 10
  end
end
