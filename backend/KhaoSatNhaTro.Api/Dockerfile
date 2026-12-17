# Stage 1: Build ASP.NET Core .NET 9 API
FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
WORKDIR /src

COPY KhaoSatNhaTro.Api.csproj ./
RUN dotnet restore KhaoSatNhaTro.Api.csproj

COPY . ./
RUN dotnet publish KhaoSatNhaTro.Api.csproj -c Release -o /app/publish /p:UseAppHost=false

# Stage 2: Runtime image
FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS final
WORKDIR /app

ENV ASPNETCORE_URLS=http://+:8080
ENV ASPNETCORE_ENVIRONMENT=Production
EXPOSE 8080

COPY --from=build /app/publish ./
ENTRYPOINT ["dotnet", "KhaoSatNhaTro.Api.dll"]
