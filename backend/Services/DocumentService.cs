
using System.IO.Compression;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using SmartLegalAssistant.Api.Configuration;
using SmartLegalAssistant.Api.Data;
using SmartLegalAssistant.Api.DTOs;
using SmartLegalAssistant.Api.Models;

namespace SmartLegalAssistant.Api.Services;

public class DocumentValidationException : Exception
{
    public int StatusCode { get; }

    public DocumentValidationException(
        string message,
        int statusCode = 400) : base(message)
    {
        StatusCode = statusCode;
    }
}

public class DocumentService
{
    private readonly AppDbContext _db;
    private readonly FileStorageOptions _options;
    private readonly IWebHostEnvironment _env;

    public DocumentService(
        AppDbContext db,
        IOptions<FileStorageOptions> options,
        IWebHostEnvironment env)
    {
        _db = db;
        _options = options.Value;
        _env = env;
    }

    public async Task<DocumentUploadResponse> UploadAsync(
        IFormFile? file,
        Guid? caseId)
    {
        // 1. Validate the uploaded file
        if (file is null || file.Length == 0)
        {
            throw new DocumentValidationException(
                "The uploaded file is invalid or empty.");
        }

        if (file.Length > _options.MaxFileSizeBytes)
        {
            throw new DocumentValidationException(
                $"File is too large. Maximum allowed size is " +
                $"{_options.MaxFileSizeBytes / (1024 * 1024)} MB.",
                413);
        }

        var extension = Path.GetExtension(file.FileName)
            .ToLowerInvariant();

        if (!_options.AllowedExtensions.Contains(extension))
        {
            throw new DocumentValidationException(
                $"Unsupported file type. Allowed types: " +
                $"{string.Join(", ", _options.AllowedExtensions)}");
        }

        if (!await HasValidSignatureAsync(file, extension))
        {
            throw new DocumentValidationException(
                "The file content does not match its file type.");
        }

        // 2. Find or create the development user and legal case
        var userId = await GetOrCreateDevUserAsync();
        var legalCaseId = await ResolveCaseAsync(caseId, userId);

        // 3. Prepare secure file storage
        var storedFileName = $"{Guid.NewGuid()}{extension}";

        var folder = Path.Combine(
            _env.ContentRootPath,
            _options.RootPath);

        Directory.CreateDirectory(folder);

        var fullPath = Path.Combine(folder, storedFileName);

        try
        {
            // 4. Save the file
            await using (var stream = File.Create(fullPath))
            {
                await file.CopyToAsync(stream);
            }

            // 5. Save document metadata in the database
            var originalFileName = Path.GetFileName(
                file.FileName.Replace('\\', '/'));

            var document = new Document
            {
                LegalCaseId = legalCaseId,
                UserId = userId,
                OriginalFileName = originalFileName,
                StoredFileName = storedFileName,
                ContentType = file.ContentType,
                FileSizeBytes = file.Length,
                ProcessingStatus = ProcessingStatus.Uploaded
            };

            _db.Documents.Add(document);

            await _db.SaveChangesAsync();

            // 6. Return the upload response
            return new DocumentUploadResponse
            {
                DocumentId = document.Id.ToString(),
                FileName = document.OriginalFileName,
                Status = document.ProcessingStatus.ToString(),
                Message = "Document uploaded successfully."
            };
        }
        catch
        {
            // Remove the saved file if the upload or database save fails
            if (File.Exists(fullPath))
            {
                File.Delete(fullPath);
            }

            throw;
        }
    }

    // Validate PDF and DOCX file signatures and structure
    private static async Task<bool> HasValidSignatureAsync(
        IFormFile file,
        string extension)
    {
        if (extension == ".pdf")
        {
            var header = new byte[4];

            await using var stream = file.OpenReadStream();

            var read = await stream.ReadAsync(header.AsMemory(0, 4));

            return read == 4 &&
                   header[0] == 0x25 &&
                   header[1] == 0x50 &&
                   header[2] == 0x44 &&
                   header[3] == 0x46;
        }

        if (extension == ".docx")
        {
            try
            {
                await using var stream = file.OpenReadStream();

                using var archive = new ZipArchive(
                    stream,
                    ZipArchiveMode.Read);

                return archive.GetEntry("[Content_Types].xml") != null &&
                       archive.GetEntry("word/document.xml") != null;
            }
            catch (InvalidDataException)
            {
                return false;
            }
            catch (IOException)
            {
                return false;
            }
        }

        return false;
    }

    // Get or create the temporary development user
    private async Task<Guid> GetOrCreateDevUserAsync()
    {
        const string devEmail = "dev@smartlegal.local";

        var user = await _db.Users.FirstOrDefaultAsync(
            u => u.Email == devEmail);

        if (user is null)
        {
            user = new User
            {
                FullName = "Development User",
                Email = devEmail,
                PasswordHash = "not-a-real-password"
            };

            _db.Users.Add(user);

            await _db.SaveChangesAsync();
        }

        return user.Id;
    }

    // Find an existing case or create a new one
    private async Task<Guid> ResolveCaseAsync(
        Guid? caseId,
        Guid userId)
    {
        if (caseId.HasValue)
        {
            var exists = await _db.LegalCases.AnyAsync(
                c => c.Id == caseId.Value &&
                     c.UserId == userId);

            if (!exists)
            {
                throw new DocumentValidationException(
                    "Legal case not found.",
                    404);
            }

            return caseId.Value;
        }

        var legalCase = new LegalCase
        {
            UserId = userId,
            Title = "Untitled Case"
        };

        _db.LegalCases.Add(legalCase);

        await _db.SaveChangesAsync();

        return legalCase.Id;
    }
}

