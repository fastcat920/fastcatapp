import Foundation

@main
enum TrafficNoticePresentationTests {
  static func main() throws {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: directory) }
    let session = UUID()
    let publisher = TrafficNoticePresentation(container: directory, session: session)
    let extensionView = TrafficNoticePresentation(container: directory, session: session)
    let nextSession = TrafficNoticePresentation(container: directory, session: UUID())
    let first = UUID()
    let second = UUID()

    try publisher.prepare()
    try nextSession.prepare()
    precondition(!publisher.hasVisibleView(now: 10))
    try extensionView.renew(view: first, now: 10)
    precondition(publisher.hasVisibleView(now: 10))
    precondition(!nextSession.hasVisibleView(now: 11))
    for tick in stride(from: 12.0, through: 30, by: 2) {
      try extensionView.renew(view: first, now: tick)
      precondition(publisher.hasVisibleView(now: tick + 1))
    }
    try extensionView.renew(view: second, now: 31)
    extensionView.close(view: first)
    precondition(publisher.hasVisibleView(now: 32))
    extensionView.close(view: second)
    precondition(!publisher.hasVisibleView(now: 32))

    try extensionView.renew(view: first, now: 40)
    precondition(!publisher.hasVisibleView(now: 40 + TrafficNoticePresentation.lifetime))
    publisher.endSession()
    do {
      try extensionView.renew(view: first, now: 50)
      fatalError("A dismissed extension recreated a stopped VPN session")
    } catch {}
    precondition(!nextSession.hasVisibleView(now: 50))
    print("Notification presentation checks passed")
  }
}
