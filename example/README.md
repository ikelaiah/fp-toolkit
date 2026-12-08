# Weather example

A small command-line program built from five FP Toolkit libraries: cli-fp, toml-fp, dotenv-fp, simplelog-fp and request-fp. It prints the current weather from [wttr.in](https://wttr.in), which needs no API key.

## Build and run

Clone this repo and the five libraries side by side, then:

```
cd fp-toolkit/example
fpc "-Fu../../cli-fp/src" "-Fu../../toml-fp/src" "-Fu../../dotenv-fp/src" "-Fu../../simplelog-fp/src" "-Fu../../request-fp/src" weather.pas
./weather --city Hobart
```

- With no `--city`, it uses `WEATHER_CITY` from `.env`.
- `config.toml` sets the wttr.in URL and output format.
- Each run is logged to `weather.log`.
- HTTPS needs the OpenSSL libraries (see request-fp's README).
- Keep the quotes around each `-Fu` option: PowerShell splits them otherwise.
