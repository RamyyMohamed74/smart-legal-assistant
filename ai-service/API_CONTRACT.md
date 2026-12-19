# AI Service API Contract

## 1. Overview

The AI Service is an independent Python microservice built using FastAPI and Google Gemini. It supports Arabic Statement of Claim generation through a multi-stage workflow.

**Version:** 0.1.0

**Local Base URL:** `http://127.0.0.1:8000`

**Swagger Documentation:** `http://127.0.0.1:8000/docs`

## 2. Health Check

**Method:** GET

**Endpoint:** `/health`

**Response:** 200 OK

```json
{
  "status": "healthy",
  "service": "AI Service"
}
```

This endpoint checks service availability without calling Gemini.

## 3. Statement of Claim Generation

**Method:** POST

**Endpoint:** `/api/ai/claims`

**Content-Type:** application/json

### Request Body

```json
{
  "message": "أريد إعداد صحيفة دعوى",
  "case_details": {},
  "confirmed": false
}
```

| Field | Type | Description |
|---|---|---|
| message | string | Required lawyer message |
| case_details | object | Previously collected case information |
| confirmed | boolean | Whether the lawyer has confirmed the reviewed information |

### Case Details Structure

- case_type: string or null
- claimant: Party object
- defendant: Party object
- facts: array of strings
- claims: array of strings
- requested_relief: array of strings
- documents: array of strings
- additional_details: array of name/value objects

Each Party object contains name, address, and occupation, which may be null.

### Response Structure

| Field | Type |
|---|---|
| status | string |
| case_details | object |
| missing_information | array of strings |
| optional_information | array of strings |
| follow_up_questions | array of strings |
| message | string |
| draft | string or null |

## 4. Workflow States

### needs_information

The AI extracts available case information and asks follow-up questions to collect missing required details.

No draft is generated.

### ready_for_review

The AI considers the required information sufficient for draft preparation.

The collected information must be displayed to the lawyer for review and editing.

No draft is generated.

### draft_generated

After confirmation, the AI generates an Arabic Statement of Claim draft using the confirmed case information.

The draft remains subject to lawyer review.

## 5. Backend Responsibilities

- Manage conversation sessions and case information.
- Send the latest case_details with each request.
- Return AI messages and follow-up questions to the frontend.
- Support reviewing and editing collected case information.
- Verify lawyer confirmation before sending confirmed=true.
- Preserve confirmed case information during draft generation.
- Handle AI Service errors appropriately.

The AI Service is stateless and does not independently store conversation history.

## 6. HTTP Status Codes

| Code | Description |
|---|---|
| 200 | Successful request |
| 422 | Invalid request body |
| 429 | AI provider rate limit exceeded |
| 502 | Provider request or AI response validation failed |
| 503 | AI model temporarily unavailable |
| 500 | Internal AI Service error |

## 7. Prototype Limitations

- Generated drafts require professional legal review.
- Egyptian legal sources are not independently retrieved or verified in the current prototype.
- RAG integration is proposed for Grad 2, subject to team and supervisor approval.
- AI-generated information may contain errors.
- Required and optional information classification may vary between responses.
- Gemini availability and rate limits may affect service operation.
- Authentication and trusted confirmation must be addressed during backend integration.

## 8. Integration Status

The AI Service has been implemented and tested independently.

The API contract is proposed and requires coordination with the backend developer before final integration.