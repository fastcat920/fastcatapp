import Foundation

@main struct NativeParityTests {
  static func main() {
    let verificationNow = Date().timeIntervalSince1970
    precondition(NativeConnectionSubscriptionPolicy.canReuse(age: 1, now: verificationNow, limit: 100, used: 20, expiry: verificationNow + 7200, reset: nil))
    precondition(!NativeConnectionSubscriptionPolicy.canReuse(age: 60, now: verificationNow, limit: 100, used: 20, expiry: nil, reset: nil))
    precondition(!NativeConnectionSubscriptionPolicy.canReuse(age: 1, now: verificationNow, limit: 100, used: 90, expiry: nil, reset: nil))
    precondition(!NativeConnectionSubscriptionPolicy.canReuse(age: 1, now: verificationNow, limit: 100, used: 20, expiry: verificationNow + 3600, reset: nil))
    precondition(!NativeConnectionSubscriptionPolicy.canReuse(age: 1, now: verificationNow, limit: 100, used: 20, expiry: nil, reset: verificationNow + 60))
    precondition(!NativeConnectionSubscriptionPolicy.canReuse(age: nil, now: verificationNow, limit: 100, used: 20, expiry: nil, reset: nil))

    let latencyClock = Date(timeIntervalSince1970: 1_800_000_000)
    precondition(NativeAutomaticLatencyPolicy.shouldTest(last: nil, now: latencyClock))
    precondition(!NativeAutomaticLatencyPolicy.shouldTest(last: latencyClock.addingTimeInterval(-119), now: latencyClock))
    precondition(NativeAutomaticLatencyPolicy.shouldTest(last: latencyClock.addingTimeInterval(-120), now: latencyClock))
    precondition(NativeAutomaticLatencyPolicy.shouldTest(last: latencyClock, now: latencyClock, force: true))
    precondition(NativeAutomaticLatencyPolicy.shouldTest(last: latencyClock.addingTimeInterval(1), now: latencyClock))

    let documentSeconds = NativeDocumentDate.text("1700000000")
    precondition(documentSeconds == NativeDocumentDate.text("1700000000000"))
    precondition(documentSeconds == NativeDocumentDate.text("1700000000000000"))
    precondition(documentSeconds == NativeDocumentDate.text("2023-11-14T22:13:20Z"))
    precondition(documentSeconds?.contains(":") == true)
    precondition(NativeDocumentDate.text("") == nil)
    precondition(NativeDocumentDate.text("invalid") == "—")

    let remembered = NativeRememberedLogin.restore(enabled: true, email: "", savedEmail: "saved@example.com", savedPassword: "sample-secret")
    precondition(remembered.email == "saved@example.com" && remembered.password == "sample-secret")
    let disabled = NativeRememberedLogin.restore(enabled: false, email: "typed@example.com", savedEmail: "saved@example.com", savedPassword: "sample-secret")
    precondition(disabled.email == "typed@example.com" && disabled.password.isEmpty)
    let missing = NativeRememberedLogin.restore(enabled: true, email: "typed@example.com", savedEmail: nil, savedPassword: nil)
    precondition(missing.email == "typed@example.com" && missing.password.isEmpty)
    let yaml = """
    proxies:
    - name: HK
      type: vless
      reality-opts:
        type: nested
    - {name: 'US, test', type: trojan, server: example.com}
    proxy-groups:
      - name: Servers
        type: select
        proxies: [HK, 'US, test']
    """
    let types = TVSubscriptionNodes.protocolTypes(from: yaml)
    precondition(types["HK"] == "vless" && types["US, test"] == "trojan")
    precondition(TVSubscriptionNodes.parse(from: "proxies:\n- name: HK\n  type: vless\n").first?.type == "vless")
    precondition(TVSubscriptionNodes.protocolTypes(from: #"{"proxies":[{"name":"JP","type":"ss"}]}"#)["JP"] == "ss")
    let bill = NativeLockedOrderBill(total: 1200, balance: 300, discount: 500, activity: 200, coupon: 100, surplus: 0, refund: 0, deposit: false)
    precondition(bill.package == 2000 && bill.due == 1200 && bill.member == 200)
    let free = NativeLockedOrderBill(total: 0, balance: 2000, discount: 0, activity: 0, coupon: 0, surplus: 0, refund: 0, deposit: false)
    precondition(free.package == 2000 && free.due == 0)
    precondition(NativeMoney.symbol("CNY") == "¥" && NativeMoney.symbol("USD") == "$" && NativeMoney.symbol("HK$") == "HK$")
    let rich = NativeRichTextParser.parse("<p><strong>Bold <span style='color:#ff0000'>red</span> bold</strong> normal &amp; &#165;</p><script>hidden</script>")
    precondition(rich.contains { $0.text == "red" && $0.bold && $0.color == "#ff0000" })
    precondition(rich.contains { $0.text.contains("normal & ¥") && !$0.bold && $0.color == nil })
    precondition(!rich.map(\.text).joined().contains("hidden"))
    let mixed = NativeRichTextParser.parse("<p>**Bold** <span style='color:blue'>__Blue__</span></p>\n\n<p>Next</p>")
    precondition(mixed.contains { $0.text == "Bold" && $0.bold })
    precondition(mixed.contains { $0.text == "Blue" && $0.bold && $0.color == "blue" })
    precondition(mixed.map(\.text).joined() == "Bold Blue\nNext")
    let indented = NativeRichTextParser.parse("<p>\n  First\n  line\n</p>\n\n<p>Next</p>").map(\.text).joined()
    precondition(indented.contains("First line") && !indented.contains("\n\n"))
    let oldNotice = NativeRichTextParser.parse("<p>第一行\n<strong>加粗</strong>\n<span style='color:#ff0000'>红色</span></p>", notice: true)
    precondition(oldNotice.map(\.text).joined().contains("第一行\n加粗"))
    precondition(oldNotice.contains { $0.text == "加粗" && $0.bold })
    precondition(oldNotice.contains { $0.text == "红色" && $0.color == "#ff0000" })
    let styledNotice = NativeRichTextParser.parse("<span style='font-size:20px;text-decoration: underline'>提示</span>", notice: true)
    precondition(styledNotice.contains { $0.text == "提示" && $0.fontSize == 20 && $0.underline })
    let markdownNotice = NativeRichTextParser.parse("# 标题\n**重点** 和 *斜体*\n- 列表", notice: true)
    precondition(markdownNotice.contains { $0.text == "标题" && $0.heading && $0.bold })
    precondition(markdownNotice.contains { $0.text == "重点" && $0.bold })
    precondition(markdownNotice.contains { $0.text == "斜体" && $0.italic })
    precondition(markdownNotice.map(\.text).joined().contains("\n• 列表"))
    let linkedNotice = NativeRichTextParser.parse("<p><a href='https://example.com'>查看详情</a></p>", notice: true)
    precondition(linkedNotice.contains { $0.text == "查看详情" && $0.link?.host == "example.com" })
    let markdownLink = NativeRichTextParser.parse("[详情](https://example.com)", notice: true)
    precondition(markdownLink.contains { $0.text == "详情" && $0.link?.host == "example.com" })
    precondition(TVSubscriptionNodes.parse(from: "proxies: []\nproxy-groups: []").isEmpty)
    precondition(NativeRichTextParser.rgba("#123")?.count == 4)
    precondition(NativeConnectionClock.format(0) == "00:00:00")
    precondition(NativeConnectionClock.format(3661) == "01:01:01")
    precondition(NativeConnectionClock.format(3_600_000) == "999:59:59")
    precondition(NativeConnectionClock.format(-1) == "00:00:00")
    let now = Date(timeIntervalSince1970: 1_800_000_000)
    precondition(NativeDeviceState(status: "active", online: false, lastSeen: now.addingTimeInterval(-299), now: now).isOnline)
    precondition(!NativeDeviceState(status: "active", online: false, lastSeen: now.addingTimeInterval(-301), now: now).isOnline)
    precondition(!NativeDeviceState(status: "revoked", online: true, lastSeen: now, now: now).isOnline)
    precondition(NativeDeviceState.date("2026-12-06T10:00:00Z") != nil)
    print("Native parity: protocol parsing, locked billing, currency and rich text checks passed")
  }
}
