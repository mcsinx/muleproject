%dw 2.0
output application/json
import * from com::example::orderCommon

var rawItems = if (payload.items is Array) payload.items else []
var highValueThreshold = (p("business.highValueThreshold") default 1000) as Number
var defaultCurrency = (p("business.defaultCurrency") default "USD") as String
var defaultCountry = (p("business.defaultCountry") default "US") as String
var totalAmount = orderAmount(rawItems)
var route = fulfillmentRoute(rawItems, totalAmount, highValueThreshold)

---
{
    orderId: textOrNull(payload.orderId default payload.id),
    sourceSystem: upper(textOrNull(payload.sourceSystem) default "UNKNOWN"),
    correlationId: vars.correlationId,
    idempotencyKey: vars.idempotencyKey,
    customer: {
        id: textOrNull(payload.customer.id default payload.customerId),
        email: normalizeEmail(payload.customer.email),
        phone: normalizePhone(payload.customer.phone),
        firstName: textOrNull(payload.customer.firstName),
        lastName: textOrNull(payload.customer.lastName)
    },
    shipping: {
        addressLine1: textOrNull(payload.shipping.addressLine1),
        city: textOrNull(payload.shipping.city),
        state: textOrNull(payload.shipping.state),
        postalCode: textOrNull(payload.shipping.postalCode),
        country: upper(textOrNull(payload.shipping.country) default defaultCountry),
        method: upper(textOrNull(payload.shipping.method) default "STANDARD")
    },
    items: rawItems map ((item, index) -> {
        lineNumber: index + 1,
        sku: upper(textOrNull(item.sku) default "UNKNOWN"),
        quantity: (item.quantity default 0) as Number,
        unitPrice: (item.unitPrice default 0) as Number,
        lineAmount: lineAmount(item),
        itemType: if (isGiftCardSku(item.sku)) "GIFT_CARD" else "MERCHANDISE"
    }),
    currency: upper(textOrNull(payload.currency) default defaultCurrency),
    totalAmount: totalAmount,
    flags: {
        isHighValue: totalAmount >= highValueThreshold,
        giftCardOnly: isGiftCardOnly(rawItems),
        route: route,
        requiresManualReview: route == "HIGH_VALUE_REVIEW"
    }
}
