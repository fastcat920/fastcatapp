import Foundation

@main struct ReferralChecks {
  static func main() {
    let cases: [(Double, Double, Double, Double, Double)] = [
      (12, 20, 12000, 40000, 0.3), // Revenue can hold back an otherwise higher invite progress.
      (2, 20, 40000, 40000, 0.1),
      (20, 20, 40000, 40000, 1),
      (40, 20, 80000, 40000, 1),
      (0, 0, 100, 200, 0.5),
      (1, 2, 0, 0, 0.5),
      (0, 0, 0, 0, 1),
      (-1, 20, 0, 0, 0),
      (.nan, 20, 0, 0, 0),
      (1, 2, .infinity, 4, 0)
    ]
    for item in cases {
      let result = NativeReferralRules.progress(invites: item.0, requiredInvites: item.1, revenue: item.2, requiredRevenue: item.3)
      precondition(abs(result - item.4) < 0.000001)
    }
    print("Native referral: \(cases.count) checks passed")
  }
}
