object Form6: TForm6
  Left = 150
  Top = 80
  Caption = #1061#1080#1084#1080#1095#1077#1089#1082#1080#1081' '#1072#1085#1072#1083#1080#1079
  ClientHeight = 521
  ClientWidth = 644
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnClose = FormClose
  DesignSize = (
    644
    521)
  PixelsPerInch = 96
  TextHeight = 13
  object Label1: TLabel
    Left = 8
    Top = 276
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
  object Label2: TLabel
    Left = 8
    Top = 312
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
  object Label3: TLabel
    Left = 8
    Top = 348
    Width = 136
    Height = 19
    Caption = #1061#1080#1084#1080#1095#1077#1089#1082#1080#1081' '#1072#1085#1072#1083#1080#1079
    Font.Charset = RUSSIAN_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Times New Roman'
    Font.Style = []
    ParentFont = False
  end
  object Label4: TLabel
    Left = 8
    Top = 384
    Width = 81
    Height = 19
    Caption = #1047#1072#1082#1083#1102#1095#1077#1085#1080#1077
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
    Width = 625
    Height = 250
    Anchors = [akLeft, akTop, akRight]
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
        FieldName = 'NomerPolyaShow'
        Title.Caption = #1053#1086#1084#1077#1088' '#1087#1086#1083#1103
        Width = 66
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1050#1072#1076#1072#1089#1090#1088#1086#1074#1099#1081'_'#1085#1086#1084#1077#1088
        Width = 114
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1061#1080#1084'_'#1072#1085#1072#1083#1080#1079
        Width = 160
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1047#1072#1082#1083#1102#1095#1077#1085#1080#1077
        Width = 190
        Visible = True
      end>
  end
  object DBLookupComboBox1: TDBLookupComboBox
    Left = 200
    Top = 272
    Width = 431
    Height = 21
    DataField = #1053#1086#1084#1077#1088'_'#1055#1086#1083#1103
    DataSource = DataModule4.Xum_analis_sors
    KeyField = 'Id_'#1055#1086#1083#1103
    ListField = #1053#1086#1084#1077#1088'_'#1087#1086#1083#1103
    ListSource = DataModule4.Glavnai_sors
    TabOrder = 1
  end
  object DBEdit2: TDBEdit
    Left = 200
    Top = 308
    Width = 431
    Height = 21
    DataField = #1050#1072#1076#1072#1089#1090#1088#1086#1074#1099#1081'_'#1085#1086#1084#1077#1088
    DataSource = DataModule4.Xum_analis_sors
    TabOrder = 2
  end
  object DBEdit3: TDBEdit
    Left = 200
    Top = 344
    Width = 431
    Height = 21
    DataField = #1061#1080#1084'_'#1072#1085#1072#1083#1080#1079
    DataSource = DataModule4.Xum_analis_sors
    TabOrder = 3
  end
  object DBEdit4: TDBEdit
    Left = 200
    Top = 380
    Width = 431
    Height = 21
    DataField = #1047#1072#1082#1083#1102#1095#1077#1085#1080#1077
    DataSource = DataModule4.Xum_analis_sors
    TabOrder = 4
  end
  object Button1: TButton
    Left = 8
    Top = 428
    Width = 104
    Height = 33
    Caption = #1044#1086#1073#1072#1074#1080#1090#1100
    TabOrder = 5
    OnClick = Button1Click
  end
  object Button2: TButton
    Left = 120
    Top = 428
    Width = 104
    Height = 33
    Caption = #1048#1079#1084#1077#1085#1080#1090#1100
    TabOrder = 6
    OnClick = Button2Click
  end
  object Button3: TButton
    Left = 232
    Top = 428
    Width = 104
    Height = 33
    Caption = #1059#1076#1072#1083#1080#1090#1100
    TabOrder = 7
    OnClick = Button4Click
  end
  object Button4: TButton
    Left = 440
    Top = 428
    Width = 104
    Height = 33
    Caption = #1053#1072#1079#1072#1076
    TabOrder = 8
    OnClick = Button3Click
  end
end
