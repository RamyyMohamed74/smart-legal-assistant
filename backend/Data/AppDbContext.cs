
using Microsoft.EntityFrameworkCore;
using SmartLegalAssistant.Api.Models;

namespace SmartLegalAssistant.Api.Data;

public class AppDbContext : DbContext
{
    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options)
    {
    }

    public DbSet<User> Users => Set<User>();
    public DbSet<LegalCase> LegalCases => Set<LegalCase>();
    public DbSet<Document> Documents => Set<Document>();
    public DbSet<GeneratedDraft> GeneratedDrafts => Set<GeneratedDraft>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.Entity<User>()
            .HasIndex(u => u.Email)
            .IsUnique();

        modelBuilder.Entity<Document>()
            .Property(d => d.ProcessingStatus)
            .HasConversion<string>();

        // User -> LegalCases
        modelBuilder.Entity<LegalCase>()
            .HasOne(c => c.User)
            .WithMany()
            .HasForeignKey(c => c.UserId)
            .OnDelete(DeleteBehavior.Restrict);

        // User -> Documents
        modelBuilder.Entity<Document>()
            .HasOne(d => d.User)
            .WithMany()
            .HasForeignKey(d => d.UserId)
            .OnDelete(DeleteBehavior.Restrict);

        // LegalCase -> Documents
        modelBuilder.Entity<Document>()
            .HasOne(d => d.LegalCase)
            .WithMany(c => c.Documents)
            .HasForeignKey(d => d.LegalCaseId)
            .OnDelete(DeleteBehavior.Cascade);

        // LegalCase -> GeneratedDrafts
        modelBuilder.Entity<GeneratedDraft>()
            .HasOne(g => g.LegalCase)
            .WithMany(c => c.GeneratedDrafts)
            .HasForeignKey(g => g.LegalCaseId)
            .OnDelete(DeleteBehavior.Cascade);

        // Document -> GeneratedDrafts
        modelBuilder.Entity<GeneratedDraft>()
            .HasOne(g => g.Document)
            .WithMany()
            .HasForeignKey(g => g.DocumentId)
            .OnDelete(DeleteBehavior.SetNull);
    }
}
