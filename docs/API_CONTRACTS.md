# Smart Legal Assistant - API Contracts

**Status:** Proposed - Pending Team Approval  
**Backend:** ASP.NET Core Web API

## 1. Base URL

Local development:

`http://localhost:5003`

All API responses use JSON unless otherwise specified.

## 2. Health Check

### GET `/health`

Checks whether the backend API is running.

**Successful response:** `200 OK`

```json
{
  "status": "Healthy",
  "message": "Smart Legal Assistant API is running",
  "timestamp": "2026-12-12T00:00:00Z"
}
```

## 3. Document Analysis

### POST `/api/documents/analyze`

Uploads a legal document and requests processing.

**Content-Type:** `multipart/form-data`

| Field | Type | Description |
|---|---|---|
| file | File | PDF or DOCX document |

**Proposed response:** `202 Accepted`

```json
{
  "documentId": "123",
  "fileName": "Statement_of_Claim.pdf",
  "status": "Processing",
  "message": "Document uploaded successfully and processing has started."
}
```

### GET `/api/documents/{documentId}`

Retrieves the processing status and result of an uploaded document.

**While processing:**

```json
{
  "documentId": "123",
  "fileName": "Statement_of_Claim.pdf",
  "status": "Processing"
}
```

**After processing:**

```json
{
  "documentId": "123",
  "fileName": "Statement_of_Claim.pdf",
  "status": "Completed",
  "extractedText": "Extracted document content...",
  "summary": "AI-generated document summary..."
}
```

Possible statuses:
- Processing
- Completed
- Failed

## 4. AI Chat

### POST `/api/chat/messages`

Sends a message to the AI legal assistant.

**Request:**

```json
{
  "conversationId": null,
  "message": "Explain this legal clause."
}
```

**Proposed response:** `200 OK`

```json
{
  "conversationId": "456",
  "reply": "Here is an explanation of the legal clause..."
}
```

The AI team must confirm the expected request and response formats and how conversation history will be handled.

## 5. Error Responses

| Status | Meaning |
|---|---|
| 400 | Invalid request or unsupported file |
| 404 | Document or resource not found |
| 413 | Uploaded file is too large |
| 500 | Unexpected server error |
| 503 | Required processing service unavailable |

**Proposed error response:**

```json
{
  "status": 400,
  "message": "The uploaded file is invalid."
}
```

## 6. Responsibilities and Integration

### Backend team
- Expose and document the API endpoints.
- Validate incoming requests and uploaded files.
- Coordinate document processing with the AI service.
- Return consistent responses to the frontend.
- Handle errors and service communication.

### Flutter frontend team
- Upload PDF and DOCX files using multipart/form-data.
- Display document processing status.
- Display extracted text and AI-generated summaries.
- Send chat messages and display AI responses.
- Handle loading and error states.

### AI service team
- Confirm the document-processing interface.
- Agree on extracted-text and summary response formats.
- Confirm the chat request and response format.
- Document how the backend should communicate with the AI service.

### Database and storage team
- Agree on document identifiers and persistence.
- Define document metadata and storage responsibilities.
- Coordinate how processing results are retrieved.

## 7. Important Notes

- These contracts are proposals and are not yet approved by the other teams.
- The backend-to-AI service contract must be agreed upon separately.
- Authentication and authorization requirements are still to be confirmed.
- File size limits and processing timeouts must be agreed upon.
- The document-processing workflow is proposed as asynchronous.
- Endpoint implementation will follow team approval and agreed responsibilities.