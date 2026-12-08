program Weather;

{$mode objfpc}{$H+}{$J-}

uses
  SysUtils,
  CLI.Interfaces, CLI.Application, CLI.Command,
  TOML, DotEnv, SimpleLog, Request;

type
  TWeatherCommand = class(TBaseCommand)
  public
    function Execute: Integer; override;
  end;

function TWeatherCommand.Execute: Integer;
var
  City, Url: string;
  Config: TTOMLTable;
  Env: TDotEnv;
  Log: TSimpleLog;
  Response: TResponse;
begin
  Result := 1;
  Log := TSimpleLog.FileLog('weather.log');

  Env := TDotEnv.Create;
  Env.Load('.env');
  if not GetParameterValue('--city', City) then
    City := Env.Get('WEATHER_CITY', 'Sydney');

  Config := ParseTOMLFromFile('config.toml');
  try
    try
      Url := Config.GetString(['api', 'url'], 'https://wttr.in') + '/' +
        StringReplace(City, ' ', '+', [rfReplaceAll]);
      Log.Info('Fetching weather for %s', [City]);

      Response := Http.GetWithParams(Url, [
        KV('format', Config.GetString(['api', 'format'], '3')),
        KV('m', '')]);
      Response.RaiseForStatus;

      WriteLn(Trim(Response.Text));
      Log.Info('Done: HTTP %d', [Response.StatusCode]);
      Result := 0;
    except
      on E: Exception do
      begin
        Log.Error('Failed: %s', [E.Message]);
        WriteLn(StdErr, 'Could not get the weather: ', E.Message);
      end;
    end;
  finally
    Config.Free;
  end;
end;

var
  App: ICLIApplication;
  Main: TWeatherCommand;
begin
  Main := TWeatherCommand.Create('', 'Show the current weather for a city');
  Main.AddStringParameter('-c', '--city', 'City name (default: WEATHER_CITY in .env)');
  App := CreateCLIApplication('weather', '1.0.0', Main);
  Halt(App.Execute);
end.
