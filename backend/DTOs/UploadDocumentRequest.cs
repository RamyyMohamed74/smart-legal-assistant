namespace SmartLegalAssistant.Api.DTOs;

public class UploadDocumentRequest
{
    public IFormFile File { get; set; } = null!;
    public Guid? CaseId { get; set; }
}