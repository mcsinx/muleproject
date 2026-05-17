%dw 2.0
output application/java

fun pow2(n) = if (n <= 0) 1 else 2 * pow2(n - 1)

var baseDelay = (p("retry.baseDelayMillis") default 500) as Number
var maxDelay = (p("retry.maxDelayMillis") default 5000) as Number
var attempt = (vars.retryAttempt default 1) as Number
var calculatedDelay = baseDelay * pow2(attempt - 1)

---
min([maxDelay, calculatedDelay])
