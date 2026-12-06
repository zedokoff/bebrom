unit Dm;

interface

uses
  SysUtils, Classes, DB, ADODB;

type
  TDataModule4 = class(TDataModule)
    ADOConnection1: TADOConnection;
    Glavnai: TADOTable;
    Kyltyra: TADOTable;
    Raion: TADOTable;
    Cobstvenik_KFX: TADOTable;
    Costoinie: TADOTable;
    Xim_analis: TADOTable;
    Glavnai_sors: TDataSource;
    Kyltyra_sors: TDataSource;
    Raion_sors: TDataSource;
    Cobstvenik: TDataSource;
    Sostoinie_sors: TDataSource;
    Xum_analis_sors: TDataSource;
    ADOQuery1: TADOQuery;
    DataSource1: TDataSource;
    Zapros_sors: TDataSource;
    Zapros: TADOTable;
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DataModule4: TDataModule4;

implementation

{$R *.dfm}

end.
