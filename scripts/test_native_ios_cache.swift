import Foundation

actor Calls {
  var value = 0
  func next() -> Data { value += 1; return Data([UInt8(value)]) }
}

@main struct CacheChecks {
  static func main() async throws {
    var passed = 0
    func check(_ value: Bool) { precondition(value); passed += 1 }
    let cache = NativeResponseCache(), calls = Calls()
    let a = try await cache.read(owner: "A", key: "info", lifetime: 30) { await calls.next() }
    let b = try await cache.read(owner: "A", key: "info", lifetime: 30) { await calls.next() }
    check(a == b); let one = await calls.value; check(one == 1)
    let other = try await cache.read(owner: "B", key: "info", lifetime: 30) { await calls.next() }
    check(other != a)
    await cache.invalidate()
    let empty = await cache.snapshot(owner: "B", key: "info"); check(empty == nil)
    async let first = cache.read(owner: "B", key: "plans", lifetime: 30) { try await Task.sleep(nanoseconds: 50_000_000); return await calls.next() }
    async let second = cache.read(owner: "B", key: "plans", lifetime: 30) { await calls.next() }
    let pair = try await (first, second); check(pair.0 == pair.1)
    let before = await calls.value
    _ = try await cache.read(owner: "B", key: "order", lifetime: 0) { await calls.next() }
    _ = try await cache.read(owner: "B", key: "order", lifetime: 0) { await calls.next() }
    let after = await calls.value; check(after - before == 2)
    let wrong = await cache.snapshot(owner: "A", key: "plans"); check(wrong == nil)
    let stale = Task { try await cache.read(owner: "B", key: "slow", lifetime: 30) { try await Task.sleep(nanoseconds: 80_000_000); return Data([99]) } }
    try await Task.sleep(nanoseconds: 20_000_000); await cache.invalidate()
    do { _ = try await stale.value; preconditionFailure("Invalidated result escaped") } catch is CancellationError { check(true) }
    check(NativeResponseCache.lifetime("/user/order/fetch") == 0)
    check(NativeResponseCache.lifetime("/user/invite/save") == 0)
    check(NativeResponseCache.lifetime("/user/knowledge/fetch?language=en-US") == 300)
    check(NativeResponseCache.lifetime("/user/devices") == 15)
    let displayKey = "https://test.invalid|en|/user/plan/fetch"
    let account = "cache-test-" + UUID().uuidString
    let disk = NativeResponseCache()
    await disk.bind(owner: "old-token", account: account)
    _ = try await disk.read(owner: "old-token", key: displayKey, lifetime: 120) { Data([42]) }
    let restarted = NativeResponseCache()
    await restarted.bind(owner: "new-token", account: account)
    let restored = await restarted.snapshot(owner: "new-token", key: displayKey); check(restored == Data([42]))
    let different = NativeResponseCache()
    await different.bind(owner: "other-token", account: account + "-other")
    let isolated = await different.snapshot(owner: "other-token", key: displayKey); check(isolated == nil)
    let fresh = try await restarted.read(owner: "new-token", key: displayKey, lifetime: 120) { Data([43]) }
    check(fresh == Data([43])) // Disk snapshots must never short-circuit a fresh read.
    await restarted.invalidate()
    let cleared = await restarted.snapshot(owner: "new-token", key: displayKey); check(cleared == nil)
    print("Passed \(passed) cache checks")
  }
}
