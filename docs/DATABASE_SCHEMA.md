# Database Schema

**Database:** SQLite for local development using Entity Framework Core 10.

The database provider is currently configured to use SQLite. Switching to another provider, such as PostgreSQL or SQL Server, may require provider-specific configuration and migration updates.

## Entity Relationship Diagram

```mermaid
erDiagram
    USERS ||--o{ LEGAL_CASES : owns
    USERS ||--o{ DOCUMENTS : uploads
    LEGAL_CASES ||--o{ DOCUMENTS : contains
    LEGAL_CASES ||--o{ GENERATED_DRAFTS : has
    DOCUMENTS o|--o{ GENERATED_DRAFTS : "source of"

    USERS {
        guid Id PK
        string FullName
        string Email UK
        string PasswordHash
        datetime CreatedAt
    }

    LEGAL_CASES {
        guid Id PK
        guid UserId FK
        string Title
        string Description
        string CaseType
        string Status
        datetime CreatedAt
        datetime UpdatedAt
    }

    DOCUMENTS {
        guid Id PK
        guid LegalCaseId FK
        guid UserId FK
        string OriginalFileName
        string StoredFileName
        string ContentType
        long FileSizeBytes
        string ProcessingStatus
        string ExtractedText
        datetime UploadedAt
    }

    GENERATED_DRAFTS {
        guid Id PK
        guid LegalCaseId FK
        guid DocumentId FK "Optional"
        string Title
        string Content
        string DraftType
        datetime CreatedAt
    }
```

## Database Tables

### 1. Users

Stores user account information.

| Column | Type | Constraints / Description |
|---|---|---|
| Id | GUID | Primary Key |
| FullName | string | Required |
| Email | string | Required, Unique |
| PasswordHash | string | Required |
| CreatedAt | datetime | UTC, default current UTC time |

### 2. LegalCases

Stores legal cases created by users.

| Column | Type | Constraints / Description |
|---|---|---|
| Id | GUID | Primary Key |
| UserId | GUID | Foreign Key to Users, Required |
| Title | string | Required |
| Description | string | Optional |
| CaseType | string | Optional |
| Status | string | Default: `Open` |
| CreatedAt | datetime | UTC |
| UpdatedAt | datetime | UTC |

### 3. Documents

Stores uploaded document metadata and processing information.

| Column | Type | Constraints / Description |
|---|---|---|
| Id | GUID | Primary Key |
| LegalCaseId | GUID | Foreign Key to LegalCases, Required |
| UserId | GUID | Foreign Key to Users, Required |
| OriginalFileName | string | Original uploaded file name |
| StoredFileName | string | Random GUID-based file name |
| ContentType | string | Uploaded MIME type |
| FileSizeBytes | long | File size in bytes |
| ProcessingStatus | string | Uploaded, Processing, Completed, Failed |
| ExtractedText | string | Optional, populated by document extraction service |
| UploadedAt | datetime | UTC |

### 4. GeneratedDrafts

Stores generated legal drafts associated with legal cases and optionally with source documents.

| Column | Type | Constraints / Description |
|---|---|---|
| Id | GUID | Primary Key |
| LegalCaseId | GUID | Foreign Key to LegalCases, Required |
| DocumentId | GUID | Optional Foreign Key to Documents |
| Title | string | Required |
| Content | string | Draft content |
| DraftType | string | Optional |
| CreatedAt | datetime | UTC |

## Entity Relationships

- One user can own multiple legal cases.
- One user can upload multiple documents.
- Each legal case belongs to one user.
- Each document belongs to one legal case and one user.
- One legal case can contain multiple documents.
- One legal case can have multiple generated drafts.
- A generated draft belongs to one legal case.
- A generated draft may optionally reference one source document.
- One document can be referenced by multiple generated drafts.

## Delete Behavior

- The `DocumentId` foreign key in `GeneratedDrafts` is optional.
- When a source document is deleted, its generated drafts are preserved and their `DocumentId` is set to NULL.
- The document-to-user relationship is configured with `DeleteBehavior.Restrict`.

## Document Upload API

### Endpoint

`POST /api/documents/upload`

**Content-Type:** `multipart/form-data`

### Request Parameters

| Field | Type | Required | Description |
|---|---|---|---|
| file | IFormFile | Yes | PDF or DOCX file, maximum 10 MB |
| caseId | GUID | No | Existing legal case belonging to the current development user |

If `caseId` is omitted, a new legal case is created automatically with the title `Untitled Case`.

### Successful Response

**HTTP Status:** `201 Created`

```json
{
  "documentId": "3bf2784d-5bcc-4a2c-acd2-85704c83e329",
  "fileName": "Statement_of_Claim.pdf",
  "status": "Uploaded",
  "message": "Document uploaded successfully."
}
```

### Error Responses

| HTTP Status | Description |
|---|---|
| 400 Bad Request | Empty file, unsupported extension, or invalid file signature |
| 404 Not Found | The specified case does not exist or does not belong to the current development user |
| 413 Payload Too Large | Uploaded file exceeds the configured maximum size |
| 500 Internal Server Error | Unexpected server-side error |

Example error response:

```json
{
  "status": 400,
  "message": "Unsupported file type. Allowed types: .pdf, .docx"
}
```

## File Validation

The upload service applies the following validation rules:

- Only `.pdf` and `.docx` extensions are allowed.
- Maximum file size is 10 MB.
- Empty files are rejected.
- File extension is checked before storage.
- Basic file signature validation is performed:
  - PDF files must start with `%PDF`.
  - DOCX files must start with the ZIP signature `PK`.
- Files that fail validation are rejected before being stored.

**Note:** DOCX validation currently checks the ZIP signature only; it does not perform complete validation of the DOCX internal structure.

## File Storage

- Uploaded files are stored in `backend/Storage/Documents`.
- The storage directory is outside the public web directory.
- Each uploaded file is saved using a randomly generated GUID-based filename.
- The original filename is stored in the database.
- File storage path and maximum file size are configurable through the `FileStorage` section in `appsettings.json`.

Example configuration:

```json
"FileStorage": {
  "RootPath": "Storage/Documents",
  "MaxFileSizeBytes": 10485760,
  "AllowedExtensions": [ ".pdf", ".docx" ]
}
```

The following files and directories must not be committed to the repository:

- `backend/app.db`
- `backend/Storage/`

They should be excluded through `.gitignore`.

## Local Setup

Run the following commands from the backend directory:

```bash
dotnet restore
dotnet ef database update
dotnet run --urls http://localhost:5003
```

Swagger UI is available in the development environment for testing the API endpoints.

## Current Implementation Notes

- Authentication has not been implemented yet.
- Document uploads temporarily use a development user with the email `dev@smartlegal.local`.
- When a case ID is supplied, the service checks that the case belongs to the current development user.
- The document processing status is stored using the `ProcessingStatus` enum, converted to a string in the database.
- The document analysis endpoint (`/api/documents/analyze`) is part of the AI-processing work and is not implemented by this document upload functionality.