import Foundation

@main struct AuthChecks {
  static func main() {
    let emails: [(String, Bool)] = [("user@example.com", true), (" user+tag@example.co.uk ", true), ("", false), ("user", false), ("user@example", false), ("a@@example.com", false), ("a b@example.com", false), ("a@example.com\nother@example.com", false)]
    let codes: [(String, Bool)] = [("123456", true), ("000000", true), ("12345", false), ("1234567", false), ("12ab56", false), ("１２３４５６", false), (" 123456", false), ("123456\n", false)]
    for item in emails { precondition(NativeAuthRules.validEmail(item.0) == item.1, "Email format check failed") }
    for item in codes { precondition(NativeAuthRules.validCode(item.0) == item.1, "Verification code check failed") }
    print("Native auth: \(emails.count + codes.count) checks passed")
  }
}
