# Smart Legal Assistant - Backend

## Overview

The backend of the Smart Legal Assistant project is built using ASP.NET Core and C#. It provides API endpoints that allow the Flutter frontend to communicate with the backend.

## Technologies

- C#
- ASP.NET Core Web API
- .NET 10
- Swagger / OpenAPI

## Project Structure

```text
backend/
|-- Controllers/
|   |-- HealthController.cs
|-- Middleware/
|   |-- ExceptionHandlingMiddleware.cs
|-- Models/
|-- DTOs/
|-- Services/
|-- Data/
|-- Configuration/
|-- Properties/
|-- appsettings.json
|-- Program.cs
|-- SmartLegalAssistant.Api.csproj
|-- README.md
```

API contracts are documented separately in `docs/API_CONTRACTS.md`.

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

Additional endpoints are proposed in `docs/API_CONTRACTS.md` and are pending team approval.

## Swagger Documentation

When the backend is running, open:

http://localhost:5003/swagger

## CORS Configuration

The backend allows requests from the Flutter development frontend:

- `http://localhost:60899`

Allowed origins are configured in `appsettings.json`.

If the Flutter frontend uses a different development port, update the allowed origins accordingly.

## Environment Configuration

Shared configuration is stored in `appsettings.json`.

`appsettings.Development.json` is optional and local to each developer. It is ignored by Git to avoid committing local settings or secrets.

Do not commit credentials, API keys, or other secrets.

## Health Check Response

A successful health check returns HTTP 200:

```json
{
  "status": "Healthy",
  "message": "Smart Legal Assistant API is running"
}
```

## Error Handling

The backend includes global exception-handling middleware that logs unexpected errors and returns a consistent JSON error response.

## Team Project

Smart Legal Assistant - Backend Development Team