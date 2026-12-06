object DataModule4: TDataModule4
  OldCreateOrder = False
  Left = 1074
  Top = 238
  Height = 493
  Width = 528
  object ADOConnection1: TADOConnection
    Connected = True
    ConnectionString = 
      'Provider=Microsoft.Jet.OLEDB.4.0;Data Source='#1059#1095#1077#1090' '#1080' '#1082#1086#1085#1090#1088#1086#1083#1100' '#1079#1077#1084 +
      #1077#1083#1100#1085#1099#1093' '#1091#1095#1072#1089#1090#1082#1086#1074'.mdb;Persist Security Info=False'
    LoginPrompt = False
    Mode = cmShareDenyNone
    Provider = 'Microsoft.Jet.OLEDB.4.0'
    Left = 32
    Top = 16
  end
  object Glavnai: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    MasterSource = Kyltyra_sors
    TableName = #1048#1085#1092#1086#1088#1084#1072#1094#1099#1103' '#1086' '#1087#1086#1083#1077
    Left = 32
    Top = 64
  end
  object Kyltyra: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = #1050#1091#1083#1100#1090#1091#1088#1072
    Left = 32
    Top = 120
  end
  object Raion: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = #1056#1072#1081#1086#1085#1099
    Left = 32
    Top = 176
  end
  object Cobstvenik_KFX: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = #1057#1086#1073#1089#1090#1074#1077#1085#1080#1082' '#1050#1060#1061
    Left = 24
    Top = 224
  end
  object Costoinie: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = #1057#1086#1089#1090#1086#1103#1085#1080#1077
    Left = 24
    Top = 272
  end
  object Xim_analis: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = #1061#1080#1084#1080#1095#1077#1089#1082#1080#1081' '#1040#1085#1072#1083#1080#1079
    Left = 24
    Top = 328
  end
  object Glavnai_sors: TDataSource
    DataSet = Glavnai
    Left = 88
    Top = 64
  end
  object Kyltyra_sors: TDataSource
    DataSet = Kyltyra
    Left = 88
    Top = 120
  end
  object Raion_sors: TDataSource
    DataSet = Raion
    Left = 88
    Top = 176
  end
  object Cobstvenik: TDataSource
    DataSet = Cobstvenik_KFX
    Left = 96
    Top = 224
  end
  object Sostoinie_sors: TDataSource
    DataSet = Costoinie
    Left = 96
    Top = 272
  end
  object Xum_analis_sors: TDataSource
    DataSet = Xim_analis
    Left = 104
    Top = 328
  end
  object ADOQuery1: TADOQuery
    Connection = ADOConnection1
    Parameters = <>
    Left = 304
    Top = 64
  end
  object DataSource1: TDataSource
    DataSet = ADOQuery1
    Left = 384
    Top = 64
  end
  object Zapros: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = 'Zapros'
    Left = 304
    Top = 128
  end
  object Zapros_sors: TDataSource
    DataSet = Zapros
    Left = 384
    Top = 128
  end
end
