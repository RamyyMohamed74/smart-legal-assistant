namespace SmartLegalAssistant.Api.Models;

public class Document
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid LegalCaseId { get; set; }
    public LegalCase? LegalCase { get; set; }
    public Guid UserId { get; set; }
    public User? User { get; set; }
    public string OriginalFileName { get; set; } = string.Empty;
    public string StoredFileName { get; set; } = string.Empty;
    public string ContentType { get; set; } = string.Empty;
    public long FileSizeBytes { get; set; }
    public ProcessingStatus ProcessingStatus { get; set; } = ProcessingStatus.Uploaded;
    public string? ExtractedText { get; set; }
    public DateTime UploadedAt { get; set; } = DateTime.UtcNow;
}