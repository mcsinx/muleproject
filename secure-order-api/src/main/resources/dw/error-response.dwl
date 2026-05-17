%dw 2.0
output application/json

var errorType = (error.errorType.identifier default "INTERNAL_ERROR") as String
var responseCode =
    if (errorType contains "VALIDATION") "BAD_REQUEST"
    else if (errorType contains "DUPLICATE") "DUPLICATE_OR_IN_PROGRESS"
    else "INTERNAL_ERROR"

---
{
    correlationId: vars.correlationId default attributes.headers.'x-correlation-id' default null,
    code: responseCode,
    message:
        if (responseCode == "BAD_REQUEST") "Request validation failed"
        else if (responseCode == "DUPLICATE_OR_IN_PROGRESS") "Request is already being processed"
        else "Request could not be completed"
}
