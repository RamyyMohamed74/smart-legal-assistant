from typing import Literal
from pydantic import BaseModel, Field


# Party information
class Party(BaseModel):
    name: str | None = None
    address: str | None = None
    occupation: str | None = None


# Flexible additional information
class AdditionalDetail(BaseModel):
    name: str
    value: str


# Case information
class CaseDetails(BaseModel):
    case_type: str | None = None
    claimant: Party = Field(default_factory=Party)
    defendant: Party = Field(default_factory=Party)
    facts: list[str] = Field(default_factory=list)
    claims: list[str] = Field(default_factory=list)
    requested_relief: list[str] = Field(default_factory=list)
    documents: list[str] = Field(default_factory=list)
    additional_details: list[AdditionalDetail] = Field(
        default_factory=list
    )


# Input received from the backend
class AIRequest(BaseModel):
    message: str
    case_details: CaseDetails = Field(default_factory=CaseDetails)
    confirmed: bool = False


# Output returned to the backend
class AIResponse(BaseModel):
    status: Literal[
        "needs_information",
        "ready_for_review",
        "draft_generated"
    ]

    case_details: CaseDetails

    missing_information: list[str] = Field(
        default_factory=list
    )

    optional_information: list[str] = Field(
        default_factory=list
    )

    follow_up_questions: list[str] = Field(
        default_factory=list
    )

    message: str
    draft: str | None = None