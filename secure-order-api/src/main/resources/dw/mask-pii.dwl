%dw 2.0
output application/json
import * from com::example::orderCommon

---
{
    orderId: payload.orderId,
    sourceSystem: payload.sourceSystem,
    correlationId: payload.correlationId,
    idempotencyKey: payload.idempotencyKey,
    customer: {
        id: payload.customer.id,
        email: maskEmail(payload.customer.email),
        phone: maskPhone(payload.customer.phone),
        maskedName: maskName(payload.customer.firstName, payload.customer.lastName)
    },
    shipping: {
        city: payload.shipping.city,
        state: payload.shipping.state,
        country: payload.shipping.country,
        method: payload.shipping.method
    },
    items: payload.items map ((item) -> {
        lineNumber: item.lineNumber,
        sku: item.sku,
        quantity: item.quantity,
        lineAmount: item.lineAmount,
        itemType: item.itemType
    }),
    currency: payload.currency,
    totalAmount: payload.totalAmount,
    flags: payload.flags
}
