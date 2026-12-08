import Foundation
import CryptoKit

/// Account-scoped, display snapshot and memory read cache. Transaction and authentication reads
/// deliberately bypass it; mutations and explicit refresh invalidate it.
actor NativeResponseCache {
  static let shared = NativeResponseCache()
  private struct Entry: Codable { let data: Data; let date: Date }
  private var entries: [String: Entry] = [:]
  private var jobs: [String: Task<Data, Error>] = [:]
  private var generation = UUID()
  private var owner = ""
  private var accountScope: String?
  func bind(owner: String, account: String) {
    let scope = account.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    if self.owner != owner || accountScope != scope {
      invalidate(clearPersisted: false); self.owner = owner; accountScope = scope.isEmpty ? nil : scope
    }
  }
  private var diskKey: String? {
    accountScope.map { "native.display.snapshot.v1." + SHA256.hash(data: Data($0.utf8)).map { String(format: "%02x", $0) }.joined() }
  }
  private func displayPath(_ key: String) -> Bool {
    let path = key.components(separatedBy: "|").last ?? ""
    return ["/user/plan/fetch", "/user/invite/fetch", "/user/invite/program", "/user/info", "/user/getSubscribe", "/guest/comm/config", "/user/comm/config", "/user/coupon/wallet"].contains(path)
  }
  private func persisted() -> [String: Entry] {
    guard let diskKey, let data = UserDefaults.standard.data(forKey: diskKey) else { return [:] }
    return (try? JSONDecoder().decode([String: Entry].self, from: data)) ?? [:]
  }
  private func persist(_ entry: Entry, key: String) {
    guard displayPath(key), let diskKey, entry.data.count <= 2_000_000 else { return }
    var saved = persisted().filter { Date().timeIntervalSince($0.value.date) < 86400 }
    saved[key] = entry
    if saved.count > 32 { saved = [key: entry] }
    if let data = try? JSONEncoder().encode(saved), data.count < 8_000_000 { UserDefaults.standard.set(data, forKey: diskKey) }
  }

  static func lifetime(_ path: String) -> TimeInterval {
    if path.hasPrefix("/user/knowledge/") || path == "/guest/comm/config" || path == "/user/comm/config" { return 300 }
    if path == "/user/plan/fetch" { return 120 }
    if path == "/user/getSubscribe" || path == "/user/info" || path.hasPrefix("/user/invite/") && !path.contains("save") { return 30 }
    if ["/user/balance/records", "/user/stat/getTrafficLog", "/user/coupon/wallet", "/user/ticket/fetch", "/user/devices"].contains(where: { path.hasPrefix($0) }) { return 15 }
    return 0
  }
  func invalidate(clearPersisted: Bool = true) {
    if clearPersisted, let diskKey { UserDefaults.standard.removeObject(forKey: diskKey) }
    generation = UUID(); entries.removeAll(); jobs.removeAll()
  }
  func snapshot(owner: String, key: String) -> Data? {
    guard self.owner == owner else { return nil }
    if let entry = entries[key], Date().timeIntervalSince(entry.date) < 600 { return entry.data }
    guard displayPath(key), let entry = persisted()[key], (0..<86400).contains(Date().timeIntervalSince(entry.date)) else { return nil }
    return entry.data
  }
  func read(owner: String, key: String, lifetime: TimeInterval, forceRefresh: Bool = false,
            work: @escaping @Sendable () async throws -> Data) async throws -> Data {
    guard lifetime > 0 else { return try await work() }
    if self.owner != owner { invalidate(clearPersisted: false); self.owner = owner; accountScope = nil }
    if !forceRefresh, let entry = entries[key], Date().timeIntervalSince(entry.date) < lifetime { return entry.data }
    if let job = jobs[key] {
      let revision = generation
      let data = try await job.value
      guard generation == revision else { throw CancellationError() }
      return data
    }
    let revision = generation
    let job = Task { try await work() }; jobs[key] = job
    do {
      let data = try await job.value
      guard generation == revision else { throw CancellationError() }
      if generation == revision {
        jobs[key] = nil
        if entries.count >= 64 || entries.values.reduce(0, { $0 + $1.data.count }) + data.count > 8_000_000 { entries.removeAll() }
        if data.count <= 2_000_000 {
          let entry = Entry(data: data, date: Date()); entries[key] = entry; persist(entry, key: key)
        }
      }
      return data
    } catch {
      if generation == revision { jobs[key] = nil }
      throw error
    }
  }
}
