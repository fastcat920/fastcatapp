import ActivityKit
import Foundation
import UIKit
import WidgetKit

@MainActor
enum NativeTrafficActivity {
  static func publishConnection(_ connected: Bool) {
    FastCatVPNSystemState.update(connected: connected)
    if #available(iOS 18, *) {
      ControlCenter.shared.reloadControls(ofKind: FastCatVPNSystemState.kind)
    }
  }

  @available(iOS 16.2, *)
  static func run(connected: Bool, connectedSince: Date?, language: String) async {
    if !connected {
      for activity in Activity<FastCatTrafficActivity>.activities {
        await activity.end(nil, dismissalPolicy: .immediate)
      }
      return
    }
    guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
    var activity = Activity<FastCatTrafficActivity>.activities.first
    var sampler = NativeTrafficRateSampler()
    var lastSample: FastCatTrafficActivity.ContentState?
    var lastUpdateAt = -Double.infinity
    let localeIdentifier = TVLanguage.resolved(from: language).locale.identifier
    while !Task.isCancelled {
      // Existing activities can keep receiving samples while iOS grants background runtime.
      if activity == nil && UIApplication.shared.applicationState == .background {
        do { try await Task.sleep(nanoseconds: 1_000_000_000) } catch { return }
        continue
      }
      let nextPoll = ProcessInfo.processInfo.systemUptime + 1
      let reply = await NativeCoreIPC.invoke("getTotalTraffic", timeout: 3)
      let now = ProcessInfo.processInfo.systemUptime
      if let reply, !Task.isCancelled,
         let counters = try? JSONDecoder().decode(NativeTrafficRateSampler.Counters.self, from: Data(reply.utf8)),
         let rate = sampler.append(counters, at: now) {
        let sample = FastCatTrafficActivity.ContentState(
          up: rate.up, down: rate.down, localeIdentifier: localeIdentifier, connectedSince: connectedSince
        )
        if lastSample != sample || now - lastUpdateAt >= 3 {
          let content = ActivityContent(state: sample, staleDate: Date().addingTimeInterval(6))
          if let current = activity {
            guard current.activityState != .dismissed && current.activityState != .ended else { return }
            await current.update(content)
          } else {
            do {
              try Task.checkCancellation()
              activity = try Activity.request(attributes: FastCatTrafficActivity(), content: content, pushType: nil)
            } catch {
              // An inactive scene may be unable to start an activity yet.
              do { try await Task.sleep(nanoseconds: 1_000_000_000) } catch { return }
              continue
            }
          }
          lastSample = sample
          lastUpdateAt = now
        }
      }
      let wait = max(0, nextPoll - ProcessInfo.processInfo.systemUptime)
      do { try await Task.sleep(nanoseconds: UInt64(wait * 1_000_000_000)) }
      catch { return }
    }
  }
}
