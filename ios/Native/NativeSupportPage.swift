import FastCatSupport
import SwiftUI

@MainActor
struct NativeSupportPage: View {
  @ObservedObject var session: SessionStore
  let language: String
  @State private var support: FastCatSupport?
  @State private var owner: SessionStore.LoginIdentity?
  @State private var retry = 0
  @State private var unavailable = false

  private func t(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }

  private struct LoadID: Equatable {
    let owner: SessionStore.LoginIdentity?
    let retry: Int
  }

  var body: some View {
    Group {
      if let support, owner == session.loginIdentity {
        NativeSupportChat(support: support, session: session)
      } else if unavailable {
        VStack(spacing: 12) {
          Text(t("暂时无法加载在线客服", "Online support is temporarily unavailable"))
          Button(t("重试", "Retry")) { retry += 1 }
            .frame(minHeight: 44)
        }
        .padding()
      } else {
        ProgressView(t("正在加载在线客服…", "Loading online support…"))
      }
    }
    .navigationTitle(t("在线客服", "Customer Support"))
    .navigationBarTitleDisplayMode(.inline)
    .task(id: LoadID(owner: session.loginIdentity, retry: retry)) {
      unavailable = false
      let currentOwner = session.loginIdentity
      let result = await NativeSupportNotifications.shared.client(for: session, language: language)
      guard !Task.isCancelled, session.loginIdentity == currentOwner else { return }
      owner = currentOwner
      support = result
      unavailable = result == nil
    }

  }
}

@MainActor
private struct NativeSupportChat: View {
  @ObservedObject var support: FastCatSupport
  @ObservedObject var session: SessionStore
  @ObservedObject private var notifications = NativeSupportNotifications.shared
  @Environment(\.scenePhase) private var scenePhase

  var body: some View {
    FastCatChatView(support: support, managesConnection: !session.isSignedIn)
      .safeAreaInset(edge: .top, spacing: 0) {
        if let notice = notifications.notice {
          Text(notice).font(.footnote).padding(8)
        }
      }
      .onAppear { notifications.updateChatVisibility(scenePhase == .active, client: support) }
      .onDisappear { notifications.updateChatVisibility(false, client: support) }
      .onChange(of: scenePhase) { notifications.updateChatVisibility($0 == .active, client: support) }
      .onChange(of: support.soundEnabled) { notifications.saveSoundPreference($0) }
  }
}
