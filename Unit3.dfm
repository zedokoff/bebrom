object Form3: TForm3
  Left = 100
  Top = 150
  Caption = #1047#1077#1084#1077#1083#1100#1085#1099#1077' '#1091#1095#1072#1089#1090#1082#1080
  ClientHeight = 567
  ClientWidth = 1076
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  Position = poMainFormCenter
  OnClose = FormClose
  OnShow = FormShow
  DesignSize = (
    1076
    567)
  PixelsPerInch = 96
  TextHeight = 13
  object Panel1: TPanel
    Left = 0
    Top = 0
    Width = 1076
    Height = 41
    Align = alTop
    BevelOuter = bvNone
    Caption = #1042#1089#1077' '#1088#1072#1081#1086#1085#1099
    Color = clMoneyGreen
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -19
    Font.Name = 'Times New Roman'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 0
  end
  object GroupBox1: TGroupBox
    Left = 4
    Top = 36
    Width = 900
    Height = 64
    Caption = #1055#1086#1080#1089#1082' '#1080' '#1076#1077#1081#1089#1090#1074#1080#1103
    TabOrder = 1
    object Edit1: TEdit
      Left = 8
      Top = 26
      Width = 161
      Height = 21
      TabOrder = 0
    end
    object BitBtn1: TBitBtn
      Left = 176
      Top = 24
      Width = 75
      Height = 27
      Caption = #1053#1072#1081#1090#1080
      TabOrder = 1
      OnClick = BitBtn1Click
    end
    object BitBtn3: TBitBtn
      Left = 400
      Top = 24
      Width = 90
      Height = 27
      Caption = #1044#1086#1073#1072#1074#1080#1090#1100
      TabOrder = 2
      OnClick = BitBtn3Click
    end
    object BitBtn2: TBitBtn
      Left = 498
      Top = 24
      Width = 90
      Height = 27
      Caption = #1048#1079#1084#1077#1085#1080#1090#1100
      TabOrder = 3
      OnClick = BitBtn2Click
    end
    object Button5: TButton
      Left = 596
      Top = 24
      Width = 90
      Height = 27
      Caption = #1059#1076#1072#1083#1080#1090#1100
      TabOrder = 4
      OnClick = Button5Click
    end
    object BitBtn6: TBitBtn
      Left = 694
      Top = 24
      Width = 110
      Height = 27
      Caption = #1054#1090#1095#1105#1090' (A4)'
      TabOrder = 5
      OnClick = BitBtn6Click
    end
  end
  object DBGrid1: TDBGrid
    Left = 8
    Top = 111
    Width = 753
    Height = 413
    Anchors = [akLeft, akTop, akRight, akBottom]
    DataSource = DataModule4.Zapros_sors
    ReadOnly = True
    TabOrder = 2
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -11
    TitleFont.Name = 'MS Sans Serif'
    TitleFont.Style = []
    Columns = <
      item
        Expanded = False
        FieldName = #1050#1072#1076#1072#1089#1090#1088#1086#1074#1099#1081'_'#1085#1086#1084#1077#1088
        Width = 111
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1053#1086#1084#1077#1088'_'#1087#1086#1083#1103
        Width = 70
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1055#1083#1086#1097#1072#1076#1100'_S'#1082#1084'2'
        Width = 85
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
        Width = 42
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1050#1091#1083#1100#1090#1091#1088#1072
        Width = 65
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1057#1086#1073#1089#1090#1074#1077#1085#1080#1082'_'#1050#1060#1061
        Width = 110
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1057#1086#1089#1090#1086#1103#1085#1080#1077
        Width = 78
        Visible = True
      end
      item
        Expanded = False
        FieldName = #1056#1072#1081#1086#1085#1099'_'#1041#1080#1088#1086#1073#1080#1076#1078#1072#1085#1072
        Width = 147
        Visible = True
      end>
  end
  object BitBtn5: TBitBtn
    Left = 975
    Top = 530
    Width = 95
    Height = 29
    Anchors = [akTop, akRight]
    Caption = #1053#1072#1079#1072#1076
    TabOrder = 3
    OnClick = BitBtn5Click
  end
  object BitBtn4: TBitBtn
    Left = 859
    Top = 530
    Width = 110
    Height = 29
    Anchors = [akTop, akRight]
    Caption = #1042#1089#1077' '#1088#1072#1081#1086#1085#1099
    TabOrder = 4
    OnClick = BitBtn4Click
  end
  object GroupBox2: TGroupBox
    Left = 784
    Top = 106
    Width = 284
    Height = 300
    Anchors = [akTop, akRight]
    Caption = #1052#1077#1089#1090#1085#1086#1089#1090#1100
    TabOrder = 5
    object ImgMap: TImage
      Left = 6
      Top = 20
      Width = 272
      Height = 170
      Center = True
      Proportional = True
      Stretch = True
    end
    object LblMap: TLabel
      Left = 9
      Top = 198
      Width = 272
      Height = 40
      Alignment = taCenter
      AutoSize = False
      Caption = #1045#1074#1088#1077#1081#1089#1082#1072#1103' '#1072#1074#1090#1086#1085#1086#1084#1085#1072#1103' '#1086#1073#1083#1072#1089#1090#1100
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -16
      Font.Name = 'Times New Roman'
      Font.Style = [fsBold]
      ParentFont = False
      WordWrap = True
    end
    object LblKad: TLabel
      Left = 9
      Top = 244
      Width = 272
      Height = 32
      Alignment = taCenter
      AutoSize = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clGrayText
      Font.Height = -12
      Font.Name = 'Times New Roman'
      Font.Style = []
      ParentFont = False
      WordWrap = True
    end
  end
end
