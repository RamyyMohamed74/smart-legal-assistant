namespace SmartLegalAssistant.Api.Models;

public class LegalCase
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid UserId { get; set; }
    public User? User { get; set; }
    public string Title { get; set; } = string.Empty;
    public string? Description { get; set; }
    public string? CaseType { get; set; }
    public string Status { get; set; } = "Open";
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    public List<Document> Documents { get; set; } = new();
    public List<GeneratedDraft> GeneratedDrafts { get; set; } = new();
}