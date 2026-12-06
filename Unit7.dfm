object Form7: TForm7
  Left = 198
  Top = 148
  Width = 558
  Height = 572
  Caption = 'Form7'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  PixelsPerInch = 96
  TextHeight = 13
  object Label1: TLabel
    Left = 0
    Top = 160
    Width = 132
    Height = 19
    Caption = #1055#1086#1080#1089#1082' '#1087#1086' '#1060#1072#1084#1080#1083#1080#1080
    Color = clBtnHighlight
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentColor = False
    ParentFont = False
  end
  object Label2: TLabel
    Left = 0
    Top = 208
    Width = 63
    Height = 19
    Caption = #1060#1072#1084#1080#1083#1080#1103
    Color = clWhite
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentColor = False
    ParentFont = False
  end
  object Label3: TLabel
    Left = 0
    Top = 248
    Width = 28
    Height = 19
    Caption = #1048#1084#1103
    Color = clWhite
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentColor = False
    ParentFont = False
  end
  object Label5: TLabel
    Left = 0
    Top = 288
    Width = 57
    Height = 19
    Caption = #1054#1090#1095#1077#1090#1074#1086
    Color = clWhite
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentColor = False
    ParentFont = False
  end
  object Label6: TLabel
    Left = 0
    Top = 328
    Width = 57
    Height = 19
    Caption = #1058#1077#1083#1077#1092#1086#1085
    Color = clWhite
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentColor = False
    ParentFont = False
  end
  object Label7: TLabel
    Left = 0
    Top = 368
    Width = 91
    Height = 19
    Caption = #1054#1088#1075#1072#1085#1080#1079#1072#1094#1099#1103
    Color = clWhite
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentColor = False
    ParentFont = False
  end
  object DBGrid1: TDBGrid
    Left = 0
    Top = 0
    Width = 550
    Height = 153
    Align = alTop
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
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1048#1084#1103
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1054#1090#1095#1077#1089#1090#1074#1086
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1058#1077#1083#1077#1092#1086#1085
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1054#1088#1075#1072#1085#1080#1079#1072#1094#1099#1103
        Visible = True
      end>
  end
  object DBEdit1: TDBEdit
    Left = 104
    Top = 208
    Width = 97
    Height = 21
    DataField = #1060#1072#1084#1080#1083#1080#1103
    DataSource = DataModule4.Cobstvenik
    TabOrder = 1
  end
  object Edit1: TEdit
    Left = 136
    Top = 160
    Width = 81
    Height = 21
    TabOrder = 2
    Text = 'Edit1'
  end
  object Button1: TButton
    Left = 0
    Top = 448
    Width = 121
    Height = 41
    Caption = #1053#1072#1079#1072#1076
    TabOrder = 3
  end
  object DBEdit2: TDBEdit
    Left = 104
    Top = 248
    Width = 97
    Height = 21
    DataField = #1048#1084#1103
    DataSource = DataModule4.Cobstvenik
    TabOrder = 4
  end
  object DBEdit3: TDBEdit
    Left = 104
    Top = 288
    Width = 97
    Height = 21
    DataField = #1054#1090#1095#1077#1089#1090#1074#1086
    DataSource = DataModule4.Cobstvenik
    TabOrder = 5
  end
  object DBEdit4: TDBEdit
    Left = 104
    Top = 328
    Width = 97
    Height = 21
    DataField = #1058#1077#1083#1077#1092#1086#1085
    DataSource = DataModule4.Cobstvenik
    TabOrder = 6
  end
  object DBEdit5: TDBEdit
    Left = 104
    Top = 368
    Width = 97
    Height = 21
    DataField = #1054#1088#1075#1072#1085#1080#1079#1072#1094#1099#1103
    DataSource = DataModule4.Cobstvenik
    TabOrder = 7
  end
  object Button2: TButton
    Left = 208
    Top = 328
    Width = 75
    Height = 49
    Caption = #1044#1086#1073#1072#1074#1080#1090#1100
    TabOrder = 8
  end
  object Button3: TButton
    Left = 296
    Top = 328
    Width = 75
    Height = 49
    Caption = #1048#1079#1084#1077#1085#1080#1090#1100
    TabOrder = 9
  end
  object Button4: TButton
    Left = 384
    Top = 328
    Width = 75
    Height = 49
    Caption = #1059#1076#1072#1083#1080#1090#1100
    TabOrder = 10
  end
end
