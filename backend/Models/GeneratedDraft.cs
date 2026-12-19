namespace SmartLegalAssistant.Api.Models;

public class GeneratedDraft
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid LegalCaseId { get; set; }
    public LegalCase? LegalCase { get; set; }
    public Guid? DocumentId { get; set; }
    public Document? Document { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Content { get; set; } = string.Empty;
    public string? DraftType { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}