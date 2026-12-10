# JGDokRouter
JGDokRouter is a pipeline manager that generalizes activities and provides a way to orchestrate them efficiently

## Building

The projects restore NuGet packages from the three feeds listed in `sources/NuGet.config`:

- nuget.org;
- Infosistema's GitHub Packages feed, `https://nuget.pkg.github.com/Infosistema/index.json`, for `Joyn.Timelog.Client` and `Joyn.Timelog.Common` (private packages);
- DocDigitizer's GitHub Packages feed, `https://nuget.pkg.github.com/docdigitizer/index.json`, for `DocDigitizer.Common.*` (public packages).

GitHub's NuGet feeds require a token even for public packages. `sources/NuGet.config` reads it from the `NUGET_AUTH_TOKEN` environment variable, so no token is stored in this repository. Use a GitHub personal access token (classic) with the `read:packages` scope, from an account that can read Infosistema's packages:

```sh
export NUGET_AUTH_TOKEN=<token>        # PowerShell: $env:NUGET_AUTH_TOKEN = "<token>"
dotnet restore sources/Runners/Joyn.DokRouterServer/Joyn.DokRouterServer.csproj
```

With the GitHub CLI, `gh auth refresh -s read:packages` adds the scope, and `export NUGET_AUTH_TOKEN=$(gh auth token)` sets the variable.

Docker builds take the token as a BuildKit secret, which is not stored in any image layer:

```sh
docker build --secret id=nuget_token,env=NUGET_AUTH_TOKEN -f docker/Joyn.DokRouterServer.Dockerfile -t jgdokrouterserver sources
```

**This repository is public: never write a token into `NuGet.config`.** `sources/NuGet.config` used to be ignored by git, so an older clone may hold a local copy with a token in it. Delete that copy before pulling (git refuses to overwrite it), and use the committed file with `NUGET_AUTH_TOKEN` instead.
