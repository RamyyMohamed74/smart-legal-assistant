# Smart Legal Assistant – Backend

## Overview
The backend of the Smart Legal Assistant project is built using ASP.NET Core and C#. It provides API endpoints that allow the frontend to communicate with the backend.

## Technologies
- C#
- ASP.NET Core Web API
- .NET 10
- Swagger / OpenAPI

## Project Structure

```text
backend/
├── Controllers/
├── Models/
├── DTOs/
├── Services/
├── Data/
├── Configuration/
├── Properties/
├── appsettings.json
├── appsettings.Development.json
├── Program.cs
└── SmartLegalAssistant.Api.csproj
```

## Prerequisites
- .NET 10 SDK
- Visual Studio Code or Visual Studio

## How to Run

1. Open a terminal inside the backend folder.
2. Restore dependencies:

```bash
dotnet restore
```

3. Build the project:

```bash
dotnet build
```

4. Run the backend:

```bash
dotnet run --urls http://0.0.0.0:5003
```

## API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/health` | Checks backend status |

## Swagger Documentation

When the backend is running, open:

http://localhost:5003/swagger

## CORS Configuration

The backend allows requests from the Flutter development frontend:

- `http://localhost:60899`

Allowed origins configured in appsettings.json.
## Health Check Response

A successful health check returns HTTP 200:

```json
{
  "status": "Healthy",
  "message": "Smart Legal Assistant API is running"
}
```

## Team Project
Smart Legal Assistant – Backend Development Team