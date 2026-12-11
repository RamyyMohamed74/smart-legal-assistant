
using Microsoft.AspNetCore.Mvc;

namespace SmartLegalAssistant.Api.Controllers
{
    [ApiController]
    [Route("health")]
    public class HealthController : ControllerBase
    {
        [HttpGet]
        public IActionResult Get()
        {
            return Ok(new
            {
                status = "Healthy",
                message = "Smart Legal Assistant API is running",
                timestamp = DateTime.UtcNow
            });
        }
    }
}
