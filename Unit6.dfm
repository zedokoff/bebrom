object Form6: TForm6
  Left = 119
  Top = 98
  Width = 648
  Height = 675
  Caption = #1061#1080#1084#1080#1095#1077#1089#1082#1080#1081' '#1072#1085#1072#1083#1080#1079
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
    Top = 288
    Width = 80
    Height = 19
    Caption = #1053#1086#1084#1077#1088' '#1087#1086#1083#1103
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
    Top = 328
    Width = 137
    Height = 19
    Caption = #1050#1072#1076#1072#1089#1090#1088#1086#1074#1099#1081' '#1085#1086#1084#1077#1088
    Color = clBtnHighlight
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
    Top = 368
    Width = 136
    Height = 19
    Caption = #1061#1080#1084#1080#1095#1077#1089#1082#1080#1081' '#1072#1085#1072#1083#1080#1079
    Color = clBtnHighlight
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentColor = False
    ParentFont = False
  end
  object Label4: TLabel
    Left = 0
    Top = 408
    Width = 82
    Height = 19
    Caption = #1047#1072#1082#1083#1102#1095#1077#1085#1080#1077
    Color = clBtnHighlight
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
    Width = 640
    Height = 265
    Align = alTop
    DataSource = DataModule4.Xum_analis_sors
    TabOrder = 0
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -11
    TitleFont.Name = 'Tahoma'
    TitleFont.Style = []
    Columns = <
      item
        Expanded = False
        FieldName = #1053#1086#1084#1077#1088'_'#1055#1086#1083#1103
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1050#1072#1076#1072#1089#1090#1088#1086#1074#1099#1081'_'#1085#1086#1084#1077#1088
        Width = 157
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1061#1080#1084'_'#1072#1085#1072#1083#1080#1079
        Width = 143
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1047#1072#1082#1083#1102#1095#1077#1085#1080#1077
        Width = 247
        Visible = True
      end>
  end
  object DBEdit1: TDBEdit
    Left = 144
    Top = 288
    Width = 145
    Height = 21
    DataField = #1053#1086#1084#1077#1088'_'#1055#1086#1083#1103
    DataSource = DataModule4.Xum_analis_sors
    TabOrder = 1
  end
  object DBEdit2: TDBEdit
    Left = 144
    Top = 328
    Width = 145
    Height = 21
    DataField = #1050#1072#1076#1072#1089#1090#1088#1086#1074#1099#1081'_'#1085#1086#1084#1077#1088
    DataSource = DataModule4.Xum_analis_sors
    TabOrder = 2
  end
  object DBEdit3: TDBEdit
    Left = 144
    Top = 368
    Width = 145
    Height = 21
    DataField = #1061#1080#1084'_'#1072#1085#1072#1083#1080#1079
    DataSource = DataModule4.Xum_analis_sors
    TabOrder = 3
  end
  object DBEdit4: TDBEdit
    Left = 144
    Top = 408
    Width = 145
    Height = 21
    DataField = #1047#1072#1082#1083#1102#1095#1077#1085#1080#1077
    DataSource = DataModule4.Xum_analis_sors
    TabOrder = 4
  end
  object Button1: TButton
    Left = 304
    Top = 328
    Width = 97
    Height = 65
    Caption = #1044#1086#1073#1072#1074#1080#1090#1100
    TabOrder = 5
  end
  object Button2: TButton
    Left = 416
    Top = 328
    Width = 97
    Height = 65
    Caption = #1048#1079#1084#1077#1085#1080#1090#1100
    TabOrder = 6
  end
end
