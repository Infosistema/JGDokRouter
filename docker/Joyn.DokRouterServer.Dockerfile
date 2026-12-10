FROM mcr.microsoft.com/dotnet/aspnet:6.0 AS base
WORKDIR /app
EXPOSE 80

FROM mcr.microsoft.com/dotnet/sdk:6.0 AS build
WORKDIR /src
COPY ["./Runners/Joyn.DokRouterServer", "./Runners/Joyn.DokRouterServer"]
COPY ["./Modules", "./Modules"]
COPY ["NuGet.config", "."]
# NuGet.config reads the GitHub Packages token from NUGET_AUTH_TOKEN. Pass it as a BuildKit secret,
# which is never stored in an image layer (context: the sources folder):
#   docker build --secret id=nuget_token,env=NUGET_AUTH_TOKEN -f docker/Joyn.DokRouterServer.Dockerfile sources
RUN --mount=type=secret,id=nuget_token \
    export NUGET_AUTH_TOKEN="$(cat /run/secrets/nuget_token 2>/dev/null)" && \
    if [ -z "$NUGET_AUTH_TOKEN" ]; then echo "Missing secret nuget_token: docker build --secret id=nuget_token,env=NUGET_AUTH_TOKEN ..." >&2; exit 1; fi && \
    dotnet restore "./Runners/Joyn.DokRouterServer/Joyn.DokRouterServer.csproj" --configfile "./NuGet.config"
COPY . .
# dotnet build and dotnet publish restore again, and can need the feeds, so they get the token too
RUN --mount=type=secret,id=nuget_token \
    export NUGET_AUTH_TOKEN="$(cat /run/secrets/nuget_token 2>/dev/null)" && \
    dotnet build "./Runners/Joyn.DokRouterServer/Joyn.DokRouterServer.csproj" -o /app/build

FROM build AS publish
RUN --mount=type=secret,id=nuget_token \
    export NUGET_AUTH_TOKEN="$(cat /run/secrets/nuget_token 2>/dev/null)" && \
    dotnet publish "./Runners/Joyn.DokRouterServer/Joyn.DokRouterServer.csproj" -c Release -o /app/publish

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .

RUN mkdir /logs
RUN chmod 777 /logs

ENTRYPOINT ["dotnet", "Joyn.DokRouterServer.dll"]

#RUN ls -la /src/