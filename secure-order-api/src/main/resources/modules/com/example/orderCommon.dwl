%dw 2.0

import * from dw::core::Strings

fun textOrNull(value) = do {
    var textValue = trim((value default "") as String)
    ---
    if (isEmpty(textValue)) null else textValue
}

fun digitsOnly(value) = ((value default "") as String) replace /[^0-9]/ with ""

fun normalizePhone(value) = do {
    var digits = digitsOnly(value)
    ---
    if (isEmpty(digits)) null else digits
}

fun normalizeEmail(value) = do {
    var email = lower(textOrNull(value) default "")
    ---
    if (isEmpty(email)) null else email
}

fun lineAmount(item) =
    ((item.quantity default 0) as Number) * ((item.unitPrice default 0) as Number)

fun orderAmount(items) =
    sum((items default []) map ((item) -> lineAmount(item)))

fun isGiftCardSku(sku) =
    upper((sku default "") as String) startsWith "GC-"

fun isGiftCardOnly(items) =
    sizeOf(items default []) > 0 and ((items default []) every ((item) -> isGiftCardSku(item.sku)))

fun fulfillmentRoute(items, totalAmount, highValueThreshold) =
    if (isGiftCardOnly(items)) "DIGITAL_GIFT_CARD"
    else if (totalAmount >= highValueThreshold) "HIGH_VALUE_REVIEW"
    else "STANDARD_FULFILLMENT"

fun maskEmail(value) = do {
    var email = normalizeEmail(value)
    var parts = (email default "") splitBy "@"
    ---
    if (email == null or sizeOf(parts) != 2) null
    else (parts[0][0 to 0] default "*") ++ "***@" ++ parts[1]
}

fun maskPhone(value) = do {
    var digits = digitsOnly(value)
    ---
    if (isEmpty(digits)) null
    else "***" ++ (digits[-4 to -1] default "")
}

fun maskName(firstName, lastName) = do {
    var firstInitial = ((textOrNull(firstName) default "*")[0 to 0]) default "*"
    var lastInitial = ((textOrNull(lastName) default "*")[0 to 0]) default "*"
    ---
    firstInitial ++ ". " ++ lastInitial ++ "."
}
