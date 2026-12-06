object Form4: TForm4
  Left = 275
  Top = 122
  Width = 1383
  Height = 743
  Caption = 'Form4'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  DesignSize = (
    1367
    704)
  PixelsPerInch = 96
  TextHeight = 13
  object DBGrid1: TDBGrid
    Left = 0
    Top = 80
    Width = 993
    Height = 628
    Anchors = [akLeft, akTop, akRight, akBottom]
    DataSource = DataModule4.Zapros_sors
    ReadOnly = True
    TabOrder = 0
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -11
    TitleFont.Name = 'MS Sans Serif'
    TitleFont.Style = []
  end
  object Button3: TButton
    Left = 1269
    Top = 136
    Width = 104
    Height = 33
    Anchors = [akTop, akRight]
    Caption = #1059#1076#1072#1083#1080#1090#1100
    TabOrder = 1
  end
  object Button4: TButton
    Left = 1149
    Top = 137
    Width = 104
    Height = 33
    Anchors = [akTop, akRight]
    Caption = #1048#1079#1084#1077#1085#1080#1090#1100
    TabOrder = 2
  end
  object Button5: TButton
    Left = 1029
    Top = 136
    Width = 104
    Height = 33
    Anchors = [akTop, akRight]
    Caption = #1044#1086#1073#1072#1074#1080#1090#1100
    TabOrder = 3
  end
  object GroupBox1: TGroupBox
    Left = 0
    Top = 16
    Width = 689
    Height = 65
    Caption = #1055#1086#1080#1089#1082
    TabOrder = 4
    object Label1: TLabel
      Left = 16
      Top = 16
      Width = 129
      Height = 13
      Caption = #1055#1086' '#1082#1072#1076#1072#1089#1090#1088#1086#1074#1086#1084#1091' '#1085#1086#1084#1077#1088#1091
    end
    object Label2: TLabel
      Left = 200
      Top = 16
      Width = 81
      Height = 13
      Caption = #1055#1086' '#1085#1086#1084#1077#1088#1091' '#1087#1086#1083#1103
    end
    object Edit1: TEdit
      Left = 16
      Top = 40
      Width = 169
      Height = 21
      TabOrder = 0
      Text = 'Edit1'
    end
    object Edit2: TEdit
      Left = 200
      Top = 40
      Width = 145
      Height = 21
      TabOrder = 1
      Text = 'Edit1'
    end
    object BitBtn1: TBitBtn
      Left = 368
      Top = 24
      Width = 65
      Height = 33
      Caption = #1053#1072#1081#1090#1080
      TabOrder = 2
    end
    object BitBtn2: TBitBtn
      Left = 456
      Top = 24
      Width = 73
      Height = 33
      Caption = #1054#1090#1084#1077#1085#1072
      TabOrder = 3
    end
  end
  object DBImage1: TDBImage
    Left = 1016
    Top = 176
    Width = 365
    Height = 435
    Anchors = [akTop, akRight]
    TabOrder = 5
  end
  object Button2: TButton
    Left = 1228
    Top = 666
    Width = 129
    Height = 33
    Anchors = [akTop, akRight]
    Caption = #1053#1072#1079#1072#1076
    TabOrder = 6
  end
  object Button1: TButton
    Left = 1148
    Top = 623
    Width = 129
    Height = 33
    Anchors = [akTop, akRight]
    Caption = #1053#1072#1079#1072#1076
    TabOrder = 7
  end
end
