FROM mcr.microsoft.com/dotnet/aspnet:6.0 AS base
WORKDIR /app
EXPOSE 80

FROM mcr.microsoft.com/dotnet/sdk:6.0 AS build
WORKDIR /src
COPY ["./Runners/Joyn.DokRouterLLMDemo", "./Runners/Joyn.DokRouterLLMDemo"]
COPY ["./Modules", "./Modules"]
COPY ["NuGet.config", "."]
# NuGet.config reads the GitHub Packages token from NUGET_AUTH_TOKEN. Pass it as a BuildKit secret,
# which is never stored in an image layer (context: the sources folder):
#   docker build --secret id=nuget_token,env=NUGET_AUTH_TOKEN -f docker/Joyn.DokRouterLLMDemo.Dockerfile sources
RUN --mount=type=secret,id=nuget_token \
    export NUGET_AUTH_TOKEN="$(cat /run/secrets/nuget_token 2>/dev/null)" && \
    if [ -z "$NUGET_AUTH_TOKEN" ]; then echo "Missing secret nuget_token: docker build --secret id=nuget_token,env=NUGET_AUTH_TOKEN ..." >&2; exit 1; fi && \
    dotnet restore "./Runners/Joyn.DokRouterLLMDemo/Joyn.DokRouterLLMDemo.csproj" --configfile "./NuGet.config"
COPY . .
# dotnet build and dotnet publish restore again, and can need the feeds, so they get the token too
RUN --mount=type=secret,id=nuget_token \
    export NUGET_AUTH_TOKEN="$(cat /run/secrets/nuget_token 2>/dev/null)" && \
    dotnet build "./Runners/Joyn.DokRouterLLMDemo/Joyn.DokRouterLLMDemo.csproj" -o /app/build

FROM build AS publish
RUN --mount=type=secret,id=nuget_token \
    export NUGET_AUTH_TOKEN="$(cat /run/secrets/nuget_token 2>/dev/null)" && \
    dotnet publish "./Runners/Joyn.DokRouterLLMDemo/Joyn.DokRouterLLMDemo.csproj" -c Release -o /app/publish

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .

RUN mkdir /logs
RUN chmod 777 /logs

RUN mkdir /files
RUN chmod 777 /files

RUN mkdir /files/Uploads
RUN chmod 777 /files/Uploads

RUN mkdir /files/Errors
RUN chmod 777 /files/Errors

RUN mkdir /files/Finish
RUN chmod 777 /files/Finish

RUN mkdir /security
RUN chmod 777 /security

RUN mkdir /ChatGPTPrompts
RUN chmod 777 /ChatGPTPrompts

RUN mkdir /SubClasses
RUN chmod 777 /SubClasses

ENTRYPOINT ["dotnet", "Joyn.DokRouterLLMDemo.dll"]

#RUN ls -la /src/