object Form3: TForm3
  Left = -185
  Top = 204
  Width = 1028
  Height = 599
  VertScrollBar.Position = 51
  Caption = 'Form3'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  DesignSize = (
    1020
    572)
  PixelsPerInch = 96
  TextHeight = 13
  object DBGrid1: TDBGrid
    Left = -8
    Top = 46
    Width = 773
    Height = 525
    Anchors = [akLeft, akTop, akRight, akBottom]
    DataSource = DataModule4.Zapros_sors
    ReadOnly = True
    TabOrder = 0
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -11
    TitleFont.Name = 'MS Sans Serif'
    TitleFont.Style = []
    Columns = <
      item
        Expanded = False
        FieldName = #1050#1072#1076#1072#1089#1090#1088#1086#1074#1099#1081'_'#1085#1086#1084#1077#1088
        Width = 81
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1053#1086#1084#1077#1088'_'#1087#1086#1083#1103
        Width = 67
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1055#1083#1086#1097#1072#1076#1100'_S'#1082#1084'2'
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1055#1083#1086#1097#1072#1076#1100'_S'#1075#1072
        Width = 76
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1047#1072#1085#1103#1090#1086
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1050#1091#1083#1100#1090#1091#1088#1072
        Width = 62
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1057#1086#1073#1089#1090#1074#1077#1085#1080#1082'_'#1050#1060#1061
        Width = 102
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1057#1086#1089#1090#1086#1103#1085#1080#1077
        Width = 77
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1056#1072#1081#1086#1085#1099'_'#1041#1080#1088#1086#1073#1080#1076#1078#1072#1085#1072
        Width = 123
        Visible = True
      end>
  end
  object Button2: TButton
    Left = 1214
    Top = 529
    Width = 129
    Height = 33
    Anchors = [akTop, akRight]
    Caption = #1053#1072#1079#1072#1076
    TabOrder = 1
  end
  object Button3: TButton
    Left = 1239
    Top = 165
    Width = 104
    Height = 33
    Anchors = [akTop, akRight]
    Caption = #1059#1076#1072#1083#1080#1090#1100
    TabOrder = 2
  end
  object Button4: TButton
    Left = 1131
    Top = 166
    Width = 104
    Height = 33
    Anchors = [akTop, akRight]
    Caption = #1048#1079#1084#1077#1085#1080#1090#1100
    TabOrder = 3
  end
  object GroupBox1: TGroupBox
    Left = 0
    Top = -19
    Width = 769
    Height = 65
    Caption = #1055#1086#1080#1089#1082
    TabOrder = 4
    DesignSize = (
      769
      65)
    object Edit1: TEdit
      Left = 8
      Top = 32
      Width = 97
      Height = 21
      TabOrder = 0
    end
    object BitBtn1: TBitBtn
      Left = 120
      Top = 24
      Width = 65
      Height = 33
      Caption = #1053#1072#1081#1090#1080
      TabOrder = 1
    end
    object Button5: TButton
      Left = 672
      Top = 24
      Width = 89
      Height = 33
      Anchors = [akTop, akRight]
      Caption = #1059#1076#1072#1083#1080#1090#1100
      TabOrder = 2
    end
    object RadioButton1: TRadioButton
      Left = 248
      Top = 32
      Width = 113
      Height = 17
      Caption = 'RadioButton1'
      TabOrder = 3
    end
    object BitBtn2: TBitBtn
      Left = 584
      Top = 24
      Width = 75
      Height = 33
      Caption = #1048#1079#1084#1077#1085#1080#1090#1100
      TabOrder = 4
    end
    object BitBtn3: TBitBtn
      Left = 488
      Top = 24
      Width = 75
      Height = 33
      Caption = #1044#1086#1073#1072#1074#1080#1090#1100
      TabOrder = 5
      OnClick = BitBtn3Click
    end
  end
  object DBImage1: TDBImage
    Left = 765
    Top = 131
    Width = 255
    Height = 351
    Anchors = [akTop, akRight]
    TabOrder = 5
  end
  object Panel1: TPanel
    Left = 0
    Top = -51
    Width = 1020
    Height = 25
    Align = alTop
    Caption = #1054#1087#1099#1090#1085#1086#1077'-'#1087#1086#1083#1077
    Color = clMoneyGreen
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -24
    Font.Name = 'MS Sans Serif'
    Font.Style = []
    ParentFont = False
    TabOrder = 6
  end
  object Button1: TButton
    Left = 1263
    Top = 57
    Width = 151
    Height = 0
    Anchors = [akLeft, akTop, akRight, akBottom]
    Caption = #1059#1076#1072#1083#1080#1090#1100
    TabOrder = 7
  end
  object Button6: TButton
    Left = 1149
    Top = 58
    Width = 79
    Height = 33
    Anchors = [akTop, akRight]
    Caption = #1048#1079#1084#1077#1085#1080#1090#1100
    TabOrder = 8
  end
  object Button7: TButton
    Left = 1029
    Top = 57
    Width = 87
    Height = 33
    Anchors = [akTop, akRight]
    Caption = #1044#1086#1073#1072#1074#1080#1090#1100
    TabOrder = 9
    OnClick = Button7Click
  end
  object Button8: TButton
    Left = 1116
    Top = 561
    Width = 104
    Height = 33
    Anchors = [akTop, akRight]
    Caption = #1044#1086#1073#1072#1074#1080#1090#1100
    TabOrder = 10
  end
  object Button9: TButton
    Left = 1228
    Top = 609
    Width = 104
    Height = 33
    Anchors = [akTop, akRight]
    Caption = #1053#1072#1079#1072#1076
    TabOrder = 11
    OnClick = Button9Click
  end
  object BitBtn4: TBitBtn
    Left = 854
    Top = 485
    Width = 75
    Height = 33
    Anchors = [akTop, akRight]
    Caption = #1044#1086#1073#1072#1074#1080#1090#1100' '#1087#1086#1083#1077
    TabOrder = 12
  end
  object BitBtn5: TBitBtn
    Left = 912
    Top = 536
    Width = 75
    Height = 33
    Caption = #1053#1072#1079#1072#1076
    TabOrder = 13
    OnClick = BitBtn5Click
  end
end
