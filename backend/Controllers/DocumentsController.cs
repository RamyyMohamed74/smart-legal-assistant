using Microsoft.AspNetCore.Mvc;
using SmartLegalAssistant.Api.DTOs;
using SmartLegalAssistant.Api.Services;

namespace SmartLegalAssistant.Api.Controllers;

[ApiController]
[Route("api/documents")]
public class DocumentsController : ControllerBase
{
    private readonly DocumentService _documentService;

    public DocumentsController(DocumentService documentService)
    {
        _documentService = documentService;
    }

    [HttpPost("upload")]
    [Consumes("multipart/form-data")]
    [RequestSizeLimit(12 * 1024 * 1024)]
    [ProducesResponseType(typeof(DocumentUploadResponse), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status413PayloadTooLarge)]
    [ProducesResponseType(StatusCodes.Status500InternalServerError)]
    public async Task<IActionResult> Upload([FromForm] UploadDocumentRequest request)
    {
        try
        {
            var response = await _documentService.UploadAsync(request.File, request.CaseId);
            return StatusCode(StatusCodes.Status201Created, response);
        }
        catch (DocumentValidationException ex)
        {
            return StatusCode(ex.StatusCode, new { status = ex.StatusCode, message = ex.Message });
        }
    }
}