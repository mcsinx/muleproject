%dw 2.0
output application/json

---
{
    externalReference: payload.orderId,
    source: payload.sourceSystem,
    customerReference: payload.customer.id,
    orderCurrency: payload.currency,
    amount: payload.totalAmount,
    fulfillmentRoute: payload.flags.route,
    manualReview: payload.flags.requiresManualReview,
    shipping: {
        city: payload.shipping.city,
        state: payload.shipping.state,
        country: payload.shipping.country,
        method: payload.shipping.method
    },
    lines: payload.items map ((item) -> {
        lineNumber: item.lineNumber,
        sku: item.sku,
        quantity: item.quantity,
        unitPrice: item.unitPrice,
        amount: item.lineAmount,
        type: item.itemType
    })
}
