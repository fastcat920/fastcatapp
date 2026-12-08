import Foundation

/// One short-lived marker per expanded view, scoped to the current VPN connection.
struct TrafficNoticePresentation {
  static let heartbeatInterval: TimeInterval = 2
  static let lifetime: TimeInterval = 8
  private let directory: URL

  init(container: URL, session: UUID) {
    directory = container.appendingPathComponent("Library/Caches/FastCatTrafficNotice", isDirectory: true)
      .appendingPathComponent(session.uuidString, isDirectory: true)
  }

  func prepare() throws {
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
  }

  func renew(view: UUID, now: TimeInterval = ProcessInfo.processInfo.systemUptime) throws {
    // Only the tunnel creates the directory. Late callbacks cannot recreate a stopped session.
    try Data(String(now).utf8).write(to: directory.appendingPathComponent(view.uuidString), options: .atomic)
  }

  func close(view: UUID) {
    try? FileManager.default.removeItem(at: directory.appendingPathComponent(view.uuidString))
  }

  func hasVisibleView(now: TimeInterval = ProcessInfo.processInfo.systemUptime) -> Bool {
    guard let files = try? FileManager.default.contentsOfDirectory(at: directory,
      includingPropertiesForKeys: nil, options: .skipsHiddenFiles) else { return false }
    return files.contains { file in
      guard UUID(uuidString: file.lastPathComponent) != nil,
            let value = try? String(contentsOf: file, encoding: .utf8),
            let last = TimeInterval(value) else { return false }
      return (0..<Self.lifetime).contains(now - last)
    }
  }

  func endSession() { try? FileManager.default.removeItem(at: directory) }
}
