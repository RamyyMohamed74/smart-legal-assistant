# Statement of Claim Chat — API Contract Coordination (Frontend ↔ Backend Member 3)

This document aligns the Flutter Statement of Claim chat UI (`frontend/lib/features/chat/`) with the backend proposal in `docs/API_CONTRACTS.md` (from `feature/backend-setup`).

## Endpoint

`POST /api/chat/messages`

### Request Body (`application/json`)

```json
{
  "conversationId": null,
  "message": "Draft a breach of contract claim",
  "contextType": "statement_of_claim"
}
```

| Field | Type | Required | Notes |
|---|---|---|---|
| `conversationId` | `string \| null` | Yes (`null` on first message) | Returned by the backend on the first turn and sent back on subsequent turns. |
| `message` | `string` | Yes | Non-empty user message text. |
| `contextType` | `string` | Optional (Proposed) | Helps backend/AI scope the assistant to `"statement_of_claim"`. Can be ignored if not needed yet. |

### Success Response (`200 OK`)

```json
{
  "conversationId": "456",
  "reply": "Here is an initial Statement of Claim draft..."
}
```

### Error Response (`4xx` / `5xx`)

```json
{
  "status": 503,
  "message": "Unable to reach the AI legal service. Please try again."
}
```

## Open Questions to Confirm with Backend Member 3
1. Does the backend persist conversation history by `conversationId`, or should Flutter send prior turns?
2. Should `contextType` (or an optional `documentId`) be kept for Statement of Claim drafting?
3. Will responses remain plain text/markdown in `reply`, or include structured draft sections later?
