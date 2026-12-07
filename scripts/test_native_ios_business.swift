import Foundation

@main struct NativeBusinessTests {
  static func main() {
    var count = 0
    for (input, expected) in [("0.01", 1), ("0.29", 29), ("12.34", 1234), ("999999.99", 99999999), (" 1.00 ", 100)] {
      precondition(NativeMoney.cents(input) == expected, "Exact monetary conversion failed"); count += 1
    }
    for input in ["", "0", "-1", "NaN", "inf", "1e2", "1.001", "1,00", "1.2.3", "99999999999999999999999999", ".01", "1."] {
      precondition(NativeMoney.cents(input, locale: Locale(identifier: "en_US")) == nil, "Invalid amount accepted"); count += 1
    }
    precondition(NativeMoney.cents("12,34", locale: Locale(identifier: "de_DE")) == 1234); count += 1
    precondition(NativeMoney.cents("1.234,56", locale: Locale(identifier: "de_DE")) == nil); count += 1
    precondition(NativeBusinessRules.qrChallenge("fastcat://login/qr?challenge=abc_123-X") == "abc_123-X"); count += 1
    for input in ["https://login/qr?challenge=x", "fastcat://login/qr?challenge=", "fastcat://login/qr?challenge=a&challenge=b", "fastcat://login/qr?challenge=../x", "fastcat://user@login/qr?challenge=x", "fastcat://login/other?challenge=x"] {
      precondition(NativeBusinessRules.qrChallenge(input) == nil, "Invalid QR authorization accepted"); count += 1
    }
    precondition(NativeBusinessRules.paymentURL("https://example.com/pay?order=123") != nil); count += 1
    for input in ["http://example.com", "javascript:alert(1)", "https://user:pass@example.com/pay", "file:///tmp/test", "alipay://payment"] {
      precondition(NativeBusinessRules.paymentURL(input) == nil, "Invalid checkout destination accepted"); count += 1
    }
    for (service, status, body, expected) in [("Netflix", 404, "", NativeStreamingStatus.originalsOnly), ("Disney+", 200, "not available in your region", .restricted), ("YouTube", 200, "PremiumPurchaseButton", .reachable), ("YouTube", 200, "ordinary page", .uncertain), ("Prime Video", 200, "{\"isServiceRestricted\": true}", .restricted), ("TikTok", 403, "Just a moment", .verificationRequired), ("Netflix", 0, "", .unreachable)] {
      precondition(NativeStreamingRules.classify(service: service, status: status, body: body) == expected, "Incorrect streaming signal classification"); count += 1
    }
    precondition(NativeRoutingRules.validate("example.com\n192.0.2.1\n2001:db8::/32")); count += 1
    for value in ["https://example.com", "foo..bar", "foo.-bar.com", "192.0.2.1/33", "2001:db8::/129", "*.example.com", "example.com,DIRECT", "999.999.999.999"] {
      precondition(!NativeRoutingRules.validate(value), "Invalid routing target accepted"); count += 1
    }
    precondition(NativeRoutingRules.rule("192.0.2.1", target: "DIRECT") == "IP-CIDR,192.0.2.1/32,DIRECT,no-resolve"); count += 1
    precondition(NativeRoutingRules.rule("2001:db8::/32", target: "PROXY") == "IP-CIDR6,2001:db8::/32,PROXY,no-resolve"); count += 1
    let checkoutCases: [(String, Int, Bool)] = [(#"{"type":-1,"data":true}"#, -1, true), (#"{"type":2,"data":null}"#, 2, true), (#"{"type":0,"data":"https://example.com/pay"}"#, 0, false), (#"{"data":{"type":1,"data":"https://example.com/pay"}}"#, 1, false)]
    for (json, type, completed) in checkoutCases {
      let response = try! JSONDecoder().decode(NativeCheckoutResponse.self, from: Data(json.utf8))
      precondition(response.type == type && response.completed == completed); count += 1
    }
    print("Native business rules: \(count) checks passed")
  }
}
