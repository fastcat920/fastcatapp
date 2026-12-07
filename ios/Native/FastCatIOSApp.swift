import SwiftUI
import Network
import CryptoKit
import UniformTypeIdentifiers

@main
struct FastCatIOSApp: App {
  @UIApplicationDelegateAdaptor(NativeSupportNotifications.self) private var notifications
  var body: some Scene {
    WindowGroup { NativeHome().dynamicTypeSize(...DynamicTypeSize.xxxLarge) }
  }
}

@MainActor
private struct NativeHome: View {
  @AppStorage("fastcat.native-ios.privacy-accepted") private var accepted = false
  @AppStorage("fastcat.native-ios.selected-node") private var selected = ""
  @Environment(\.scenePhase) private var scenePhase
  @Environment(\.colorScheme) private var colorScheme
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize
  @StateObject private var session = SessionStore()
  @ObservedObject private var settingsRuntime = NativeRoutingRuntime.shared
  @StateObject private var network = NativeNetworkState()
  @ObservedObject private var supportNotifications = NativeSupportNotifications.shared
  @State private var email = ""
  @State private var password = ""
  @State private var profile = ""
  @State private var nodes: [TVProxyNode] = []
  @State private var status = "disconnected"
  @State private var connectedSince: Date?
  @State private var connectionStage: String?
  @State private var summaryVerifiedAt: Date?
  @State private var error: String?
  @State private var busy = false
  @State private var sessionRestored = false
  @State private var declinedPrivacy = false
  @State private var serviceReady = false
  @State private var preparingService = false
  @State private var preparationError: String?
  @State private var preparationStep = ""
  @State private var refreshingSubscription = false
  @State private var silentSubscriptionRefresh = false
  @State private var subscriptionStartupPending = true
  @State private var subscriptionRefreshOwner: SessionStore.LoginIdentity?
  @State private var subscriptionRefreshID = UUID()
  @State private var profileOwner: SessionStore.LoginIdentity?
  @State private var subscriptionError: String?
  @State private var toast: String?
  @State private var selectedTab = 0
  @State private var previewPage: String?
  @State private var showingNodes = false
  @State private var nodeSearch = ""
  @State private var serviceReachable: Bool?
  @State private var showingDiagnostics = false
  @State private var showingSupport = false
  @State private var groupURL: URL?
  @State private var accountDataGeneration = UUID()
  @State private var requiredUpdate: TVUpdateInfo?
  @State private var showingAccount = false
  @State private var confirmLogout = false
  @State private var revealPassword = false
  @State private var summary: TVSubscriptionSummary?
  @State private var delays: [String: Int] = [:]
  @State private var testingLatency = false
  @State private var testingNodes: Set<String> = []
  @State private var latencyTask: Task<Void, Never>?
  @State private var latencyGeneration = UUID()
  @State private var singleLatencyTasks: [String: Task<Void, Never>] = [:]
  @State private var singleLatencyIDs: [String: UUID] = [:]
  @State private var batchLatencyNames: Set<String> = []
  @State private var latencyTestedAt: [String: Date] = [:]
  @State private var latencyAutomatic = false
  @State private var automaticLatencyRequest: Task<Void, Never>?
  @State private var automaticLatencyBatchKey: String?
  @State private var authFlow: NativeAuthFlowKind?
  @ScaledMetric(relativeTo: .body) private var informationCardHeight = 172
  @State private var notices: [TVNotice] = []
  @State private var noticeLoadFailed = false
  @State private var noticeIndex = 0
  @State private var noticeHasSnapshot = false
  @State private var selectedNotice: TVNotice?
  @State private var website: URL?
  @State private var loadingAccountData = false
  @State private var accountDataError: String?
  @AppStorage("fastcat.native-ios.mode") private var mode = "rule"
  @AppStorage("fastcat.native-ios.language") private var language = "system"
  @AppStorage("fastcat.native-ios.appearance") private var appearance = "system"
  @AppStorage("fastcat.native-ios.remember-password") private var rememberPassword = false
  private let blue = Color(red: 0.18, green: 0.31, blue: 0.59)
  private let vpn = VPNManager.shared

  private var previewScenario: String? {
#if DEBUG && targetEnvironment(simulator)
    return ProcessInfo.processInfo.environment["FASTCAT_UI_SCENARIO"]
#else
    return nil
#endif
  }

  private var connected: Bool { status == "connected" }
  private var noticeScope: String { (session.email ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased() + "|" + language }


  var body: some View {
    TabView(selection: $selectedTab) {
    NavigationView {
      GeometryReader { geometry in
      ScrollView {
       VStack(alignment: .leading, spacing: 24) {
        if (!accepted && previewScenario == nil) || previewScenario == "privacy" {
          VStack(alignment: .leading, spacing: 20) {
            Text(title("使用 FastCat 前，请了解以下信息。", "Before using FastCat, please review how the service handles data.")).font(.system(size: 20, weight: .semibold))
            Text(title("账号与设备：邮箱、账号标识、设备标识及设备信息用于登录、设备数量限制和会话管理。\n\n套餐与订单：套餐、流量用量和订单信息用于提供服务及核对付款。\n\nVPN 流量：连接时，客户端和所选节点会处理目标地址、DNS 查询及网络流量，以完成转发和分流。\n\n诊断与客服：网络检测会联系检测服务；提交诊断报告、客服消息或附件时，相应信息会发送给所选服务。请勿提交密码或其他敏感信息。\n\n详细的数据收集、保存、第三方处理和删除规则，请阅读隐私政策。", "Account and devices: Your email, account identifier, device identifier and device information support sign-in, device limits and session management.\n\nPlans and orders: Plan details, traffic usage and order information support service delivery and payment verification.\n\nVPN traffic: While connected, the client and selected server process destination addresses, DNS queries and network traffic to route your connections.\n\nDiagnostics and support: Network checks contact testing services. When you submit diagnostic reports, support messages or attachments, that information is sent to the selected service. Do not submit passwords or other sensitive information.\n\nRead the Privacy Policy for the detailed collection, retention, third-party processing and deletion rules.")).font(.system(size: 16)).lineSpacing(8).fixedSize(horizontal: false, vertical: true)
            HStack {
              Link(title("阅读隐私政策", "Read Privacy Policy"), destination: legalURL("FastCatPrivacyPolicyURL", fallback: "privacy")).frame(maxWidth: .infinity)
              Link(title("阅读服务条款", "Read Terms of Service"), destination: legalURL("FastCatTermsOfServiceURL", fallback: "terms")).frame(maxWidth: .infinity)
            }.buttonStyle(.plain).multilineTextAlignment(.center).frame(minHeight: 44)
            if declinedPrivacy { Text(title("你可以关闭应用；在继续之前不会进入登录或连接界面。", "You may close the app. Sign-in and connection screens remain unavailable until you continue.")).foregroundStyle(.secondary) }
            HStack(spacing: 12) {
              Button(title("暂不同意", "Not now")) { declinedPrivacy = true }.foregroundStyle(FCStatus.error).frame(maxWidth: .infinity, minHeight: 48)
              Button(title("同意并继续", "Agree and Continue")) { accepted = true }.frame(maxWidth: .infinity, minHeight: 48)
            }
          }.buttonStyle(.plain).padding(.horizontal, 8).frame(maxWidth: 600)
        } else if !session.isSignedIn {
          VStack(alignment: .leading, spacing: 20) {
            VStack(spacing: 12) {
              Image("LaunchImage").resizable().scaledToFit().frame(width: 64, height: 64)
                .frame(width: 80, height: 80).background(Color.accentColor.opacity(0.1), in: Circle()).accessibilityHidden(true)
              Text(title("快猫", "FastCat")).fcFont(.price, weight: .medium)
            }.frame(maxWidth: .infinity)
            NativeInputRow(title: FCFlutterText.get("fcboardEmail", language: language), value: $email, keyboard: .emailAddress, contentType: .username, icon: "email_outlined", validationMessage: !email.isEmpty && !NativeAuthRules.validEmail(email) ? title("请输入有效的邮箱地址", "Enter a valid email address") : nil).disabled(busy)
            if !email.isEmpty && !NativeAuthRules.validEmail(email) { Text(title("请输入有效的邮箱地址", "Enter a valid email address")).fcFont(.caption).foregroundStyle(FCStatus.error).frame(maxWidth: .infinity, alignment: .leading) }
            NativeInputRow(title: FCFlutterText.get("fcboardPassword", language: language), value: $password, secure: true, contentType: .password, icon: "lock_outlined").disabled(busy)
            Button { rememberPassword.toggle() } label: {
              HStack(spacing: 8) {
                Image(systemName: rememberPassword ? "checkmark.square.fill" : "square").font(.system(size: 22)).foregroundStyle(homeTint)
                Text(FCFlutterText.get("fcboardRememberPassword", language: language)).fcFont(.body).foregroundStyle(.primary)
                Spacer(minLength: 0)
              }.frame(minHeight: 44).contentShape(Rectangle())
            }.buttonStyle(.plain).disabled(busy).accessibilityValue(rememberPassword ? title("已勾选", "Checked") : title("未勾选", "Unchecked"))
              .onChange(of: rememberPassword) { enabled in
                if !enabled { KeychainStore.delete(key: "remembered-login"); KeychainStore.delete(key: "remembered-password") }
              }
            if !serviceReady { preparationFeedback }
            Button { perform { try await signIn() } } label: {
              HStack {
                if busy || preparingService { ProgressView().tint(FCFlutterStyle.onPrimary(colorScheme)) }
                Text(FCFlutterText.get(preparingService ? "fcboardLoadingConfiguration" : busy ? "fcboardLoggingIn" : "fcboardLogin", language: language, fallback: title(busy ? "正在登录…" : "登录", busy ? "Signing in…" : "Login")))
              }
            }.buttonStyle(FCFlutterPrimaryButtonStyle(busy: busy || preparingService))
              .disabled(busy)
              .disabled(!sessionRestored || !serviceReady || !NativeAuthRules.validEmail(email) || password.isEmpty)
            HStack(alignment: .top, spacing: 16) {
              Button(title("注册账号", "Create an Account")) { authFlow = .register }
                .frame(maxWidth: .infinity, minHeight: 44)
              Button(title("忘记密码", "Forgot Password")) { authFlow = .resetPassword }
                .frame(maxWidth: .infinity, minHeight: 44)
            }.fcFont(.body).disabled(busy || !serviceReady)
            NativeVersionLink(language: language) { NativeAboutPage(language: language) }
          }.frame(maxWidth: 400).frame(maxWidth: .infinity)
        } else {
          homeDashboard(minimumHeight: geometry.size.height - 112,
            buttonCenterY: (geometry.size.height + geometry.safeAreaInsets.bottom - geometry.safeAreaInsets.top) / 2 - 16)

        }
        if !session.isSignedIn, let message = session.errorMessage ?? error {
          VStack(alignment: .leading, spacing: 12) {
            Label(message, systemImage: "exclamationmark.circle").foregroundColor(FCStatus.error).fixedSize(horizontal: false, vertical: true)
              .accessibilityLabel(title("错误", "Error") + ". " + message)
            if session.isSignedIn { Button(title("重试", "Try Again")) { perform { try await refresh() } }.disabled(busy || connected) }
          }.nativeCard()
        }
       }.padding(session.isSignedIn ? 16 : 20).padding(.bottom, 0)
        .frame(maxWidth: session.isSignedIn ? 760 : 640).frame(maxWidth: .infinity)
      }.background((colorScheme == .dark ? FCFlutterStyle.darkPage : FCFlutterStyle.page).ignoresSafeArea())

      }
      .background {
        NavigationLink(destination: nodePage, isActive: $showingNodes) { EmptyView() }
          .hidden()
      }
      .navigationBarHidden(false)
      .navigationTitle("").navigationBarTitleDisplayMode(.inline)
      .fcNativeLeadingTitle(plain: session.isSignedIn) {
        if session.isSignedIn {
          HStack(spacing: 6) {
            Image("LaunchImage").resizable().scaledToFit().frame(width: 44, height: 44).accessibilityHidden(true)
            Text(title("快猫", "FastCat")).font(.headline).accessibilityAddTraits(.isHeader)
          }
        } else if (!accepted && previewScenario == nil) || previewScenario == "privacy" { Text(title("VPN 数据使用说明", "VPN Data Use")).font(.headline) } else { websiteAction }
      }
      .toolbar {
        ToolbarItem(placement: .navigationBarTrailing) {
          if session.isSignedIn { homeActions }
          else if accepted || previewScenario != nil {
            HStack(spacing: 10) {
              if preparingService { ProgressView().controlSize(.small) }
              Button { showingSupport = true } label: {
                FCServiceActionLabel(support: true, language: language)
              }
            }.font(.subheadline)
          }
        }
      }
    }
    .navigationViewStyle(.stack).dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    .modifier(FCNativeTabBarVisibility(hidden: !session.isSignedIn))
    .tabItem { Label(title("首页", "Home"), systemImage: "house") }
    .tag(0)
    if session.isSignedIn {
      NativeServicePage(kind: .store, session: session, language: language, website: website)
        .tabItem { Label(title("商店", "Store"), systemImage: "bag") }
        .tag(1)
      NativeServicePage(kind: .invite, session: session, language: language, website: website)
        .tabItem { Label(title("邀请", "Invite"), systemImage: "person.2") }
        .tag(2)
      accountSheet.tabItem { Label(title("我的", "Account"), systemImage: "person.crop.circle") }.tag(3).badge(supportNotifications.unreadCount)
    }
    }
    // Keep the four root tabs below the native navigation bar on iPad too.
    // The regular-width system tab strip otherwise replaces the page title.
    .environment(\.horizontalSizeClass, .compact)
    .overlay(alignment: .bottom) {
      if let toast, session.isSignedIn {
        Text(toast).fcFont(.body).foregroundStyle(.white).fixedSize(horizontal: false, vertical: true)
          .padding(12).background(Color.black.opacity(0.85), in: RoundedRectangle(cornerRadius: 12))
          .padding(.horizontal, 20).padding(.bottom, 92).accessibilityAddTraits(.isStaticText)
      }
    }
    .task(id: toast) {
      guard toast != nil else { return }
      do { try await Task.sleep(nanoseconds: 5_000_000_000); toast = nil } catch { }
    }
    .onChange(of: language) { value in
      UserDefaults.standard.set(value, forKey: TVLanguage.preferenceKey)
      if let token = session.token, previewScenario == nil { Task { await refreshAccountData(token: token) } }
    }
    .onChange(of: session.token) { token in
      NativeRoutingRuntime.shared.clear()
      automaticLatencyRequest?.cancel(); cancelLatency()
      delays = [:]; latencyTestedAt = [:]; automaticLatencyBatchKey = nil
      if token == nil {
        selectedTab = 0; showingAccount = false; showingNodes = false
        restoreRememberedLogin()
      }
    }
    .onChange(of: selected) { _ in scheduleAutomaticLatency(after: 800_000_000) }
    .onChange(of: connected) { active in
      automaticLatencyRequest?.cancel(); cancelLatency()
      if active { scheduleAutomaticLatency(after: 2_000_000_000, force: true) }
    }
    .onChange(of: profile) { _ in
      cancelLatency(); latencyTestedAt = [:]
      delays = delays.filter { item in nodes.contains { $0.name == item.key } }
    }
    .onChange(of: busy) { active in if active { cancelLatency() } }
    .onChange(of: scenePhase) { phase in
      if phase != .active { automaticLatencyRequest?.cancel(); cancelLatency() }
    }
    .task(id: "latency|\(session.token ?? "")|\(profile.hashValue)|\(scenePhase == .active)") {
      guard previewScenario == nil, scenePhase == .active, !profile.isEmpty,
            let owner = session.loginIdentity else { return }
      let key = owner.token
      let startup = automaticLatencyBatchKey != key
      do { try await Task.sleep(nanoseconds: startup ? 1_000_000_000 : 500_000_000) } catch { return }
      guard await waitForAutomaticLatency(owner: owner) else { return }
      if beginLatency(selected, automatic: true, force: !startup) { await singleLatencyTasks[selected]?.value }
      if startup {
        do { try await Task.sleep(nanoseconds: 5_000_000_000) } catch { return }
        guard await waitForAutomaticLatency(owner: owner) else { return }
        // A manual batch already in progress also satisfies startup coverage.
        if beginLatency(automatic: true) { automaticLatencyBatchKey = key; await latencyTask?.value }
        else if !nodes.isEmpty { automaticLatencyBatchKey = key }
      }
      while !Task.isCancelled {
        do { try await Task.sleep(nanoseconds: 600_000_000_000) } catch { return }
        guard session.loginIdentity == owner, scenePhase == .active else { return }
        if connected, await waitForAutomaticLatency(owner: owner) {
          if beginLatency(selected, automatic: true) { await singleLatencyTasks[selected]?.value }
        }
      }
    }
    .sheet(isPresented: $showingAccount) { accountSheet }
#if DEBUG && targetEnvironment(simulator)
    .sheet(isPresented: Binding(get: { previewPage != nil }, set: { if !$0 { previewPage = nil } })) {
      NavigationView { NativePreviewScreen(page: previewPage ?? "", session: session, language: language) }.navigationViewStyle(.stack).dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
#endif
    .sheet(isPresented: $showingDiagnostics) { NavigationView { NativeDiagnosticPage(session: session, language: language, streaming: false).toolbar { Button(title("完成", "Done")) { showingDiagnostics = false } } }.navigationViewStyle(.stack).dynamicTypeSize(...DynamicTypeSize.xxxLarge) }
    .sheet(isPresented: $showingSupport) { NavigationView { NativeSupportPage(session: session, language: language).toolbar { ToolbarItem(placement: .cancellationAction) { Button(title("完成", "Done")) { showingSupport = false } } } }.navigationViewStyle(.stack).dynamicTypeSize(...DynamicTypeSize.xxxLarge) }
    .fullScreenCover(isPresented: Binding(get: { requiredUpdate != nil }, set: { _ in })) {
      if let update = requiredUpdate {
        VStack(spacing: 24) {
          Text(title("请更新快猫", "Update FastCat")).font(.title.bold())
          Text(update.releaseNotes).fixedSize(horizontal: false, vertical: true)
          Link(title("前往 App Store", "Open App Store"), destination: update.updateURL).buttonStyle(.borderedProminent)
          Button(title("重新检查", "Check Again")) { Task { requiredUpdate = await TVRemoteConfigManager.shared.availableTVUpdate(language: TVLanguage.resolved(from: language), platformName: "ios").flatMap { $0.force ? $0 : nil } } }
        }.padding(24).interactiveDismissDisabled()
      }
    }
    .sheet(item: $authFlow) { flow in
      NativeAuthFlow(kind: flow, language: language, initialEmail: email) { address in
        email = address
      }
    }
    .sheet(item: $selectedNotice) { notice in
      NavigationView {
        ScrollView {
          VStack(alignment: .leading, spacing: 16) {
            Text(notice.title).fcFont(.page, weight: .medium)
            NativeRichText(html: notice.content, lineHeightMultiplier: 1.6, notice: true)
              .textSelection(.enabled)
          }.padding(20).frame(maxWidth: 640).frame(maxWidth: .infinity)
        }.navigationTitle(title("公告", "Announcement")).navigationBarTitleDisplayMode(.inline)
          .navigationBarTitleDisplayMode(.inline)
          .toolbar { ToolbarItem(placement: .cancellationAction) { Button(title("完成", "Done")) { selectedNotice = nil } } }
      }.navigationViewStyle(.stack).dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
    .task(id: accepted) {
      guard accepted || previewScenario != nil else { return }
      await session.restore()
      sessionRestored = true
      if !session.isSignedIn { restoreRememberedLogin() }
      if let scenario = previewScenario {
        subscriptionStartupPending = false
        serviceReady = true
        website = URL(string: "https://fastcat.pw")
        if ProcessInfo.processInfo.environment["FASTCAT_UI_STATE"] == "config-loading" { serviceReady = false; preparingService = true; preparationStep = FCFlutterText.get("fcboardInitFetchingConfig", language: language) }
        if ProcessInfo.processInfo.environment["FASTCAT_UI_STATE"] == "config-error" { serviceReady = false; preparationError = title("配置加载失败，请检查网络后重试。", "Could not load configuration. Check your network and retry.") }
        if scenario != "login" {
          nodes = [TVProxyNode("香港 HK · 专线 1", type: "Vless"), TVProxyNode("United States · A very long server name for layout verification", type: "FCN v3"), TVProxyNode("日本 JP · Connection failed", type: "Trojan")]
          delays = [nodes[0].name: 150, nodes[1].name: 650, nodes[2].name: -1]
          selected = nodes[0].name
          profile = "UI preview"
          notices = [TVNotice(id: 1, title: title("流量重置功能优化", "Traffic cycle update"), content: title("套餐流量用完后，可提前开启下一个流量周期。开启后将扣除当前周期剩余时长，详情请查看公告。", "Start your next data cycle early when your current allowance runs out. The remaining time in this cycle will be deducted. Open this announcement for details."), createdAt: Date().timeIntervalSince1970)]
          website = URL(string: "https://fastcat.pw")
          if scenario == "connected" { status = "connected"; connectedSince = Date().addingTimeInterval(-82) }
          summary = TVSubscriptionSummary(planID: 1, planName: title("标准套餐", "Standard Plan"), uploadedBytes: 1024, downloadedBytes: 102005473280, transferLimit: 107374182400, expiredAt: Date().addingTimeInterval(86400 * 30).timeIntervalSince1970, allowNewPeriod: true, resetDay: 5)
          if scenario == "account-expired" { summary = TVSubscriptionSummary(planID: 1, planName: title("标准套餐", "Standard Plan"), uploadedBytes: 0, downloadedBytes: 1024, transferLimit: 107374182400, expiredAt: Date().addingTimeInterval(-86400).timeIntervalSince1970, resetDay: 5); selectedTab = 3 }
          if scenario == "account-no-plan" { summary = TVSubscriptionSummary(planID: nil, planName: nil, uploadedBytes: 0, downloadedBytes: 0, transferLimit: 0, expiredAt: nil); selectedTab = 3 }
          if scenario == "nodes" { showingNodes = true }
          if scenario == "account" { selectedTab = 3 }
          if scenario == "store" { selectedTab = 1 }
          if scenario == "invite" { selectedTab = 2 }
          if scenario == "home-error" { notices = []; summary = nil; accountDataError = title("无法加载套餐和公告，请稍后重试。", "Unable to load your plan and announcements. Try again.") }
          if ProcessInfo.processInfo.environment["FASTCAT_UI_STATE"] == "empty" { nodes = []; selected = "" }
          if ProcessInfo.processInfo.environment["FASTCAT_UI_STATE"] == "nodes-loading" { nodes = []; selected = ""; refreshingSubscription = true }
          if ProcessInfo.processInfo.environment["FASTCAT_UI_STATE"] == "update-failed" {
            subscriptionError = title("订阅更新失败", "Subscription update failed")
            toast = title("更新订阅失败，继续使用原订阅。", "Subscription update failed. Using your saved subscription.")
          }
#if DEBUG && targetEnvironment(simulator)
          previewPage = ProcessInfo.processInfo.environment["FASTCAT_UI_PAGE"]
#endif
          if scenario == "error" { nodes = []; selected = ""; error = title("当前没有网络连接，请检查 Wi-Fi 或蜂窝网络后重试。", "You are offline. Check Wi-Fi or cellular data and try again.") }
        }
        return
      }
      async let preparation: Void = prepareService()
      _ = await restoreVPN()
      await preparation
      let update = await TVRemoteConfigManager.shared.availableTVUpdate(language: TVLanguage.resolved(from: language), platformName: "ios")
      requiredUpdate = update?.force == true ? update : nil
    }
    .task(id: (session.token ?? "") + "|" + String(sessionRestored)) {
      guard previewScenario == nil, sessionRestored else { return }
      guard let owner = session.loginIdentity else {
        profile = ""; nodes = []; subscriptionError = nil; subscriptionStartupPending = false
        return
      }
      await NativeResponseCache.shared.bind(owner: owner.token, account: session.email ?? "")
      guard session.loginIdentity == owner, !Task.isCancelled else { return }
      subscriptionStartupPending = true
      defer { if session.loginIdentity == owner { subscriptionStartupPending = false } }
      if profileOwner != owner {
        profile = ""; nodes = []; summary = nil; notices = []; summaryVerifiedAt = nil; noticeHasSnapshot = false; noticeLoadFailed = false; noticeIndex = 0; subscriptionError = nil
      }
      if let cached = try? await GatewayClient.cachedSubscription(token: owner.token, account: session.email),
         session.loginIdentity == owner, !Task.isCancelled, profile.isEmpty {
        try? setProfile(cached)
      }
      if let saved = await NativeNoticeRepository.shared.cached(scope: noticeScope),
         session.loginIdentity == owner, !Task.isCancelled {
        notices = saved.filter(\.isVisible); noticeHasSnapshot = true; noticeIndex = 0; noticeLoadFailed = false
      }
      if let client = try? await GatewayClient.configured() {
        if let saved = await client.nativeSnapshot("/user/getSubscribe", token: owner.token),
           let data = try? JSONEncoder().encode(saved),
           let plan = try? JSONDecoder().decode(TVSubscriptionSummary.self, from: data), session.loginIdentity == owner {
          summary = plan
        }
      }
      let automaticStarted = UserDefaults.standard.bool(forKey: "native.start.autoConnect") && !connected && !profile.isEmpty
      if automaticStarted { perform { try await connect() } }
      Task {
      if let client = try? await GatewayClient.configured() {
        await withTaskGroup(of: Void.self) { group in
          for path in ["/user/plan/fetch", "/user/invite/fetch", "/user/invite/program", "/user/info", "/user/comm/config", "/user/coupon/wallet"] {
            group.addTask { let _: NativeJSON? = try? await client.nativeRead(path, token: owner.token) }
          }
        }
      }
      }
      // Cached nodes remain visible while the one subscription task refreshes.
      async let account: Void = refreshAccountData(token: owner.token)
      do {
        if !nodes.isEmpty { try await Task.sleep(nanoseconds: 1_200_000_000) }
        guard session.loginIdentity == owner, !Task.isCancelled else { return }
        try await refresh(silent: true)
      } catch {
        guard session.loginIdentity == owner, !Task.isCancelled else { return }
        subscriptionError = error.localizedDescription
        if !nodes.isEmpty { NativeActivityLog.shared.append("Background subscription refresh failed; retained cached nodes") }
      }
      await account
      guard session.loginIdentity == owner, !Task.isCancelled else { return }
      if !automaticStarted, UserDefaults.standard.bool(forKey: "native.start.autoConnect"), !connected, !profile.isEmpty {
        perform { try await connect() }
      }

    }
    .task(id: scenePhase == .active ? session.token : nil) {
      guard accepted, scenePhase == .active, session.isSignedIn else { return }
      guard previewScenario == nil else { return }
      _ = await restoreVPN()
      if connected, let graph = await request("getProxies"), let live = TVSubscriptionNodes.liveSnapshot(from: graph, mode: mode), let name = live.selectedName { selected = name; nodes = live.nodes }
      await session.maintainSession()
    }
    .task(id: "guard|\(session.token ?? "")|\(connected)|\(scenePhase == .active)") {
      guard previewScenario == nil, connected, scenePhase == .active, let owner = session.loginIdentity else { return }
      while !Task.isCancelled {
        do { try await Task.sleep(nanoseconds: 3_600_000_000_000) } catch { return }
        guard connected, session.loginIdentity == owner else { return }
        try? await verifyConnectionSubscription(owner: owner, seconds: 5, background: true)
      }
    }
    .task(id: "\(session.token ?? "")|\(notices.count)|\(connected)|\(scenePhase == .active)") {
      guard session.isSignedIn, !connected, scenePhase == .active, notices.count > 1 else { return }
      while !Task.isCancelled {
        do { try await Task.sleep(nanoseconds: 5_000_000_000) } catch { return }
        guard !notices.isEmpty else { return }
        noticeIndex = (noticeIndex + 1) % notices.count
      }
    }
    .onReceive(NotificationCenter.default.publisher(for: Notification.Name("fastcat.vpn.statusChanged"))) { _ in
      status = vpn.statusString
      if !connected { connectedSince = nil }
      else { Task { _ = await restoreVPN() } }
    }
    .onReceive(NotificationCenter.default.publisher(for: .nativeAccountChanged)) { _ in
      if let token = session.token { Task { await refreshAccountData(token: token) } }
    }
    .onReceive(NotificationCenter.default.publisher(for: GatewayClient.serviceRequestSucceeded)) { _ in serviceReachable = true }
    .onReceive(NotificationCenter.default.publisher(for: GatewayClient.serviceRequestFailed)) { _ in serviceReachable = false }
    .onReceive(supportNotifications.$openSupport) { open in
      guard open else { return }; supportNotifications.openSupport = false
      showingAccount = false; showingNodes = false; showingDiagnostics = false; selectedNotice = nil; authFlow = nil
      Task { try? await Task.sleep(nanoseconds: 350_000_000); showingSupport = true }
    }
    .tint(homeTint)
    .accentColor(homeTint)
    .environment(\.locale, TVLanguage.resolved(from: language).locale)
    .preferredColorScheme(appearance == "dark" ? .dark : appearance == "light" ? .light : nil)
  }

  private func title(_ chinese: String, _ english: String) -> String {
    tvText(chinese, english, language: language)
  }

  private var homeTint: Color { FCFlutterStyle.primary(colorScheme) }

  private var homeActions: some View {
    HStack(spacing: 10) {
      if preparingService && !session.isSignedIn { ProgressView().controlSize(.small) }
      if session.isSignedIn && (!network.available || serviceReachable == false) {
        Button { showingDiagnostics = true } label: {
          Image(systemName: network.available ? "cloud.slash" : "wifi.slash").foregroundStyle(FCStatus.warning)
        }.accessibilityLabel(title("网络诊断", "Network diagnostics"))
      }
      websiteAction
    }.font(.subheadline)
  }

  @ViewBuilder private var websiteAction: some View {
    if let website {
      Link(destination: website) {
        FCServiceActionLabel(support: false, language: language)
      }
    } else {
      FCServiceActionLabel(support: false, language: language).accessibilityHint(title("配置加载完成后可用", "Available once configuration loads"))
    }
  }

  private var preparationFeedback: some View {
    HStack(alignment: .center, spacing: 8) {
      if preparingService { ProgressView().controlSize(.small) }
      else { Image(systemName: "exclamationmark.circle").foregroundStyle(FCStatus.warning) }
      Text(preparationError ?? (preparationStep.isEmpty ? title("正在准备服务…", "Preparing services…") : preparationStep))
        .fcFont(.caption).fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, alignment: .leading)
      if preparationError != nil {
        Button(title("重试", "Retry")) { Task { await prepareService(force: true) } }.frame(minHeight: 44)
      }
    }.padding(.horizontal, 12).padding(.vertical, 8).background(preparationError == nil ? Color.secondary.opacity(0.12) : FCStatus.error.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
  }

  private func prepareService(force: Bool = false) async {
    guard !preparingService else { return }
    preparingService = true; preparationError = nil
    preparationStep = FCFlutterText.get("fcboardInitFetchingConfig", language: language)
    defer { preparingService = false }
    if previewScenario != nil { serviceReady = true; return }
    for attempt in 0...2 {
      do {
        preparationStep = FCFlutterText.get("fcboardInitFetchingConfig", language: language)
        let config = try await TVRemoteConfigManager.shared.startupConfiguration(forceRefresh: force || attempt > 0)
        try Task.checkCancellation()
        applyWebsite(config)
        preparationStep = FCFlutterText.get("fcboardInitConnecting", language: language)
        _ = try await GatewayClient.configured(verifyGateway: true)
        try Task.checkCancellation()
        serviceReady = true
        return
      } catch {
        guard !Task.isCancelled else { return }
        if attempt < 2 {
          preparationStep = FCFlutterText.get("fcboardInitPreparing", language: language)
          do { try await Task.sleep(nanoseconds: 2_000_000_000) } catch { return }
        } else {
          serviceReady = false; preparationError = error.localizedDescription
        }
      }
    }
  }

  private func applyWebsite(_ config: [String: Any]?) {
    let app = config?["app"] as? [String: Any]
    let contact = config?["contact"] as? [String: Any]
    let candidate = app?["website"] as? String ?? contact?["website"] as? String ?? (contact?["website"] as? [String])?.first
    if let candidate, let url = URL(string: candidate), ["https", "http"].contains(url.scheme?.lowercased() ?? ""), url.host != nil, url.user == nil, url.password == nil { website = url }
  }

  private func homeDashboard(minimumHeight: CGFloat, buttonCenterY: CGFloat) -> some View {
    let compact = minimumHeight < 600
    let cardHeight = informationCardHeight * (compact ? 144.0 / 172.0 : 1)
    let buttonRadius: CGFloat = compact ? 72 : 76
    return VStack(spacing: 0) {
      homeInformation(compact: compact)
      Spacer(minLength: 16)
        .frame(height: max(16, buttonCenterY - cardHeight - buttonRadius))
      homeConnection(compact: compact)
      Spacer(minLength: 16)
      homeNode
      Spacer(minLength: 16)
    }.frame(minHeight: max(0, minimumHeight + 80)).tint(homeTint)
  }

  @ViewBuilder private func homeInformation(compact: Bool) -> some View {
    let cardHeight = informationCardHeight * (compact ? 144.0 / 172.0 : 1)
    if connected, let summary {
      ZStack(alignment: .topTrailing) {
        NativeAccountPlanSummary(summary: summary, language: language, homeCard: true).frame(maxWidth: .infinity, alignment: .leading)
        if summary.showNewPeriodAction {
          NavigationLink { NativeNextPeriodPage(session: session, language: language) } label: {
            FCFlutterIcon(name: "restart_alt", size: 22).frame(width: 44, height: 44)
          }.accessibilityLabel(title("开启下一周期", "Start next cycle"))
        }
      }.frame(height: cardHeight - 24, alignment: .top).homeCard(vertical: 12)
    } else if !notices.isEmpty {
      let notice = notices[noticeIndex % notices.count]
      Button { selectedNotice = notice } label: {
        VStack(alignment: .leading, spacing: 10) {
          HStack(alignment: .center, spacing: 8) {
            FCFlutterIcon(name: "campaign_outlined", size: 15, color: homeTint)
              .frame(width: 24, height: 24).background(homeTint.opacity(0.12), in: Circle()).accessibilityHidden(true)
            Text(notice.title).fcFont(.body, weight: .bold)
              .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
              .fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, alignment: .leading)
            if let date = notice.createdAt, !dynamicTypeSize.isAccessibilitySize {
              Text(NativePlanTiming.dateText(date))
                .fcFont(.caption, weight: .semibold).foregroundColor(.secondary).fixedSize()
            }
          }
          Text(NativeRichTextParser.parse(notice.content).map(\.text).joined())
            .fcFont(.caption).foregroundColor(.secondary).lineSpacing(5.4).lineLimit(3)
            .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)

        }.frame(maxWidth: .infinity, alignment: .leading).frame(height: cardHeight - 24, alignment: .center).foregroundColor(.primary).homeCard(vertical: 12)
      }.buttonStyle(.plain).accessibilityHint(title("打开公告全文", "Opens the full announcement"))
    } else if !noticeHasSnapshot && (loadingAccountData || subscriptionStartupPending) {
      ProgressView(title("正在加载…", "Loading…")).frame(maxWidth: .infinity, minHeight: cardHeight - 24).homeCard(vertical: 12)
    } else {
      VStack(alignment: .leading, spacing: 12) {
        Label(title("公告", "Announcements"), systemImage: "megaphone")
          .fcFont(.body, weight: .medium)
        Text(noticeLoadFailed ? title("公告加载失败，请重试。", "Could not load announcements. Try again.") : title("暂无最新公告", "No recent announcements"))
          .fcFont(.body).foregroundStyle(.secondary)
        if noticeLoadFailed {
          Button(title("重试", "Retry")) {
            Task { if let token = session.token { await refreshAccountData(token: token, forceNotices: true) } }
          }
        }
      }.frame(maxWidth: .infinity, minHeight: cardHeight - 24, alignment: .topLeading).homeCard(vertical: 12)
    }
  }

  private func homeConnection(compact: Bool) -> some View {
    VStack(spacing: 5) {
      Button {
        perform {
          let wasConnected = connected
          if wasConnected { try await disconnect() } else { try await connect() }
          guard vpn.statusString == (wasConnected ? "disconnected" : "connected") else { return }
          if wasConnected { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
          else { UINotificationFeedbackGenerator().notificationOccurred(.success) }
        }
      } label: {
        ZStack {
          Circle().fill(connected ? homeTint.opacity(0.09) : .clear)
          Circle().fill(connected ? homeTint.opacity(0.13) : .clear).padding(8)
          Circle().fill(connected ? homeTint : colorScheme == .dark ? Color(white: 0.23) : Color(red: 0.94, green: 0.96, blue: 0.98)).padding(19)
            .shadow(
              color: connected
                ? homeTint.opacity(colorScheme == .dark ? 0.36 : 0.30)
                : .black.opacity(colorScheme == .dark ? 0.30 : 0.10),
              radius: connected ? 18 : 12,
              y: 4
            )
          VStack(spacing: 4) {
            if busy { ProgressView().tint(connected ? FCFlutterStyle.onPrimary(colorScheme) : homeTint) }
            else { FCFlutterIcon(name: "power_settings_new", size: 152 * 0.34 * 0.75, color: connected ? FCFlutterStyle.onPrimary(colorScheme) : colorScheme == .dark ? homeTint : Color(red: 0.27, green: 0.35, blue: 0.39)) }
            if !dynamicTypeSize.isAccessibilitySize, connected, let connectedSince {
              TimelineView(.periodic(from: .now, by: 1)) { context in
                Text(NativeConnectionClock.format(context.date.timeIntervalSince(connectedSince))).monospacedDigit().font(.system(size: 10.64))
              }
            } else if !dynamicTypeSize.isAccessibilitySize {
              Text(connected ? title("点击断开", "Disconnect") : title("点击连接", "Connect")).font(.system(size: 10.64))
            }
          }.foregroundColor(connected ? FCFlutterStyle.onPrimary(colorScheme) : colorScheme == .dark ? homeTint : Color(red: 0.27, green: 0.35, blue: 0.39))
        }.frame(width: compact ? 144 : 152, height: compact ? 144 : 152)
      }.buttonStyle(.plain)
        .disabled(busy || settingsRuntime.applying || (!connected && (selected.isEmpty || profile.isEmpty)))
        .accessibilityLabel(title(connected ? "断开 VPN" : "连接 VPN", connected ? "Disconnect VPN" : "Connect VPN"))
        .accessibilityValue(connectionText)
      Text(connectionText).fcFont(.body, weight: .bold).foregroundColor(connected ? FCStatus.success : .primary).frame(minHeight: compact ? 32 : 40)
      NativeTallModePicker(titles: [FCFlutterText.get("rule", language: language), FCFlutterText.get("global", language: language)], values: ["rule", "global"], selection: Binding(
        get: { mode },
        set: { next in
          guard next != mode else { return }
          perform { try await changeMode(next) }
        }
      ), enabled: !busy && !settingsRuntime.applying)
        .frame(height: 40)
        .disabled(busy || settingsRuntime.applying)
        .padding(.top, compact ? 8 : 15)
        .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? .infinity : 260)
    }.frame(maxWidth: .infinity)
  }

  private var loadingNodeCard: Bool { (refreshingSubscription && (!silentSubscriptionRefresh || nodes.isEmpty)) || (subscriptionStartupPending && nodes.isEmpty) }

  private var homeNode: some View {
    Group {
      if !nodes.isEmpty {
        Button { showingNodes = true } label: { nodeCardRow.padding(.vertical, 8).padding(.horizontal, 16).frame(maxWidth: .infinity).contentShape(Rectangle()) }
          .buttonStyle(.plain).fcCard(padding: 0)
      } else {
        nodeCardRow.homeCard(vertical: 8)
      }
    }
  }

  private var nodeCardRow: some View {
    HStack(spacing: 12) {
      Group {
        HStack(spacing: 12) {
          FCFlutterIcon(name: "language", size: 24, color: homeTint)
            .frame(width: 44, height: 44).background(homeTint.opacity(0.09), in: Circle())
          VStack(alignment: .leading, spacing: 4) {
            Text(FCFlutterText.get("fcboardNodeSelection", language: language)).fcFont(.caption).foregroundStyle(.secondary)
            Text(nodes.isEmpty ? loadingNodeCard ? title("正在加载节点…", "Loading servers…") : subscriptionError != nil ? title("节点加载失败", "Could not load servers") : title("暂无可用节点", "No servers available") : selected.isEmpty ? title("选择节点", "Choose a server") : selected)
              .fcFont(.body, weight: .semibold).foregroundStyle(homeTint).fixedSize(horizontal: false, vertical: true)
          }.frame(maxWidth: .infinity, alignment: .leading)
          if !nodes.isEmpty { NativeLatencyIndicator(delay: delays[selected], language: language, showUntestedIcon: true) }
        }
      }
      if loadingNodeCard { ProgressView().accessibilityLabel(title("正在更新订阅", "Updating subscription")) }
      else if nodes.isEmpty {
        Button(title("重试", "Retry")) { retrySubscription() }.fcFont(.body).frame(minWidth: 44, minHeight: 44)
          .accessibilityHint(subscriptionError ?? title("重新获取订阅节点", "Refresh the subscription servers"))
      } else {
        FCFlutterIcon(name: "chevron_right", size: 24, color: .secondary).frame(width: 28, height: 44)
      }
    }.frame(maxWidth: .infinity).contentShape(Rectangle())
  }

  private func retrySubscription() {
    guard !refreshingSubscription, previewScenario == nil else { return }
    Task {
      do { try await refresh() }
      catch {
        guard !Task.isCancelled else { return }
        subscriptionError = error.localizedDescription
        toast = nodes.isEmpty ? error.localizedDescription : title("更新订阅失败，继续使用原订阅。", "Subscription update failed. Using your saved subscription.")
      }
    }
  }

  private var connectionText: String {
    if let connectionStage { return connectionStage }
    switch status {
    case "connected": return title("已连接", "Connected")
    case "connecting": return title("正在连接…", "Connecting…")
    case "recovering": return title("正在恢复连接…", "Reconnecting…")
    case "disconnecting": return title("正在断开…", "Disconnecting…")
    default: return title("未连接", "Disconnected")
    }
  }

  private var filteredNodes: [TVProxyNode] {
    let query = nodeSearch.trimmingCharacters(in: .whitespacesAndNewlines)
    return query.isEmpty ? nodes : nodes.filter { $0.name.localizedCaseInsensitiveContains(query) }
  }

  private var nodePage: some View {
    VStack(spacing: 0) {
      HStack(spacing: 8) {
        Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
        TextField(title("搜索节点", "Search nodes"), text: $nodeSearch)
          .textInputAutocapitalization(.never)
          .autocorrectionDisabled()
          .accessibilityLabel(title("搜索节点", "Search nodes"))
        if !nodeSearch.isEmpty {
          Button { nodeSearch = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary) }
            .accessibilityLabel(title("清除搜索", "Clear search"))
        }
      }
      .padding(.horizontal, 12)
      .frame(height: 44)
      .background(Color.secondary.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
      .padding(.horizontal, 16)
      .padding(.top, 12)
      .padding(.bottom, 12)
      FCFlutterPage {
        HStack(spacing: 16) {
          if !dynamicTypeSize.isAccessibilitySize {
          FCFlutterIcon(name: "hub_outlined", size: 22).frame(width: 42, height: 42)
            .background(Color.accentColor.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
          }
          VStack(alignment: .leading, spacing: 6) {
            Text(title("当前", "Current ") + FCFlutterText.get("fcboardProxyMode", language: language) + title("：", ": ") + FCFlutterText.get(mode == "global" ? "global" : "rule", language: language)).fcFont(.body, weight: .medium)
            Text(FCFlutterText.get(mode == "global" ? "fcboardProxyModeGlobalDescription" : "fcboardProxyModeRuleDescription", language: language)).fcFont(.body).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
          }
        }.fcCard()
        if nodes.isEmpty { Text(title("暂无可用节点，请更新订阅", "No servers available. Refresh your subscription.")) }
        else if filteredNodes.isEmpty { Text(title("没有匹配的节点", "No matching nodes")) }
        LazyVGrid(columns: dynamicTypeSize.isAccessibilitySize ? [GridItem(.flexible())] : [GridItem(.adaptive(minimum: 320), spacing: 8)], spacing: 8) {
        ForEach(filteredNodes) { node in
          VStack(spacing: 0) {
          Button {
            if node.name == selected { showingNodes = false; return }
            if previewScenario != nil { selected = node.name; showingNodes = false; return }
            perform {
              if connected { try await selectLive(node.name) }
              selected = node.name
              showingNodes = false
            }
          } label: {
            HStack(spacing: 9) {
              FCFlutterIcon(name: selected == node.name ? "check_circle" : "circle_outlined", size: 21, color: selected == node.name ? .accentColor : .secondary)
              Text(NativeNodeCountry.flag(node.name)).font(.system(size: 20)).accessibilityHidden(true)
              VStack(alignment: .leading, spacing: 4) {
                Text(node.name).fcFont(.body, weight: selected == node.name ? .semibold : .regular).foregroundColor(.primary).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, alignment: .leading)
                if dynamicTypeSize.isAccessibilitySize { VStack(alignment: .leading, spacing: 6) { nodeTags(node) } }
                else { HStack(spacing: 6) { nodeTags(node) } }
              }
              Spacer(minLength: 8)
              if !dynamicTypeSize.isAccessibilitySize { Color.clear.frame(width: 64, height: 42) }
            }.frame(minHeight: 48).padding(.horizontal, 14).padding(.vertical, 6)
          }.disabled(busy || settingsRuntime.applying)
            .accessibilityLabel(node.name)
            .accessibilityAddTraits(selected == node.name ? .isSelected : [])
            .accessibilityValue((selected == node.name ? title("已选中", "Selected") : title("未选中", "Not selected")) + (delays[node.name].map { ", " + ($0 > 0 ? "\($0) ms" : title("超时", "Timed out")) } ?? ""))
            .accessibilityAction(named: Text(title("测试延迟", "Test latency"))) { beginLatency(node.name) }
            if dynamicTypeSize.isAccessibilitySize { nodeLatencyButton(node).frame(maxWidth: .infinity, alignment: .trailing).padding(.horizontal, 14).padding(.bottom, 6) }
          }.fcCard(padding: 0, radius: 16)
            .overlay { RoundedRectangle(cornerRadius: 16).stroke(selected == node.name ? Color.accentColor : .clear, lineWidth: 1.5) }
            .overlay(alignment: .trailing) { if !dynamicTypeSize.isAccessibilitySize { nodeLatencyButton(node).padding(.trailing, 10) } }
            .accessibilityAction(named: Text(title("测试延迟", "Test latency"))) { beginLatency(node.name) }
        }
        }
      }
      .refreshable { await NativeResponseCache.shared.invalidate(); if !busy && !connected { do { try await refresh() } catch { self.error = error.localizedDescription } } }
      .safeAreaInset(edge: .bottom) {
        if busy { ProgressView(title("正在处理…", "Working…")).padding().frame(maxWidth: .infinity).background(.regularMaterial) }
        else if let error { Text(error).foregroundColor(FCStatus.error).padding().frame(maxWidth: .infinity).background(.regularMaterial) }
      }
    }
    .navigationTitle(FCFlutterText.get("fcboardNodeSelection", language: language))
    .navigationBarTitleDisplayMode(.inline)
    .toolbar {
      ToolbarItemGroup(placement: .navigationBarTrailing) {
        Button {
          Task {
            do { try await refresh() }
            catch { self.error = error.localizedDescription }
          }
        } label: {
          if refreshingSubscription { ProgressView() }
          else { Image(systemName: "arrow.clockwise") }
        }
        .disabled(refreshingSubscription || busy || settingsRuntime.applying)
        .accessibilityLabel(title("更新节点", "Refresh nodes"))
        Button {
          if testingLatency { cancelBatchLatency() } else { beginLatency() }
        } label: {
          Image(systemName: testingLatency ? "stop.circle" : "speedometer")
        }
        .disabled(busy || settingsRuntime.applying || nodes.isEmpty)
        .accessibilityLabel(title(testingLatency ? "停止测速" : "全部测速", testingLatency ? "Stop testing" : "Test all"))
      }
    }
    .onAppear {
      if previewScenario != nil, ProcessInfo.processInfo.environment["FASTCAT_UI_STATE"] == "latency-testing", nodes.count > 1 {
        testingNodes = [nodes[1].name]
      }
    }
    .onDisappear { if !latencyAutomatic { cancelLatency() }; nodeSearch = "" }
  }

  private func nodeLatencyButton(_ node: TVProxyNode) -> some View {
    Button { beginLatency(node.name) } label: {
      nodeLatencyValue(node).frame(width: 64, height: 42, alignment: .center)
    }.disabled(busy || settingsRuntime.applying || testingNodes.contains(node.name))
      .accessibilityLabel(title("测试节点延迟：", "Test latency: ") + node.name)
      .accessibilityValue(delays[node.name].map { $0 > 0 ? "\($0) ms" : title("超时", "Timed out") } ?? title("未测速", "Not tested"))
  }
  @ViewBuilder private func nodeLatencyValue(_ node: TVProxyNode) -> some View {
    if testingNodes.contains(node.name) { ProgressView() }
    else { NativeLatencyIndicator(delay: delays[node.name], language: language) }
  }

  private var accountSheet: some View {
    Group {
      if #available(iOS 16.0, *) {
        NavigationStack { accountContent }
      } else {
        NavigationView { accountContent }.navigationViewStyle(.stack).dynamicTypeSize(...DynamicTypeSize.xxxLarge)
      }
    }
  }

  @ViewBuilder private func nodeTags(_ node: TVProxyNode) -> some View {
    Text(node.type.isEmpty ? "—" : node.type).fcFont(.caption).foregroundColor(.secondary).padding(.horizontal, 8).padding(.vertical, 3).background(Color.secondary.opacity(0.1), in: RoundedRectangle(cornerRadius: 6))
    if selected == node.name { Text(FCFlutterText.get("fcboardCurrentNode", language: language)).fcFont(.caption).foregroundStyle(Color.accentColor).fixedSize(horizontal: false, vertical: true).padding(.horizontal, 8).padding(.vertical, 3).background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 6)) }
  }

  private var accountContent: some View {
    NativeAccountHomeView(
      email: session.email, summary: summary, language: language, groupURL: groupURL,
      unreadCount: supportNotifications.unreadCount, presented: showingAccount,
      close: { showingAccount = false },
      managePlan: { showingAccount = false; selectedTab = 1 },
      refresh: { if let token = session.token { await refreshAccountData(token: token) } },
      destination: accountDestination
    )
    .alert(title("退出登录？", "Sign Out?"), isPresented: $confirmLogout) {
      Button(title("取消", "Cancel"), role: .cancel) {}
      Button(title("退出登录", "Sign Out"), role: .destructive) {
        perform {
          try await disconnect()
          session.signOut(); summary = nil; showingAccount = false
        }
      }
    } message: { Text(title("当前 VPN 连接将断开。", "Your current VPN connection will disconnect.")) }
  }

  @ViewBuilder private func accountDestination(_ route: NativeAccountDestination) -> some View {
    Group {
    switch route {
    case .overview: NativeAccountOverview(session: session, language: language, onSignOut: {
      perform {
        try await disconnect()
        session.signOut(); summary = nil; showingAccount = false
      }
    })
    case .orders: NativeServicePage(kind: .orders, session: session, language: language, website: website)
    case .devices: NativeServicePage(kind: .devices, session: session, language: language, website: website)
    case .traffic: NativeTrafficPage(session: session, language: language)
    case .wallet: NativeWalletPage(session: session, language: language)
    case .giftCard: NativeGiftCardPage(session: session, language: language)
    case .tickets: NativeRecordsPage(session: session, language: language, kind: .tickets)
    case .guide: NativeGuidePage(session: session, language: language)
    case .support: NativeSupportPage(session: session, language: language)
    case .tools: NativeToolsPage(session: session, language: language)
    case .preferences: accountPreferences
    case .about: NativeAboutPage(language: language)
    case .nextCycle: NativeNextPeriodPage(session: session, language: language)
    }
    }.navigationBarHidden(false)
  }

  private var accountPreferences: some View {
    FCFlutterForm {
      NativeChoicePicker(title: title("语言", "Language"), selection: $language, options: [("system", title("跟随系统", "System")), ("zh-CN", "简体中文"), ("en", "English")])
      NativeChoicePicker(title: title("外观", "Appearance"), selection: $appearance, options: [("system", title("跟随系统", "System")), ("light", title("浅色", "Light")), ("dark", title("深色", "Dark"))])
      Link(title("隐私政策", "Privacy Policy"), destination: legalURL("FastCatPrivacyPolicyURL", fallback: "privacy"))
      Link(title("服务条款", "Terms of Service"), destination: legalURL("FastCatTermsOfServiceURL", fallback: "terms"))
      if let website { Link(title("官网与帮助", "Website and Help"), destination: website) }
      Button(title("退出登录", "Sign Out"), role: .destructive) { confirmLogout = true }.disabled(busy)
    }.navigationTitle(title("语言与外观", "Language & Appearance")).navigationBarTitleDisplayMode(.inline)
      .navigationBarHidden(false)
  }

  private func legalURL(_ field: String, fallback: String) -> URL {
    let configured = Bundle.main.object(forInfoDictionaryKey: field) as? String
    if let configured, let url = URL(string: configured), url.scheme == "https", url.host != nil {
      return url
    }
    return URL(string: "https://www.fastcat6.com/\(fallback)")!
  }

  private func perform(_ work: @escaping @MainActor () async throws -> Void) {
    guard previewScenario == nil else { return }
    guard !busy, !settingsRuntime.applying else { return }
    busy = true
    error = nil
    Task {
      defer { busy = false; status = vpn.statusString }
      do { try await work() }
      catch {
        if let network = error as? URLError, network.code == .notConnectedToInternet {
          self.error = title("当前没有网络连接，请检查 Wi-Fi 或蜂窝网络后重试。", "You are offline. Check Wi-Fi or cellular data and try again.")
        } else { self.error = error.localizedDescription }
        if session.isSignedIn { toast = self.error }
      }
    }
  }

  private func restoreRememberedLogin() {
    guard previewScenario == nil else { return }
    let fields = NativeRememberedLogin.restore(enabled: rememberPassword, email: email,
      savedEmail: rememberPassword ? KeychainStore.read(key: "remembered-login") : nil,
      savedPassword: rememberPassword ? KeychainStore.read(key: "remembered-password") : nil)
    email = fields.email; password = fields.password
  }

  private func signIn() async throws {
    let address = email.trimmingCharacters(in: .whitespacesAndNewlines)
    let secret = password
    let remember = rememberPassword
    guard serviceReady, NativeAuthRules.validEmail(address), !secret.isEmpty else { throw NativeFailure(message: title("请输入有效邮箱和密码", "Enter a valid email and password")) }
    let client = try await GatewayClient.configured(verifyGateway: true)
    let credentials = try await client.login(email: address, password: secret)
    guard let token = credentials.authData ?? credentials.token, !token.isEmpty else {
      throw GatewayClient.GatewayError.invalidResponse
    }
    session.signIn(token: token, email: credentials.email ?? address)
    if remember {
      KeychainStore.write(address, key: "remembered-login")
      KeychainStore.write(secret, key: "remembered-password")
    } else {
      KeychainStore.delete(key: "remembered-login"); KeychainStore.delete(key: "remembered-password")
    }
    password = ""
  }

  private func refresh(silent: Bool = false) async throws {
    guard let owner = session.loginIdentity, !refreshingSubscription || subscriptionRefreshOwner != owner else { return }
    let id = UUID(); subscriptionRefreshID = id; subscriptionRefreshOwner = owner
    refreshingSubscription = true; silentSubscriptionRefresh = silent; subscriptionError = nil
    defer { if subscriptionRefreshID == id { refreshingSubscription = false; subscriptionRefreshOwner = nil } }
    do {
      let client = try await GatewayClient.configured()
      let configuration = try await client.downloadSubscription(token: owner.token, account: session.email)
      guard session.loginIdentity == owner, !Task.isCancelled else { return }
      if configuration != profile { try setProfile(configuration) }
    } catch {
      if !session.handleSessionRejection(error, owner: owner) { throw error }
    }
  }

  private func refreshAccountData(token: String, forceNotices: Bool = false) async {
    guard session.token == token else { return }
    let generation = UUID(); accountDataGeneration = generation
    loadingAccountData = true; accountDataError = nil
    defer { if accountDataGeneration == generation { loadingAccountData = false } }
    guard let client = try? await GatewayClient.configured() else {
      noticeLoadFailed = true
      accountDataError = title("无法加载套餐和公告，请稍后重试。", "Unable to load your plan and announcements. Try again."); return
    }
    async let plan: TVSubscriptionSummary? = try? client.nativeRead("/user/getSubscribe", token: token)
    let scope = noticeScope
    async let news = try? NativeNoticeRepository.shared.fetch(client: client, token: token, scope: scope, force: forceNotices)
    async let configuration = try? TVRemoteConfigManager.shared.remoteConfig()
    let (value, articles, config) = await (plan, news, configuration)
    guard session.token == token, accountDataGeneration == generation, !Task.isCancelled else { return }
    if let value { summary = value; summaryVerifiedAt = Date() }
    noticeLoadFailed = articles == nil
    if let articles {
      noticeHasSnapshot = true
      let visible = articles.filter(\.isVisible)
      if notices.map({ "\($0.id)|\($0.title)|\($0.content)|\($0.createdAt ?? 0)" }) != visible.map({ "\($0.id)|\($0.title)|\($0.content)|\($0.createdAt ?? 0)" }) {
        notices = visible; noticeIndex = 0
      }
    }
    if value == nil && articles == nil { accountDataError = title("无法加载套餐和公告，请稍后重试。", "Unable to load your plan and announcements. Try again.") }
    if let billing: NativeJSON = try? await client.nativeRead("/user/comm/config", token: token), session.token == token {
      UserDefaults.standard.set(billing["currency_symbol"].text, forKey: "native.currency.symbol")
      let contact = config?["contact"] as? [String: Any]
      let raw = contact?["telegram_group"] as? String ?? billing["telegram_discuss_link"].text
      if let url = URL(string: raw), ["https", "http", "tg"].contains(url.scheme ?? ""), url.user == nil, url.password == nil { groupURL = url }
    }
    applyWebsite(config)
    let update = await TVRemoteConfigManager.shared.availableTVUpdate(language: TVLanguage.resolved(from: language), platformName: "ios")
    guard session.token == token else { return }; requiredUpdate = update?.force == true ? update : nil
  }

  private func setProfile(_ configuration: String) throws {
    let available = TVSubscriptionNodes.parse(from: configuration)
    guard !available.isEmpty else {
      throw NativeFailure(message: title("订阅中没有可选节点", "No selectable nodes in the subscription"))
    }
    profile = configuration
    profileOwner = session.loginIdentity
    nodes = available
    if !available.contains(where: { $0.name == selected }) { selected = available[0].name }
  }

  private func restoreVPN() async -> Bool {
    let snapshot: [String: Any]? = await withCheckedContinuation { next in
      vpn.restoreState { next.resume(returning: $0) }
    }
    status = vpn.statusString
    if connected, let milliseconds = snapshot?["connectedAt"] as? Double, milliseconds > 0 {
      connectedSince = Date(timeIntervalSince1970: milliseconds / 1000)
    } else { connectedSince = nil }
    return snapshot != nil
  }

  private func connect() async throws {
    guard !profile.isEmpty, !selected.isEmpty, let owner = session.loginIdentity else { return }
    defer { connectionStage = nil }
    let fast = summary.map {
      NativeConnectionSubscriptionPolicy.canReuse(age: summaryVerifiedAt.map { Date().timeIntervalSince($0) }, now: Date().timeIntervalSince1970,
        limit: $0.transferLimit, used: $0.usedBytes, expiry: $0.expiredAt, reset: $0.nextResetAt)
    } ?? false
    if !fast { try await verifyConnectionSubscription(owner: owner, seconds: serviceReachable == false ? 5 : 8) }
    guard session.loginIdentity == owner, !Task.isCancelled else { throw CancellationError() }
    try validateConnectionSubscription()
    connectionStage = title("正在准备 VPN…", "Preparing VPN…")
    let runtimeProfile = try TVBuildConfiguration.load().runtimeConfiguration(profile)
    do {
      let failure: String? = await withCheckedContinuation { next in
        vpn.ensureTunnelRunning(config: runtimeProfile) { next.resume(returning: $0) }
      }
      if let failure { throw NativeFailure(message: failure) }
      guard session.loginIdentity == owner else { throw CancellationError() }
      connectionStage = title("正在应用网络设置…", "Applying network settings…")
      try await applyRuntimeOptions(runtimeProfile)
      let modeReply = await request("updateConfig", data: "{\"mode\":\"\(mode)\"}")
      guard IOSVPNIPC.isAcknowledged(modeReply) else { throw NativeFailure(message: title("内核未确认代理模式", "The core did not confirm proxy mode")) }
      try await selectLive(selected)
      guard session.loginIdentity == owner else { throw CancellationError() }
      connectionStage = title("正在启用连接…", "Activating VPN…")
      let activation: String? = await withCheckedContinuation { next in
        vpn.activatePreparedTunnel { next.resume(returning: $0) }
      }
      if let activation { throw NativeFailure(message: activation) }
      NativeActivityLog.shared.append("VPN connected")
      if fast { Task { try? await verifyConnectionSubscription(owner: owner, seconds: 5, background: true) } }
    } catch {
      try? await disconnect()
      throw error
    }
  }

  private func validateConnectionSubscription() throws {
    if let summary {
      if let expiry = summary.expiredAt, expiry <= Date().timeIntervalSince1970 { throw NativeFailure(message: title("套餐已过期，请先续费。", "Your plan has expired. Renew before connecting.")) }
      if summary.transferLimit > 0 && summary.usedBytes >= summary.transferLimit { throw NativeFailure(message: title(summary.allowNewPeriod ? "套餐流量已用完，请续费或尝试开启下一周期。" : "套餐流量已用完，请续费套餐。", summary.allowNewPeriod ? "Your data is used up. Renew your plan or try starting the next cycle." : "Your data is used up. Renew your plan.")) }
    }
  }

  private func verifyConnectionSubscription(owner: SessionStore.LoginIdentity, seconds: UInt64, background: Bool = false) async throws {
    if !background { connectionStage = title("正在检查套餐…", "Checking subscription…") }
    do {
      let value = try await withThrowingTaskGroup(of: TVSubscriptionSummary.self) { group in
        group.addTask {
          let client = try await GatewayClient.configured()
          return try await client.fetchSubscriptionSummary(token: owner.token)
        }
        group.addTask {
          try await Task.sleep(nanoseconds: seconds * 1_000_000_000)
          throw URLError(.timedOut)
        }
        defer { group.cancelAll() }
        return try await group.next()!
      }
      guard session.loginIdentity == owner, !Task.isCancelled else { return }
      summary = value; summaryVerifiedAt = Date()
      if background, connected {
        do { try validateConnectionSubscription() }
        catch { try? await disconnect(); toast = error.localizedDescription }
      }
    } catch {
      guard session.loginIdentity == owner else { return }
      if session.handleSessionRejection(error, owner: owner) { throw error }
      if error is CancellationError || Task.isCancelled { throw CancellationError() }
      if !background { connectionStage = title("使用缓存套餐信息", "Using cached subscription") }
      NativeActivityLog.shared.append("Subscription verification unavailable; retained cached entitlement")
    }
  }

  private func disconnect() async throws {
    connectionStage = title("正在断开…", "Disconnecting…")
    defer { connectionStage = nil }
    let stopped = await withCheckedContinuation { next in
      vpn.disconnect { next.resume(returning: $0) }
    }
    if !stopped { throw NativeFailure(message: title("VPN 尚未断开", "VPN has not disconnected")) }
    NativeActivityLog.shared.append("VPN disconnected")
    if notices.isEmpty, let token = session.token {
      Task { await refreshAccountData(token: token) }
    }
  }

  private func applyRuntimeOptions(_ runtimeProfile: String) async throws {
    guard let owner = session.loginIdentity else { throw CancellationError() }
    NativeRoutingEntry.migrateLegacy(account: session.email ?? "")
    let routing = NativeRoutingEntry.load(account: session.email ?? "")
    let needsPatch = NativeDNSSettings.load().enabled || UserDefaults.standard.data(forKey: NativeDNSSettings.storageKey) != nil || !routing.isEmpty
    guard let reply = await request("getConfigContent", data: runtimeProfile), let bytes = reply.data(using: .utf8), let parsed = try JSONSerialization.jsonObject(with: bytes) as? [String: Any] else {
      NativeRoutingRuntime.shared.clear()
      if needsPatch { throw NativeFailure(message: title("网络设置解析失败", "Could not parse network settings")) }
      return
    }
    let proxyGroup = TVSubscriptionNodes.preferredGroupName(from: runtimeProfile, mode: "rule") ?? selected
    guard session.loginIdentity == owner else { throw CancellationError() }
    guard !routing.contains(where: { $0.useProxy }) || proxyGroup.rangeOfCharacter(from: CharacterSet(charactersIn: ",\r\n")) == nil else {
      throw NativeFailure(message: title("当前代理组名称不能用于分流规则。", "The current proxy group name cannot be used in routing rules."))
    }
    NativeRoutingRuntime.shared.capture(parsed, token: owner.token, proxyGroup: proxyGroup)
    guard needsPatch else { return }
    let payload: [String: Any] = ["config": NativeRuntimeOptions.patch(parsed, selected: proxyGroup, routing: routing), "deadlineUnixMs": Int64(Date().addingTimeInterval(30).timeIntervalSince1970 * 1000)]
    let encoded = try JSONSerialization.data(withJSONObject: payload)
    let response = await request("_updateConfig", data: String(decoding: encoded, as: UTF8.self))
    guard IOSVPNIPC.isAcknowledged(response) else { throw NativeFailure(message: title("网络设置应用失败", "Could not apply network settings")) }
  }

  private func selectLive(_ node: String) async throws {
    _ = try await TVProxyRouting.select(
      mode: mode, node: node,
      read: { await request("getProxies") },
      change: { group, proxy in
        guard let bytes = try? JSONSerialization.data(withJSONObject: ["group-name": group, "proxy-name": proxy]),
              let value = String(data: bytes, encoding: .utf8) else { return "Invalid node" }
        let reply = await request("changeProxy", data: value)
        return IOSVPNIPC.isAcknowledged(reply) ? nil : "Node not acknowledged"
      }
    )
  }

  private func changeMode(_ next: String) async throws {
    guard next != mode else { return }
    if connected {
      let snapshot = try await TVProxyRouting.changeMode(from: mode, to: next,
        read: { await request("getProxies") },
        change: { group, proxy in
          guard let bytes = try? JSONSerialization.data(withJSONObject: ["group-name": group, "proxy-name": proxy]), let value = String(data: bytes, encoding: .utf8) else { return "Invalid node" }
          return IOSVPNIPC.isAcknowledged(await request("changeProxy", data: value)) ? nil : "Node not acknowledged"
        },
        setMode: { value in IOSVPNIPC.isAcknowledged(await request("updateConfig", data: "{\"mode\":\"\(value)\"}")) ? nil : "Mode not acknowledged" })
      if let name = snapshot.selectedName { selected = name }
    }
    mode = next
    NativeActivityLog.shared.append("Proxy mode changed")
  }

  private func automaticLatencyReady(owner: SessionStore.LoginIdentity) async -> Bool {
    guard !Task.isCancelled, session.loginIdentity == owner, scenePhase == .active,
          !busy, !settingsRuntime.applying, !profile.isEmpty, !nodes.isEmpty,
          vpn.statusString == status else { return false }
    if connected {
      guard let graph = await request("getProxies"),
            let snapshot = TVSubscriptionNodes.liveSnapshot(from: graph, mode: mode), !snapshot.nodes.isEmpty else { return false }
    } else if status != "disconnected" && status != "idle" { return false }
    return !Task.isCancelled && session.loginIdentity == owner && scenePhase == .active && !busy && !settingsRuntime.applying
  }

  private func waitForAutomaticLatency(owner: SessionStore.LoginIdentity) async -> Bool {
    while !Task.isCancelled, session.loginIdentity == owner, scenePhase == .active {
      for _ in 0..<4 {
        if await automaticLatencyReady(owner: owner) { return true }
        do { try await Task.sleep(nanoseconds: 500_000_000) } catch { return false }
      }
      do { try await Task.sleep(nanoseconds: 15_000_000_000) } catch { return false }
    }
    return false
  }

  private func scheduleAutomaticLatency(after delay: UInt64, force: Bool = false) {
    automaticLatencyRequest?.cancel()
    guard previewScenario == nil, scenePhase == .active, let owner = session.loginIdentity else { return }
    automaticLatencyRequest = Task {
      do { try await Task.sleep(nanoseconds: delay) } catch { return }
      guard await waitForAutomaticLatency(owner: owner) else { return }
      _ = beginLatency(selected, automatic: true, force: force)
    }
  }

  private func cancelBatchLatency() {
    latencyGeneration = UUID(); latencyTask?.cancel(); latencyTask = nil; latencyAutomatic = false
    testingNodes.subtract(batchLatencyNames); batchLatencyNames = []
    testingLatency = false
  }
  private func cancelLatency() {
    cancelBatchLatency()
    for task in singleLatencyTasks.values { task.cancel() }
    singleLatencyTasks = [:]; singleLatencyIDs = [:]; testingNodes = []
  }
  @discardableResult private func beginLatency(_ only: String? = nil, automatic: Bool = false, force: Bool = false) -> Bool {
    guard !busy, !settingsRuntime.applying else { return false }
    if let only { return beginSingleLatency(only, automatic: automatic, force: force) }
    guard latencyTask == nil else { return false }
    let names = nodes.map(\.name).filter { !testingNodes.contains($0) }.filter {
      !automatic || NativeAutomaticLatencyPolicy.shouldTest(last: latencyTestedAt[$0], force: force)
    }
    guard !names.isEmpty, !automatic || scenePhase == .active else { return false }
    let generation = UUID(); latencyGeneration = generation
    let owner = session.loginIdentity
    testingLatency = true; batchLatencyNames = Set(names); testingNodes.formUnion(names); latencyAutomatic = automatic
    if !automatic { error = nil }
    if automatic { NativeActivityLog.shared.append("Auto latency started: batch, count=\(names.count)") }
    latencyTask = Task {
      defer {
        if latencyGeneration == generation {
          testingNodes.subtract(batchLatencyNames); batchLatencyNames = []
          testingLatency = false; latencyTask = nil; latencyAutomatic = false
        }
      }
      let isPreview = previewScenario != nil
      let useTunnel = connected
      let source = profile
      var probeConfig = ""
      if !useTunnel && !isPreview {
        do { probeConfig = try TVBuildConfiguration.load().runtimeConfiguration(source) }
        catch { if !automatic { self.error = error.localizedDescription }; return }
      }
      for start in stride(from: 0, to: names.count, by: 4) {
        guard !Task.isCancelled, latencyGeneration == generation, session.loginIdentity == owner else { return }
        let config = probeConfig
        await withTaskGroup(of: (String, Int?).self) { group in
          for name in names[start..<min(start + 4, names.count)] {
            group.addTask {
              guard !Task.isCancelled else { return (name, nil) }
              if isPreview { try? await Task.sleep(nanoseconds: 250_000_000); return (name, 80 + name.utf8.count * 3) }
              if useTunnel {
                let payload: [String: Any] = ["proxy-name": name, "test-url": "https://www.gstatic.com/generate_204", "timeout": 5000]
                guard let data = try? JSONSerialization.data(withJSONObject: payload) else { return (name, nil) }
                let reply = await NativeCoreIPC.invoke("asyncTestDelay", data: String(decoding: data, as: UTF8.self))
                let result = reply?.data(using: .utf8).flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
                return (name, result?["value"] as? Int)
              }
              return (name, await NativeLatencyProbe.shared.test(config: config, node: name, url: "https://www.gstatic.com/generate_204"))
            }
          }
          for await (name, value) in group {
            guard !Task.isCancelled, latencyGeneration == generation, session.loginIdentity == owner else { continue }
            if !automatic || value != nil {
              delays[name] = value ?? -1; latencyTestedAt[name] = Date()
            }
            testingNodes.remove(name)
          }
        }
      }
      if automatic, latencyGeneration == generation, session.loginIdentity == owner, !Task.isCancelled {
        NativeActivityLog.shared.append("Auto latency completed: count=\(names.count)")
      }
    }
    return true
  }

  @discardableResult private func beginSingleLatency(_ name: String, automatic: Bool, force: Bool) -> Bool {
    guard nodes.contains(where: { $0.name == name }), !testingNodes.contains(name),
          !automatic || (scenePhase == .active && NativeAutomaticLatencyPolicy.shouldTest(last: latencyTestedAt[name], force: force)) else { return false }
    let id = UUID(), owner = session.loginIdentity
    singleLatencyIDs[name] = id
    testingNodes.insert(name)
    if !automatic { error = nil }
    if automatic { NativeActivityLog.shared.append("Auto latency started: current") }
    singleLatencyTasks[name] = Task {
      defer {
        if singleLatencyIDs[name] == id {
          testingNodes.remove(name); singleLatencyIDs.removeValue(forKey: name)
          singleLatencyTasks.removeValue(forKey: name)
        }
      }
      let isPreview = previewScenario != nil
      let useTunnel = connected
      var probeConfig = ""
      if !useTunnel && !isPreview {
        do { probeConfig = try TVBuildConfiguration.load().runtimeConfiguration(profile) }
        catch { if !automatic { self.error = error.localizedDescription }; return }
      }
      let value: Int?
      if isPreview {
        try? await Task.sleep(nanoseconds: 250_000_000)
        value = 80 + name.utf8.count * 3
      } else if useTunnel {
        let payload: [String: Any] = ["proxy-name": name, "test-url": "https://www.gstatic.com/generate_204", "timeout": 5000]
        guard let data = try? JSONSerialization.data(withJSONObject: payload) else { return }
        let reply = await NativeCoreIPC.invoke("asyncTestDelay", data: String(decoding: data, as: UTF8.self))
        let result = reply?.data(using: .utf8).flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
        value = result?["value"] as? Int
      } else {
        value = await NativeLatencyProbe.shared.test(config: probeConfig, node: name, url: "https://www.gstatic.com/generate_204")
      }
      guard !Task.isCancelled, singleLatencyIDs[name] == id, session.loginIdentity == owner else { return }
      if !automatic || value != nil { delays[name] = value ?? -1; latencyTestedAt[name] = Date() }
      if automatic { NativeActivityLog.shared.append("Auto latency completed: current") }
    }
    return true
  }

  private func request(_ method: String, data: String? = nil) async -> String? {
    await NativeCoreIPC.invoke(method, data: data)
  }
}

struct NativeFailure: LocalizedError {
  let message: String
  var errorDescription: String? { message }
}

#if DEBUG && targetEnvironment(simulator)
private struct NativePreviewScreen: View {
  let page: String
  @ObservedObject var session: SessionStore
  let language: String
  @ViewBuilder var body: some View {
    switch page {
    case "account": NativeAccountOverview(session: session, language: language)
    case "register": NativeAuthFlow(kind: .register, language: language, initialEmail: "preview@example.com", completed: { _ in })
    case "reset": NativeAuthFlow(kind: .resetPassword, language: language, initialEmail: "preview@example.com", completed: { _ in })
    case "wallet": NativeWalletPage(session: session, language: language)
    case "password": NativeAccountActionPage(session: session, language: language, action: .password)
    case "email": NativeAccountActionPage(session: session, language: language, action: .email)
    case "gift": NativeGiftCardPage(session: session, language: language)
    case "transfer": NativeAccountActionPage(session: session, language: language, action: .transfer)
    case "deposit": NativeAccountActionPage(session: session, language: language, action: .recharge)
    case "delete": NativeAccountActionPage(session: session, language: language, action: .deleteAccount)
    case "new-ticket": NativeAccountActionPage(session: session, language: language, action: .newTicket)
    case "coupons": NativeRecordsPage(session: session, language: language, kind: .coupons)
    case "balance": NativeRecordsPage(session: session, language: language, kind: .balance)
    case "invite-users": NativeRecordsPage(session: session, language: language, kind: .inviteUsers)
    case "commissions": NativeRecordsPage(session: session, language: language, kind: .commissions)
    case "about": NativeAboutPage(language: language)
    case "support": NativeSupportPage(session: session, language: language)
    case "traffic": NativeTrafficPage(session: session, language: language)
    case "tickets": NativeRecordsPage(session: session, language: language, kind: .tickets)
    case "ticket": NativeTicketPage(session: session, language: language, ticketID: "1")
    case "withdraw": NativeWithdrawalPage(session: session, language: language)
    case "tools": NativeToolsPage(session: session, language: language)
    case "startup": NativeNetworkSettingsPage(session: session, language: language, section: "startup")
    case "dns": NativeDNSSettingsPage(session: session, language: language)
    case "routing": NativeRoutingPage(session: session, language: language)
    case "diagnostics": NativeDiagnosticPage(session: session, language: language, streaming: false)
    case "streaming": NativeDiagnosticPage(session: session, language: language, streaming: true)
    case "guide": NativeGuidePage(session: session, language: language)
    case "article": NativeGuidePage(session: session, language: language, articleID: "1")
    case "purchase": NativePurchasePage(session: session, language: language, plan: (try? NativePreviewData.decode("/user/plan/fetch") as NativeJSON)?.rows.first ?? .null)
    case "order": NativePurchasePage(session: session, language: language, tradeNumber: "202612041234567890123456789")
    case "orders": NativeServicePage(kind: .orders, session: session, language: language, website: nil)
    case "devices": NativeServicePage(kind: .devices, session: session, language: language, website: nil)
    case "cycle": NativeNextPeriodPage(session: session, language: language)
    case "qr": NativeQRApprovalPage(session: session, language: language)
    default: Text("Layout preview")
    }
  }
}
#endif

private enum NativeAuthFlowKind: String, Identifiable {
  case register, resetPassword
  var id: String { rawValue }
}

private enum NativeServiceKind {
  case store, invite, orders, devices
  var path: String {
    switch self {
    case .store: return "/user/plan/fetch"
    case .invite: return "/user/invite/fetch"
    case .orders: return "/user/order/fetch?paginate=1&page=1&pageSize=10"
    case .devices: return "/user/devices"
    }
  }
}

enum NativeJSON: Decodable, Sendable {
  case object([String: NativeJSON]), array([NativeJSON]), string(String), number(Double), boolean(Bool), null
  init(from decoder: Decoder) throws {
    let value = try decoder.singleValueContainer()
    if value.decodeNil() { self = .null }
    else if let object = try? value.decode([String: NativeJSON].self) { self = .object(object) }
    else if let array = try? value.decode([NativeJSON].self) { self = .array(array) }
    else if let text = try? value.decode(String.self) { self = .string(text) }
    else if let bool = try? value.decode(Bool.self) { self = .boolean(bool) }
    else { self = .number(try value.decode(Double.self)) }
  }
  subscript(_ key: String) -> NativeJSON { if case .object(let values) = self { return values[key] ?? .null }; return .null }
  var rows: [NativeJSON] {
    if case .array(let values) = self { return values }
    for key in ["data", "items", "list", "orders", "devices"] {
      if case .array(let values) = self[key] { return values }
    }
    return []
  }
  var text: String {
    switch self {
    case .string(let value): return value
    case .number(let value): return value.rounded() == value ? String(format: "%.0f", value) : String(value)
    default: return ""
    }
  }
  var number: Double? {
    switch self { case .number(let value): return value; case .string(let value): return Double(value); default: return nil }
  }
}

extension NativeJSON {
  var isNull: Bool { if case .null = self { return true }; return false }
  var flag: Bool { if case .boolean(let value) = self { return value }; return number == 1 }
  var groupedRows: [(String, [NativeJSON])] {
    if case .object(let groups) = self { return groups.keys.sorted().map { ($0, groups[$0]?.rows ?? []) } }
    return [("", rows)]
  }
}

struct NativePurchasePage: View {
  @Environment(\.dynamicTypeSize) private var purchaseTypeSize
  @Environment(\.colorScheme) private var purchaseColorScheme
  @ObservedObject var session: SessionStore
  let language: String
  var plan: NativeJSON = .null
  var tradeNumber = ""
  @Environment(\.openURL) private var openURL
  @Environment(\.scenePhase) private var scenePhase
  @State private var period = "month_price"
  @State private var coupon = ""
  @State private var couponID = "auto"
  @State private var promotion = "auto"
  @State private var quote: NativeJSON = .null
  @State private var quoting = false
  @State private var quoteGeneration = UUID()
  @State private var currencySymbol = "¥"
  @State private var trade = ""
  @State private var order: NativeJSON = .null
  @State private var resolvedOrderPlan: NativeJSON = .null
  @State private var methods: [NativeJSON] = []
  @State private var method = ""
  @State private var busy = false
  @State private var error: String?
  @State private var confirm = false
  @State private var cancel = false
  private let periods = ["month_price", "quarter_price", "half_year_price", "year_price", "two_year_price", "three_year_price", "onetime_price"]
  private func t(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }
  private func periodTitle(_ key: String) -> String {
    NativeOrderText.periodKey(key).map { FCFlutterText.get($0, language: language) } ?? key
  }
  private func purchaseAmount(_ cents: Double) -> String {
    NativeMoney.symbol(currencySymbol) + " " + NativeMoney.format(cents, currency: "")
  }
  var body: some View {
    FCFlutterForm {
      if trade.isEmpty {
        planSummaryCard
        periodCards
        createOrderCard
      } else {
        if order.isNull {
          if error == nil || busy {
            ProgressView(t("正在读取订单…", "Loading order…")).frame(maxWidth: .infinity, minHeight: 100)
          } else {
            Button(t("重试", "Retry")) { Task { await perform("refresh") } }.buttonStyle(FCFlutterPrimaryButtonStyle())
          }
        } else {
          NativeOrderDetailContent(order: order, plan: !order["plan"].isNull ? order["plan"] : !resolvedOrderPlan.isNull ? resolvedOrderPlan : plan,
            trade: trade, methods: methods, method: $method, language: language, currency: currencySymbol, busy: busy,
            refresh: { Task { await perform("refresh") } }, pay: { confirm = true }, cancel: { cancel = true })
        }
      }
      if busy { ProgressView() }
      if let error { Text(error).foregroundColor(FCStatus.error).fixedSize(horizontal: false, vertical: true) }
    }.navigationTitle(trade.isEmpty && tradeNumber.isEmpty ? t("购买套餐", "Purchase Plan") : t("订单详情", "Order details")).navigationBarTitleDisplayMode(.inline)
      .task { trade = tradeNumber; period = periods.first(where: { plan[$0].number != nil }) ?? "month_price"; if !trade.isEmpty { await perform("refresh") } }
      .task(id: session.token) {
        guard let owner = session.loginIdentity,
              let client = try? await GatewayClient.configured(),
              let config: NativeJSON = try? await client.nativeRead("/guest/comm/config", token: owner.token),
              session.loginIdentity == owner, !Task.isCancelled else { return }
        let symbol = config["currency_symbol"].text
        let code = config["currency"].text
        currencySymbol = !symbol.isEmpty ? symbol : !code.isEmpty ? code : "¥"
      }
      .task(id: period + couponID + promotion) { if tradeNumber.isEmpty { await previewOrder() } }
      .refreshable { guard !busy, !trade.isEmpty else { return }; await perform("refresh") }
      .onChange(of: scenePhase) { value in if value == .active && !trade.isEmpty { Task { await perform("refresh") } } }
      .alert(trade.isEmpty ? t("确认创建订单？", "Create Order?") : t("确认支付？", "Continue to Payment?"), isPresented: $confirm) {
        Button(t("取消", "Cancel"), role: .cancel) {}
        Button(t("确认", "Confirm")) { Task { await perform(trade.isEmpty ? "create" : "pay") } }
      } message: { Text(trade.isEmpty ? plan["name"].text + " · " + periodTitle(period) : t("支付页面将在系统浏览器打开，完成后请返回刷新结果。", "Payment opens in your browser. Return here to refresh the result.")) }
      .alert(t("取消该订单？", "Cancel This Order?"), isPresented: $cancel) {
        Button(t("返回", "Back"), role: .cancel) {}
        Button(t("取消订单", "Cancel Order"), role: .destructive) { Task { await perform("cancel") } }
      }
  }
  private var planSummaryCard: some View {
    HStack(spacing: 12) {
      FCFlutterIcon(name: "workspace_premium", size: 28).padding(10)
        .background(Color.accentColor.opacity(purchaseColorScheme == .dark ? 0.32 : 0.18), in: RoundedRectangle(cornerRadius: 10))
      VStack(alignment: .leading, spacing: 8) {
        Text(plan["name"].text).fcFont(.input, weight: .bold).fixedSize(horizontal: false, vertical: true)
        Label((plan["transfer_enable"].number ?? 0) == 0 ? FCFlutterText.get("fcboardUnlimited", language: language) : "\(Int(plan["transfer_enable"].number ?? 0)) GB", systemImage: "arrow.down.to.line.cloud")
          .fcFont(.caption)
      }.frame(maxWidth: .infinity, alignment: .leading)
    }.foregroundStyle(Color.accentColor).fcCard()
  }

  private var periodCards: some View {
    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: purchaseTypeSize.isAccessibilitySize ? 1 : 2), spacing: 12) {
      ForEach(periods.filter { plan[$0].number != nil }, id: \.self) { option in
        Button {
          period = option; couponID = "auto"; promotion = "auto"
        } label: {
          VStack(spacing: 4) {
            Text(periodTitle(option)).fcFont(.body, weight: .medium)
            Text(purchaseAmount(plan[option].number ?? 0)).fcFont(.input, weight: .bold)
          }.fixedSize(horizontal: false, vertical: true).padding(.horizontal, 10).padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 64)
            .foregroundStyle(period == option ? Color.accentColor : .primary)
            .background(period == option ? Color.accentColor.opacity(0.12) : Color.clear, in: RoundedRectangle(cornerRadius: FCFlutterStyle.radius))
            .fcCard(padding: 0)
            .overlay {
              if period == option {
                RoundedRectangle(cornerRadius: FCFlutterStyle.radius).strokeBorder(Color.accentColor, lineWidth: 2)
              }
            }
            .contentShape(RoundedRectangle(cornerRadius: FCFlutterStyle.radius))
        }.buttonStyle(.plain).accessibilityAddTraits(period == option ? .isSelected : []).disabled(busy)
      }
    }
  }

  private var createOrderCard: some View {
    FCFlutterSection {
      NativeChoicePicker(title: t("优惠券", "Coupon"), selection: $couponID, options: couponOptions)
      if quote["promotion_exclusive"].flag { NativeChoicePicker(title: t("优惠方式", "Promotion"), selection: $promotion, options: promotionOptions) }
      if quoting { ProgressView(t("计算价格…", "Calculating…")) }
      if let original = quote["original_amount"].number {
        NativeAmountRow(title: quoteTitle("original_amount"), value: purchaseAmount(original)).fcFont(.body)
      }
      ForEach(["activity_discount", "surplus_amount", "coupon_discount", "member_discount", "refund_amount", "balance_amount"], id: \.self) { key in
        let value = quote[key].number ?? (key == "member_discount" ? quote["vip_discount"].number : nil)
        if let value, value > 0 {
          let refund = key == "refund_amount"
          NativeAmountRow(title: quoteTitle(key), value: (refund ? "+" : "−") + purchaseAmount(value))
            .fcFont(.body).foregroundStyle(refund ? FCFlutterStyle.orderStatus(1, scheme: purchaseColorScheme) : FCStatus.success)
        }
      }
      if let payable = quote["payable_amount"].number {
        Divider()
        NativeAmountRow(title: quoteTitle("payable_amount"), value: purchaseAmount(payable))
          .fcFont(.body, weight: .bold).foregroundStyle(Color.accentColor)
      }
      Text(t("最终金额以订单为准，创建后可在订单记录继续支付。", "Your order shows the final amount. You can resume payment from Orders.")).fcFont(.caption).foregroundColor(.secondary)
      Button(t("创建订单", "Create Order")) { confirm = true }.buttonStyle(FCFlutterPrimaryButtonStyle()).disabled(quoting || quote["payable_amount"].number == nil)
    }.disabled(busy)
  }

  @MainActor private func perform(_ action: String) async {
    guard !busy, let owner = session.loginIdentity else { return }
    busy = true; error = nil; defer { busy = false }
    do {
      let client = try await GatewayClient.configured()
      guard session.loginIdentity == owner, !Task.isCancelled else { return }
      if action == "create" {
        guard let id = plan["id"].number else { return }
        let value: NativeJSON = try await client.nativeWrite("/user/order/save", body: orderRequest(id: Int(id)), token: owner.token)
        guard session.loginIdentity == owner else { return }
        guard !value.text.isEmpty else { throw NSError(domain: "FastCat", code: 1, userInfo: [NSLocalizedDescriptionKey: t("未收到订单号，请检查订单记录。", "No order number received. Check Orders.")]) }; trade = value.text
      } else if action == "cancel" {
        try await client.nativeMutation("/user/order/cancel", body: ["trade_no": trade], token: owner.token)
      } else if action == "pay" {
        let value: NativeCheckoutResponse = try await client.nativeCheckout(body: ["trade_no": trade, "method": method], token: owner.token)
        guard session.loginIdentity == owner else { return }
        if !value.completed {
          guard [0, 1].contains(value.type), let target = value.redirect, let url = NativeBusinessRules.paymentURL(target) else { throw NSError(domain: "FastCat", code: 2, userInfo: [NSLocalizedDescriptionKey: t("当前支付方式无法在 iOS 中打开，请选择其他方式。", "This payment method cannot be opened on iOS. Choose another method.")]) }
          openURL(url) { accepted in if !accepted { error = t("无法打开支付页面", "Unable to open payment page") } }
        }
      }
      guard session.loginIdentity == owner, !trade.isEmpty else { return }
      var query = URLComponents(); query.queryItems = [URLQueryItem(name: "trade_no", value: trade)]
      let detail: NativeJSON = try await client.nativeRead("/user/order/detail?" + (query.percentEncodedQuery ?? ""), token: owner.token)
      guard session.loginIdentity == owner else { return }
      let previousStatus = order["status"].number
      order = detail
      if detail["period"].text != "deposit", detail["plan"].isNull,
         let plans: NativeJSON = try? await client.nativeRead("/user/plan/fetch", token: owner.token), session.loginIdentity == owner {
        resolvedOrderPlan = plans.rows.first(where: { $0["id"].text == detail["plan_id"].text }) ?? .null
      }
      if action == "create" || action == "cancel" || (previousStatus != nil && previousStatus != detail["status"].number) {
        NotificationCenter.default.post(name: .nativeAccountChanged, object: nil)
      }
      if detail["status"].number == 0 {
        let available: NativeJSON = try await client.nativeRead("/user/order/getPaymentMethod", token: owner.token)
        guard session.loginIdentity == owner else { return }; methods = available.rows
        if !methods.contains(where: { $0["id"].text == method }) { method = methods.first?["id"].text ?? "" }
      }
    } catch {
      guard session.loginIdentity == owner else { return }
      if !session.handleSessionRejection(error, owner: owner) { self.error = error.localizedDescription + (action == "create" ? t("\n请先检查订单记录，避免重复下单。", "\nCheck Orders before creating another order.") : "") }
    }
  }
  private func orderRequest(id: Int) -> [String: NativeJSON] {
    var body: [String: NativeJSON] = ["plan_id": .number(Double(id)), "period": .string(period), "disable_auto_coupon": .boolean(couponID == "none"), "promotion_mode": .string(promotion)]
    if let selected = Int(couponID) { body["user_coupon_id"] = .number(Double(selected)) }
    return body
  }
  private var periodOptions: [(id: String, title: String)] { periods.filter { plan[$0].number != nil }.map { (id: $0, title: periodTitle($0) + " · " + purchaseAmount(plan[$0].number ?? 0)) } }
  private var couponOptions: [(id: String, title: String)] {
    [(id: "auto", title: t("系统自动选择最优优惠券", "Best coupon selected automatically")), (id: "none", title: t("不使用优惠券", "Do not use a coupon"))] + quote["available_coupons"].rows.map { entry in
      let template = entry["template"]
      let english = template["name_en"].text
      let isEnglish = TVLanguage.resolved(from: language).locale.languageCode == "en"
      return (id: entry["id"].text, title: isEnglish && !english.isEmpty ? english : template["name"].text)
    }
  }
  private var promotionOptions: [(id: String, title: String)] {
    let allowed = Set(quote["promotion_options"].rows.map { $0["type"].text })
    return [("auto", t("自动选择", "Automatic")), ("flash_sale", t("活动优惠", "Sale")), ("coupon", t("优惠券", "Coupon")), ("standard", t("标准价格", "Standard Price"))].filter { $0.0 == "auto" || allowed.contains($0.0) }
  }
  private func quoteTitle(_ key: String) -> String {
    switch key {
    case "original_amount": return t("套餐原价", "Original price")
    case "activity_discount": return t("限时优惠", "Flash sale")
    case "coupon_discount": return t("优惠券优惠", "Coupon Discount")
    case "member_discount": return t("会员优惠", "Member Discount")
    case "surplus_amount": return t("旧套餐抵扣", "Previous plan credit")
    case "balance_amount": return t("余额抵扣", "Balance Applied")
    case "refund_amount": return t("退回余额", "Balance refund")
    default: return t("还需支付", "Amount due")
    }
  }
  @MainActor private func previewOrder() async {
    guard let owner = session.loginIdentity, let id = plan["id"].number else { return }
    let generation = UUID(); quoteGeneration = generation; quoting = true; quote = .null; error = nil
    defer { if quoteGeneration == generation { quoting = false } }
    do {
      let client = try await GatewayClient.configured()
      let value: NativeJSON = try await client.nativeWrite("/user/order/preview", body: orderRequest(id: Int(id)), token: owner.token)
      guard session.loginIdentity == owner, quoteGeneration == generation, !Task.isCancelled else { return }; quote = value
    } catch {
      guard session.loginIdentity == owner, quoteGeneration == generation, !Task.isCancelled else { return }
      if !session.handleSessionRejection(error, owner: owner) { self.error = error.localizedDescription }
    }
  }
}

private struct NativeWithdrawalPage: View {
  @ObservedObject var session: SessionStore
  let language: String
  @State private var methods: [String] = []
  @State private var method = ""
  @State private var account = ""
  @State private var amount = ""
  @State private var currency = ""
  @State private var balance: Double?
  @State private var enabled = false
  @State private var busy = false
  @State private var error: String?
  @State private var sent = false
  private func t(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }
  private var cents: Int? { NativeMoney.cents(amount) }
  private var valid: Bool {
    guard let cents, let balance else { return false }
    return Double(cents) <= balance && enabled && methods.contains(method) && !account.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
  }
  var body: some View {
    FCFlutterForm(maxWidth: 480) {
      FCFlutterSection {
        VStack(spacing: 16) {
          if busy { ProgressView().frame(height: 48) }
          else { FCFlutterIcon(name: sent ? "check_circle" : "account_balance_wallet", size: 48, color: sent ? FCStatus.success : .accentColor) }
          Text(sent ? t("提现申请已提交", "Withdrawal request submitted") : t("可提现金额：", "Available commission: ") + (balance.map { currency + String(format: "%.2f", $0 / 100) } ?? "—"))
            .fcFont(.heading, weight: .bold).multilineTextAlignment(.center)
        }.frame(maxWidth: .infinity)
        if sent {
          Text(t("请在工单记录中查看处理进度。", "Check your tickets for progress.")).foregroundStyle(.secondary)
          NavigationLink { NativeRecordsPage(session: session, language: language, kind: .tickets) } label: {
            Label(FCFlutterText.get("ticketRecords", language: language), systemImage: "ticket")
          }.buttonStyle(FCFlutterPrimaryButtonStyle())
        } else {
          NativeInputRow(title: t("提现金额", "Amount") + (currency.isEmpty ? "" : " (\(currency))"), value: $amount, keyboard: .decimalPad)
          NativeChoicePicker(title: FCFlutterText.get("withdrawMethod", language: language), selection: $method, options: methods.map { (id: $0, title: $0) }).disabled(methods.isEmpty || !enabled)
          NativeInputRow(title: FCFlutterText.get("withdrawAccount", language: language), value: $account)
          if let cents, let balance, Double(cents) > balance { Text(t("提现金额不能超过可提现余额。", "The amount exceeds your available commission.")).fcFont(.caption).foregroundStyle(FCStatus.error) }
          Button(t("申请提现", "Request withdrawal")) { Task { await run(submit: true) } }
            .buttonStyle(FCFlutterPrimaryButtonStyle(busy: busy)).disabled(busy || !valid)
          if (!enabled || methods.isEmpty) && !busy && error == nil { Text(methods.isEmpty ? t("暂无可用提现方式", "No withdrawal methods available") : t("暂未开放提现", "Withdrawals are currently unavailable")).foregroundStyle(.secondary) }
        }
      }.disabled(busy)
      if let error {
        FCFlutterSection {
          Text(error).foregroundStyle(FCStatus.error).fixedSize(horizontal: false, vertical: true)
          Button(t("重新加载", "Reload")) { Task { await run(submit: false) } }.disabled(busy)
          NavigationLink(FCFlutterText.get("ticketRecords", language: language)) { NativeRecordsPage(session: session, language: language, kind: .tickets) }
        }
      }
    }.navigationTitle(FCFlutterText.get("withdrawCommission", language: language)).navigationBarTitleDisplayMode(.inline)
      .task(id: session.token) { amount = ""; account = ""; balance = nil; enabled = false; sent = false; await run(submit: false) }
  }
  @MainActor private func run(submit: Bool) async {
    guard !busy, let owner = session.loginIdentity else { return }
    busy = true; error = nil; defer { busy = false }
    do {
      let client = try await GatewayClient.configured()
      guard session.loginIdentity == owner, !Task.isCancelled else { return }
      if submit {
        guard valid, let cents else { return }
        struct Request: Encodable { let withdraw_amount: Int; let withdraw_method: String; let withdraw_account: String }
        try await client.nativeMutation("/user/ticket/withdraw", body: Request(withdraw_amount: cents, withdraw_method: method, withdraw_account: account.trimmingCharacters(in: .whitespacesAndNewlines)), token: owner.token)
        guard session.loginIdentity == owner else { return }; sent = true
        NotificationCenter.default.post(name: .nativeAccountChanged, object: nil)
      } else {
        async let billing: NativeJSON = client.nativeRead("/user/comm/config", token: owner.token)
        async let user: NativeJSON = client.nativeRead("/user/info", token: owner.token)
        let (config, wallet) = try await (billing, user)
        guard session.loginIdentity == owner, !Task.isCancelled else { return }
        enabled = config["withdraw_close"].number == 0 || config["withdraw_close"].text == "false" || { if case .boolean(false) = config["withdraw_close"] { return true }; return false }()
        methods = config["withdraw_methods"].rows.map(\.text).filter { !$0.isEmpty }
        if !methods.contains(method) { method = methods.first ?? "" }
        currency = config["currency_symbol"].text; balance = wallet["commission_balance"].number
      }
    } catch {
      guard session.loginIdentity == owner else { return }
      if !session.handleSessionRejection(error, owner: owner) {
        self.error = error.localizedDescription + (submit ? t("\n如结果不明确，请先检查工单，避免重复申请。", "\nIf the result is uncertain, check your tickets before submitting again.") : "")
      }
    }
  }
}

private struct NativeSupportPage: View {
  @ObservedObject var session: SessionStore
  let language: String
  @Environment(\.scenePhase) private var scenePhase
  @State private var base: URL?
  @State private var appKey = ""
  @State private var conversation = ""
  @State private var supportToken = ""
  @State private var messages: [NativeJSON] = []
  @State private var draft = ""
  @State private var clientID = UUID().uuidString
  @State private var pendingText: String?
  @State private var importing = false
  @State private var attachmentData: Data?
  @State private var attachmentName = ""
  @State private var attachmentID = UUID().uuidString
  @State private var previewFile: URL?
  @State private var guestEmail = ""
  @State private var readSequence = 0
  @State private var chatVisible = true
  @State private var resetConversation = false
  @ObservedObject private var notifications = NativeSupportNotifications.shared
  @State private var busy = false
  @State private var error: String?
  private func t(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }
  private var storageKey: String {
    "support." + SHA256.hash(data: Data(((base?.absoluteString ?? "") + appKey + (session.email ?? "guest")).utf8)).map { String(format: "%02x", $0) }.joined()
  }
  var body: some View {
    VStack(spacing: 0) {
      ScrollViewReader { proxy in
        ScrollView {
          LazyVStack(alignment: .leading, spacing: 16) {
            ForEach(Array(messages.enumerated()), id: \.offset) { index, message in
              VStack(alignment: .leading, spacing: 6) {
                Text(message["role"].text == "visitor" ? t("我", "You") : t("客服", "Support")).fcFont(.caption).foregroundColor(.secondary)
                Text(message["body"].text).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
                if !message["attachment"]["id"].text.isEmpty {
                  Button(message["attachment"]["filename"].text.isEmpty ? t("查看附件", "View Attachment") : message["attachment"]["filename"].text) { Task { await download(message["attachment"]) } }.disabled(busy)
                }
              }.padding(16).frame(maxWidth: .infinity, alignment: .leading).background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16)).id(index)
            }
          }.padding()
        }.onChange(of: messages.count) { count in if count > 0 { proxy.scrollTo(count - 1, anchor: .bottom) } }
      }
      if let error {
        Text(error).fcFont(.caption).foregroundStyle(FCStatus.error).padding(.horizontal).fixedSize(horizontal: false, vertical: true)
        Button(t("重试", "Retry")) { Task { await work("refresh") } }.frame(minHeight: 44).disabled(busy)
      }
      if let notice = notifications.notice { Text(notice).fcFont(.caption).foregroundColor(.secondary).padding(.horizontal) }
      if busy { ProgressView().padding(8) }
      if attachmentData != nil {
        HStack {
          Text(attachmentName).lineLimit(2)
          Button(t("发送附件", "Send Attachment")) { Task { await upload() } }.disabled(busy)
          Button(t("取消", "Cancel")) { attachmentData = nil; attachmentID = UUID().uuidString }.disabled(busy)
        }.padding()
      }
      if conversation.isEmpty {
        if !session.isSignedIn { TextField(t("联系邮箱", "Contact Email"), text: $guestEmail).keyboardType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled().textFieldStyle(.roundedBorder).padding(.horizontal) }
        Button(t("开始咨询", "Start Chat")) { Task { await work("start") } }.buttonStyle(.borderedProminent).padding().disabled(busy || (!session.isSignedIn && !guestEmail.contains("@")))
      } else {
        HStack(alignment: .bottom) {
          TextField(t("输入消息", "Message"), text: $draft).textFieldStyle(.roundedBorder).disabled(pendingText != nil)
          Button(pendingText == nil ? t("发送", "Send") : t("重试", "Retry")) { Task { await work("send") } }.frame(minWidth: 44, minHeight: 44).disabled(busy || (pendingText == nil && draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty))
        }.padding()
      }
    }.navigationTitle(t("在线客服", "Customer Support")).navigationBarTitleDisplayMode(.inline)
      .toolbar {
        Button { importing = true } label: { Image(systemName: "paperclip") }.accessibilityLabel(t("添加附件", "Attach File")).disabled(busy || conversation.isEmpty)
        if let base, !conversation.isEmpty { NavigationLink { NativeSupportAssistancePage(session: session, language: language, base: base, appKey: appKey, conversation: conversation, supportToken: supportToken) } label: { Image(systemName: "stethoscope") }.accessibilityLabel(t("诊断协助", "Diagnostic Assistance")) }
        Menu {
          if session.isSignedIn {
            NavigationLink(t("我的工单", "My tickets")) { NativeRecordsPage(session: session, language: language, kind: .tickets) }
          }
          Button(t("刷新", "Refresh")) { Task { await work("refresh") } }.disabled(busy || conversation.isEmpty)
          Button(t("人工客服", "Human Support")) { Task { await work("handoff") } }.disabled(busy || conversation.isEmpty)
          Button(t("开启客服通知", "Enable Support Notifications")) { Task { await notifications.enable(); await registerPush() } }.disabled(conversation.isEmpty)
          Button(t("重新建立客服会话", "Reset Support Session")) { resetConversation = true }.disabled(busy || conversation.isEmpty)
        } label: { Image(systemName: "ellipsis.circle") }.accessibilityLabel(t("客服操作", "Support Actions"))
      }
      .alert(t("重新建立客服会话？", "Reset Support Session?"), isPresented: $resetConversation) {
        Button(t("取消", "Cancel"), role: .cancel) {}
        Button(t("重新建立", "Reset")) { Task { await resetSupport() } }
      } message: { Text(t("将清除本机的客服会话授权，之后可重新开始咨询。不会退出快猫账号。", "This clears the local support-session authorization so you can start again. Your FastCat account stays signed in.")) }
      .fileImporter(isPresented: $importing, allowedContentTypes: [.image, .pdf, .plainText], allowsMultipleSelection: false) { result in
        do {
          guard let url = try result.get().first else { return }
          let granted = url.startAccessingSecurityScopedResource(); defer { if granted { url.stopAccessingSecurityScopedResource() } }
          let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
          guard size > 0, size <= 8 * 1024 * 1024 else { error = t("附件大小必须为 1 字节至 8 MB", "Files must be between 1 byte and 8 MB"); return }
          attachmentData = try Data(contentsOf: url); attachmentName = url.lastPathComponent; attachmentID = UUID().uuidString
        } catch { self.error = t("无法读取附件", "Could not read attachment") }
      }
      .sheet(isPresented: Binding(get: { previewFile != nil }, set: { if !$0 { if let previewFile { try? FileManager.default.removeItem(at: previewFile) }; previewFile = nil } })) { if let previewFile { NativeAttachmentPreview(url: previewFile) } }
      .task(id: session.token) {
        while !Task.isCancelled {
          if scenePhase == .active { await work("refresh") }
          do { try await Task.sleep(nanoseconds: 5_000_000_000) } catch { return }
        }
      }
      .onChange(of: notifications.token) { _ in Task { await registerPush() } }
      .onAppear { chatVisible = true; notifications.visibleConversation = conversation.isEmpty ? nil : conversation }
      .onDisappear { chatVisible = false; notifications.visibleConversation = nil }
  }
  @MainActor private func resetSupport() async {
    guard !busy else { return }; busy = true; let owner = session.loginIdentity; defer { busy = false }
    _ = try? await request("/session", body: ["id": conversation, "action": "revoke"])
    guard session.loginIdentity == owner else { return }
    notifications.unregister(); KeychainStore.delete(key: storageKey)
    conversation = ""; supportToken = ""; messages = []; pendingText = nil; draft = ""; attachmentData = nil; readSequence = 0; error = nil
  }
  @MainActor private func registerPush() async {
    guard !notifications.token.isEmpty, !conversation.isEmpty, let base, let environment = NativeSupportNotifications.environment, let owner = session.loginIdentity else { return }
    let registeredConversation = conversation, registeredToken = supportToken
    var cleanup: URLRequest?
    do {
      guard var components = URLComponents(url: base.appendingPathComponent("api/widget/push/device"), resolvingAgainstBaseURL: false) else { return }
      components.queryItems = [URLQueryItem(name: "appKey", value: appKey), URLQueryItem(name: "client", value: "sdk")]
      guard let url = components.url else { return }
      var request = URLRequest(url: url, timeoutInterval: 20); request.httpMethod = "PUT"
      request.setValue("Bearer " + supportToken, forHTTPHeaderField: "Authorization"); request.setValue("application/json", forHTTPHeaderField: "Content-Type")
      let device = NativeDeviceIdentity.value
      let body: [String: Any] = ["id": conversation, "deviceId": device, "token": notifications.token, "provider": "apns", "environment": environment, "language": TVLanguage.resolved(from: language).locale.languageCode == "zh" ? "zh" : "en", "enabled": true]
      request.httpBody = try JSONSerialization.data(withJSONObject: body)
      let cleanupBody = try JSONEncoder().encode(["id": registeredConversation, "deviceId": device])
      let revoke = try JSONEncoder().encode(["url": url.absoluteString, "token": registeredToken, "body": String(decoding: cleanupBody, as: UTF8.self)])
      KeychainStore.write(String(decoding: revoke, as: UTF8.self), key: "support-push-revoke")
      var revokeRequest = URLRequest(url: url, timeoutInterval: 15); revokeRequest.httpMethod = "DELETE"; revokeRequest.httpBody = cleanupBody
      revokeRequest.setValue("Bearer " + registeredToken, forHTTPHeaderField: "Authorization"); revokeRequest.setValue("application/json", forHTTPHeaderField: "Content-Type"); cleanup = revokeRequest
      let (_, response) = try await URLSession.shared.data(for: request)
      guard session.loginIdentity == owner, conversation == registeredConversation, supportToken == registeredToken else { _ = try? await URLSession.shared.data(for: revokeRequest); return }
      notifications.notice = ((response as? HTTPURLResponse).map { (200..<300).contains($0.statusCode) } == true) ? t("客服通知已开启", "Support notifications enabled") : t("推送注册失败，可稍后重试。", "Push registration failed. Try again later.")
    } catch {
      if session.loginIdentity != owner || conversation != registeredConversation || supportToken != registeredToken { if let cleanup { _ = try? await URLSession.shared.data(for: cleanup) } }
      else { notifications.notice = t("推送注册失败，可稍后重试。", "Push registration failed. Try again later.") }
    }
  }
  private func attachmentURL(_ path: String) throws -> URL {
    guard let base, var components = URLComponents(url: base.appendingPathComponent("api/widget/attachments" + path), resolvingAgainstBaseURL: false) else { throw URLError(.badURL) }
    components.queryItems = [URLQueryItem(name: "appKey", value: appKey), URLQueryItem(name: "client", value: "sdk"), URLQueryItem(name: "id", value: conversation)]
    guard let url = components.url else { throw URLError(.badURL) }; return url
  }
  @MainActor private func upload() async {
    guard !busy, let attachmentData else { return }; let owner = session.loginIdentity; busy = true; error = nil
    do {
      var request = URLRequest(url: try attachmentURL(""), timeoutInterval: 60); request.httpMethod = "POST"
      request.setValue("Bearer " + supportToken, forHTTPHeaderField: "Authorization")
      request.setValue("application/octet-stream", forHTTPHeaderField: "Content-Type")
      request.setValue(attachmentName.addingPercentEncoding(withAllowedCharacters: .alphanumerics), forHTTPHeaderField: "X-Filename")
      request.setValue(attachmentID, forHTTPHeaderField: "X-Client-Id"); request.httpBody = attachmentData
      let (_, response) = try await URLSession.shared.data(for: request)
      guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { throw URLError(.badServerResponse) }
      guard session.loginIdentity == owner else { busy = false; return }
      self.attachmentData = nil; attachmentID = UUID().uuidString; busy = false; await work("refresh")
    } catch { busy = false; if session.loginIdentity == owner { self.error = t("附件发送失败，可重试。", "Could not send attachment. You can retry.") } }
  }
  @MainActor private func download(_ attachment: NativeJSON) async {
    guard !busy else { return }; let owner = session.loginIdentity; busy = true; defer { busy = false }
    do {
      let id = attachment["id"].text
      guard id.range(of: "^[A-Za-z0-9_-]+$", options: .regularExpression) != nil else { return }
      var request = URLRequest(url: try attachmentURL("/" + id), timeoutInterval: 30)
      request.setValue("Bearer " + supportToken, forHTTPHeaderField: "Authorization")
      let (data, response) = try await URLSession.shared.data(for: request)
      guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode), data.count <= 8 * 1024 * 1024 else { throw URLError(.badServerResponse) }
      guard session.loginIdentity == owner else { return }
      let name = URL(fileURLWithPath: attachment["filename"].text).lastPathComponent
      let folder = FileManager.default.temporaryDirectory.appendingPathComponent("fastcat-attachment-" + UUID().uuidString)
      try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
      let file = folder.appendingPathComponent(name.isEmpty ? "attachment" : name); try data.write(to: file, options: [.atomic, .completeFileProtection]); previewFile = file
    } catch { if session.loginIdentity == owner { self.error = t("无法打开附件", "Could not open attachment") } }
  }
  @MainActor private func request(_ path: String, body: [String: Any]? = nil) async throws -> NativeJSON {
    guard let base, var url = URLComponents(url: base.appendingPathComponent("api/widget" + path), resolvingAgainstBaseURL: false) else { throw URLError(.badURL) }
    url.queryItems = [URLQueryItem(name: "appKey", value: appKey), URLQueryItem(name: "client", value: "sdk")]
    if path.isEmpty { url.queryItems! += [URLQueryItem(name: "id", value: conversation), URLQueryItem(name: "limit", value: "200")] }
    guard let target = url.url else { throw URLError(.badURL) }
    var request = URLRequest(url: target, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 25)
    if !supportToken.isEmpty { request.setValue("Bearer " + supportToken, forHTTPHeaderField: "Authorization") }
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    if let body { request.httpMethod = "POST"; request.httpBody = try JSONSerialization.data(withJSONObject: body) }
    let (data, response) = try await URLSession.shared.data(for: request)
    guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
      throw NSError(domain: "FastCatSupport", code: 1, userInfo: [NSLocalizedDescriptionKey: t("客服连接失败，请重试。", "Could not connect to support. Try again.")])
    }
    return try JSONDecoder().decode(NativeJSON.self, from: data)
  }
  @MainActor private func work(_ action: String) async {
#if DEBUG && targetEnvironment(simulator)
    if ProcessInfo.processInfo.environment["FASTCAT_UI_SCENARIO"] != nil {
      error = t("模拟预览：客服暂时无法连接，请重试。", "Layout preview: support is temporarily unavailable. Retry."); return
    }
#endif
    guard !busy, chatVisible else { return }; let owner = session.loginIdentity
    busy = true; defer { busy = false }
    do {
      if base == nil {
        let config = await TVRemoteConfigManager.shared.supportConfiguration()
        guard session.loginIdentity == owner else { return }
        guard let config else {
          throw NSError(domain: "FastCatSupport", code: 2, userInfo: [NSLocalizedDescriptionKey: t("尚未配置在线客服", "Online support is not configured")])
        }
        base = config.baseURL; appKey = config.appKey
        if let saved = KeychainStore.read(key: storageKey)?.data(using: .utf8), let object = try? JSONDecoder().decode([String: String].self, from: saved) { conversation = object["id"] ?? ""; supportToken = object["token"] ?? "" }
      }
      if action == "start" && conversation.isEmpty {
        let created = try await request("/start", body: ["email": session.email ?? guestEmail.trimmingCharacters(in: .whitespacesAndNewlines)])
        guard session.loginIdentity == owner else { return }
        guard !created["id"].text.isEmpty, !created["token"].text.isEmpty else { throw URLError(.cannotParseResponse) }
        conversation = created["id"].text; supportToken = created["token"].text
        let encoded = try JSONEncoder().encode(["id": conversation, "token": supportToken])
        KeychainStore.write(String(decoding: encoded, as: UTF8.self), key: storageKey)
      }
      guard !conversation.isEmpty else { return }
      if action == "send" {
        let text = pendingText ?? draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }; pendingText = text
        _ = try await request("/messages", body: ["id": conversation, "body": text, "clientId": clientID])
        guard session.loginIdentity == owner else { return }
        draft = ""; pendingText = nil; clientID = UUID().uuidString
      } else if action == "handoff" { _ = try await request("/handoff", body: ["id": conversation]) }
      let page = try await request("")
      guard session.loginIdentity == owner else { return }; messages = page["messages"].rows; error = nil
      if chatVisible && scenePhase == .active { notifications.visibleConversation = conversation }
      if scenePhase == .active && chatVisible {
        let sequence = messages.compactMap { $0["seq"].number.map(Int.init) }.max() ?? 0
        if sequence > readSequence, (try? await request("/receipts", body: ["id": conversation, "deliveredSeq": sequence, "readSeq": sequence])) != nil {
          guard session.loginIdentity == owner else { return }; readSequence = sequence
          notifications.unreadCount = 0; UIApplication.shared.applicationIconBadgeNumber = 0
        }
      }
    } catch {
      guard session.loginIdentity == owner, !Task.isCancelled else { return }; self.error = error.localizedDescription
    }
  }
}

private struct NativeGuidePage: View {
  @ObservedObject var session: SessionStore
  let language: String
  var articleID: String? = nil
  @State private var result: NativeJSON = .null
  @State private var loading = false
  @State private var error: String?
  private func t(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }
  var body: some View {
    Group {
    if articleID != nil && result["body"].text.contains("<") && !loading && error == nil {
      VStack(alignment: .leading, spacing: 8) {
        Text(result["title"].text).fcFont(.heading, weight: .medium).padding(.horizontal, 16)
        if NativeDocumentDate.text(result["updated_at"].text) != nil { Text(t("更新时间：", "Updated: ") + (NativeDocumentDate.text(result["updated_at"].text) ?? "—")).fcFont(.caption).foregroundStyle(.secondary).padding(.horizontal, 16) }
        NativeArticleHTML(html: result["body"].text)
      }
    } else {
    FCFlutterPage {
      if loading && result.isNull { ProgressView() }
      if let error { Text(error).foregroundColor(FCStatus.error); Button(t("重试", "Try Again")) { Task { await load() } } }
      if articleID != nil {
        Text(result["title"].text).fcFont(.page, weight: .medium)
        if NativeDocumentDate.text(result["updated_at"].text) != nil { Text(t("更新时间：", "Updated: ") + (NativeDocumentDate.text(result["updated_at"].text) ?? "—")).fcFont(.caption).foregroundStyle(.secondary) }
        Text(.init(result["body"].text.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression))).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
      } else {
        ForEach(Array(result.groupedRows.enumerated()), id: \.offset) { _, group in
          FCFlutterSection(group.0) {
            ForEach(Array(group.1.enumerated()), id: \.offset) { _, article in
              NavigationLink { NativeGuidePage(session: session, language: language, articleID: article["id"].text) } label: {
                FCFlutterRow(title: article["title"].text, icon: "article_outlined", subtitle: NativeDocumentDate.text(article["updated_at"].text).map { t("更新：", "Updated: ") + $0 })
              }.buttonStyle(.plain)
            }
          }
        }
        if !loading && error == nil && result.groupedRows.allSatisfy({ $0.1.isEmpty }) {
          VStack(spacing: 16) { FCFlutterIcon(name: "menu_book_outlined", size: 48, color: .secondary); Text(t("暂无文档", "No documents available")).foregroundStyle(.secondary) }.frame(maxWidth: .infinity, minHeight: 200)
        }
      }
    }
    }
    }.navigationTitle(FCFlutterText.get("fcboardDocsCenter", language: language)).navigationBarTitleDisplayMode(.inline).task(id: language + (session.token ?? "")) { await load() }.refreshable { guard !loading else { return }; await NativeResponseCache.shared.invalidate(); await load() }
  }
  @MainActor private func load() async {
    guard !loading, let owner = session.loginIdentity else { return }
    loading = true; error = nil; defer { loading = false }
    do {
      let locale = language.hasPrefix("zh") || (language == "system" && Locale.preferredLanguages.first?.hasPrefix("zh") == true) ? "zh-CN" : "en-US"
      var components = URLComponents(); components.queryItems = [URLQueryItem(name: "language", value: locale)]
      if let articleID { components.queryItems?.append(URLQueryItem(name: "id", value: articleID)) }
      let client = try await GatewayClient.configured()
      let path = "/user/knowledge/fetch?" + (components.percentEncodedQuery ?? "")
      if result.isNull, let snapshot = await client.nativeSnapshot(path, token: owner.token), session.loginIdentity == owner { result = snapshot }
      let value: NativeJSON = try await client.nativeRead(path, token: owner.token)
      guard session.loginIdentity == owner else { return }; result = value
    } catch {
      guard session.loginIdentity == owner else { return }
      if !session.handleSessionRejection(error, owner: owner) { self.error = error.localizedDescription }
    }
  }
}

private struct NativeServicePage: View {
  private struct OrderSnapshot {
    let owner: SessionStore.LoginIdentity
    let language: String
    let rows: [NativeJSON]
    let legacyRows: [NativeJSON]
    let currency: String
    let page: Int
    let hasMore: Bool
    let savedAt: Date
  }

  @MainActor private static var orderSnapshot: OrderSnapshot?
  private static let orderPageSize = 10

  @Environment(\.colorScheme) private var colorScheme
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize
  @State private var wallet: NativeJSON = .null
  @State private var inviteTab = 0
  @State private var allowWithdrawal = false
  let kind: NativeServiceKind
  @ObservedObject var session: SessionStore
  let language: String
  let website: URL?
  @State private var result: NativeJSON = .null
  @State private var dataOwner: SessionStore.LoginIdentity?
  @State private var loading = false
  @State private var error: String?
  @State private var currency = ""
  @State private var selectedDevice: NativeJSON?
  @State private var confirmDeviceRemoval = false
  @State private var program: NativeJSON = .null
  @State private var orderRows: [NativeJSON] = []
  @State private var orderPage = 1
  @State private var loadedOrderLanguage: String?
  @State private var loadingMoreOrders = false
  @State private var legacyOrders: [NativeJSON] = []
  @State private var hasMoreOrders = false
  @State private var shareText: String?
  @State private var copiedCode: String?
  @State private var availableCouponCount = 0
  @State private var confirmInvite = false
  @State private var showInviteWithdrawal = false
  @State private var showInviteTransfer = false
  @State private var loadGeneration = UUID()
  private func text(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }
  private var heading: String {
    switch kind {
    case .store: return FCFlutterText.get("fcboardPlans", language: language)
    case .invite: return text("邀请", "Invite")
    case .orders: return FCFlutterText.get("fcboardOrderRecords", language: language)
    case .devices: return text("设备管理", "Devices")
    }
  }
  var body: some View {
    Group {
      if kind == .store || kind == .invite {
        NavigationView { content }.navigationViewStyle(.stack).dynamicTypeSize(...DynamicTypeSize.xxxLarge)
      } else { content }
    }
  }

  private var content: some View {
    Group {
      if kind == .store || kind == .invite {
        ScrollView {
          VStack(alignment: .leading, spacing: 16) {
            if loading && result.isNull { ProgressView(text("正在加载…", "Loading…")).frame(maxWidth: .infinity, minHeight: 80) }
            if let error {
              VStack(alignment: .leading, spacing: 12) {
                Label(error, systemImage: "exclamationmark.circle").foregroundColor(FCStatus.error).fixedSize(horizontal: false, vertical: true)
                Button(text("重试", "Try Again")) { Task { await load() } }.frame(minHeight: 44)
              }.homeCard()
            }
            if kind == .store {
              ForEach(Array(result.rows.filter { $0["show"].number != 0 }.enumerated()), id: \.offset) { _, row in
                planCard(row)
              }
              if !loading && error == nil && result.rows.filter({ $0["show"].number != 0 }).isEmpty {
                VStack(spacing: 16) {
                  FCFlutterIcon(name: "inbox_outlined", size: 64, color: .secondary)
                  Text(FCFlutterText.get("fcboardNoPlansAvailable", language: language)).foregroundStyle(.secondary)
                }.frame(maxWidth: .infinity, minHeight: 160).homeCard()
              }
            } else if !result.rows.isEmpty || !result["stat"].rows.isEmpty || !result["stat"]["register_count"].text.isEmpty {
              inviteDashboard
            }
          }.padding(16).padding(.bottom, 80).frame(maxWidth: 720).frame(maxWidth: .infinity)
        }.background(NativeReplicaBackground())
          .navigationBarHidden(false)
      } else {
      FCFlutterPage {
        if loading && result.isNull { ProgressView(text("正在加载…", "Loading…")) }
        if let error {
          FCFlutterSection {
            Label(error, systemImage: "exclamationmark.circle").foregroundColor(FCStatus.error).fixedSize(horizontal: false, vertical: true)
            Button(text("重试", "Try Again")) { Task { await load() } }.disabled(loading)
          }
        }
        if kind == .invite {
          inviteContent
        } else {
          if kind == .devices {
            deviceOverview
          } else {
            LazyVStack(spacing: 12) {
            ForEach(Array(orderRows.enumerated()), id: \.offset) { index, row in
              NavigationLink { NativePurchasePage(session: session, language: language, tradeNumber: row["trade_no"].text) } label: { order(row).fcCard(padding: 14) }.buttonStyle(.plain)
                .onAppear { if index == orderRows.count - 1 { Task { await loadMoreOrders() } } }
            }
          }
          }
          if !loading, error == nil, (kind == .orders ? orderRows : result.rows).isEmpty {
            VStack(spacing: 16) {
              FCFlutterIcon(name: kind == .orders ? "receipt_long_outlined" : "devices_outlined", size: 64, color: .secondary)
              Text(kind == .orders ? FCFlutterText.get("fcboardNoOrderRecords", language: language) : text("暂无记录", "No Records")).foregroundStyle(.secondary)
            }.frame(maxWidth: .infinity, minHeight: 240)
          }
          if kind == .orders, loadingMoreOrders, !orderRows.isEmpty { ProgressView().frame(maxWidth: .infinity) }
        }
      }
      }
    }
      .navigationTitle(kind == .store || kind == .invite ? "" : heading).navigationBarTitleDisplayMode(.inline)
      .fcNativeLeadingTitle(enabled: kind == .store || kind == .invite) { Text(heading).font(.headline).accessibilityAddTraits(.isHeader) }
      .toolbar {
        if kind == .store {
          ToolbarItem(placement: .navigationBarTrailing) {
            NavigationLink { NativeRecordsPage(session: session, language: language, kind: .coupons).navigationBarHidden(false) } label: {
              NativeCouponEntryIcon(count: availableCouponCount)
            }.accessibilityLabel(text("我的优惠券", "My Coupons"))
          }
        }
      }
      .refreshable { guard !loading else { return }; await NativeResponseCache.shared.invalidate(); await load() }
      .task(id: (session.token ?? "") + "|" + language) { await loadOnAppearance() }
      .onReceive(NotificationCenter.default.publisher(for: .nativeAccountChanged)) { _ in
        if kind == .orders || kind == .invite { Task { await load() } }
      }
      .sheet(isPresented: Binding(get: { shareText != nil }, set: { if !$0 { shareText = nil } })) { NativeShareSheet(items: [shareText ?? ""]) }
      .sheet(isPresented: $showInviteWithdrawal) {
        NavigationView {
          NativeWithdrawalPage(session: session, language: language)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(text("关闭", "Close")) { showInviteWithdrawal = false } } }
        }.navigationViewStyle(.stack).dynamicTypeSize(...DynamicTypeSize.xxxLarge)
      }
      .sheet(isPresented: $showInviteTransfer) {
        NavigationView {
          NativeAccountActionPage(session: session, language: language, action: .transfer)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(text("关闭", "Close")) { showInviteTransfer = false } } }
        }.navigationViewStyle(.stack).dynamicTypeSize(...DynamicTypeSize.xxxLarge)
      }
      .alert(text("生成邀请码？", "Create Invitation Code?"), isPresented: $confirmInvite) {
        Button(text("取消", "Cancel"), role: .cancel) {}
        Button(text("生成", "Create")) { Task { await createInvite() } }
      }
      .alert(text("删除设备？", "Remove Device?"), isPresented: $confirmDeviceRemoval) {
        Button(text("取消", "Cancel"), role: .cancel) { selectedDevice = nil }
        Button(text("删除", "Remove"), role: .destructive) { Task { await removeDevice() } }
      } message: {
        Text(selectedDevice?["is_current"].flag == true ? text("这是当前设备。删除后将断开连接并退出登录。", "This is your current device. Removing it disconnects the VPN and signs you out.") : text("该设备需要重新登录才能使用。", "This device will need to sign in again."))
      }
  }

  private let planPeriods = ["month_price", "quarter_price", "half_year_price", "year_price", "two_year_price", "three_year_price", "onetime_price"]

  private func planCard(_ row: NativeJSON) -> some View {
    let lowest = planPeriods.compactMap { key in row[key].number.map { (key, $0) } }.min { $0.1 < $1.1 }
    let sale = bestFlashSale(row)
    return VStack(alignment: .leading, spacing: 16) {
      Text(row["name"].text).fcFont(.heading, weight: .medium).fixedSize(horizontal: false, vertical: true)
      if let sale {
        HStack(alignment: .top, spacing: 6) {
          FCFlutterIcon(name: "bolt", size: 16)
          Text(sale["name"].text.isEmpty ? text("限时优惠", "Flash sale") : sale["name"].text).fcFont(.caption, weight: .medium)
          if let date = flashSaleEnd(sale) {
            Text(text("截止 ", "Ends ") + NativePlanTiming.dateText(date)).fcFont(.caption).foregroundStyle(.secondary)
          }
        }.fixedSize(horizontal: false, vertical: true)
      }
      if let lowest {
        Group {
          if !dynamicTypeSize.isAccessibilitySize {
          HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(amount(sale?["final_amount"].number ?? lowest.1)).fcFont(.price, weight: .bold).foregroundStyle(Color.accentColor)
            Text("/ " + periodName(lowest.0)).fcFont(.body).foregroundStyle(.secondary)
          }
          } else {
          VStack(alignment: .leading, spacing: 4) {
            Text(amount(sale?["final_amount"].number ?? lowest.1)).fcFont(.price, weight: .bold).foregroundStyle(Color.accentColor).fixedSize(horizontal: false, vertical: true)
            Text("/ " + periodName(lowest.0)).fcFont(.body).foregroundStyle(.secondary)
          }
          }
        }
      }
      LazyVGrid(columns: Array(repeating: GridItem(.flexible(), alignment: .leading), count: dynamicTypeSize.isAccessibilitySize ? 1 : 3), alignment: .leading, spacing: 10) {
        planFeature("cloud_outlined", text("套餐流量", "Data"), row["transfer_enable"].number.map { "\(Int($0))GB" } ?? "—")
        planFeature("speed_outlined", text("速度限制", "Speed"), row["speed_limit"].number.flatMap { $0 > 0 ? "\(Int($0)) Mbps" : nil } ?? FCFlutterText.get("fcboardUnlimitedSpeed", language: language))
        planFeature("devices_outlined", text("设备数量", "Devices"), row["device_limit"].number.flatMap { $0 > 0 ? FCFlutterText.format("fcboardDeviceUnit", language: language, arguments: ["\(Int($0))"]) : nil } ?? FCFlutterText.get("fcboardUnlimited", language: language))
      }
      if !row["content"].text.isEmpty {
        NativeRichText(html: row["content"].text, centered: true, lineHeightMultiplier: 1.5).foregroundStyle(.secondary)
      }
      if let sale, case .boolean(false) = sale["allow_coupon"] {
      Label(text("结算时自动比较优惠券与会员折扣", "Coupons and membership discounts are compared at checkout"), systemImage: "sparkles")
        .fcFont(.caption).foregroundColor(.secondary).fixedSize(horizontal: false, vertical: true)
      }
      NavigationLink { NativePurchasePage(session: session, language: language, plan: row).navigationBarHidden(false) } label: {
        HStack { FCFlutterIcon(name: "shopping_cart", size: 18, color: FCFlutterStyle.onPrimary(colorScheme)); Text(FCFlutterText.get("fcboardBuyNow", language: language)) }
          .fcFont(.body, weight: .medium).fixedSize(horizontal: false, vertical: true)
          .frame(maxWidth: .infinity, minHeight: 48)
      }.buttonStyle(FCFlutterPrimaryButtonStyle())
        .disabled(lowest == nil)
    }.homeCard(vertical: 20)
  }

  private func planFeature(_ icon: String, _ label: String, _ value: String) -> some View {
    VStack(spacing: 6) {
      FCFlutterIcon(name: icon, size: 22)
      Text(value).fcFont(.feature, weight: .bold).multilineTextAlignment(.center)
    }.fixedSize(horizontal: false, vertical: true).frame(minHeight: dynamicTypeSize.isAccessibilitySize ? 48 : 54)
      .padding(.vertical, 12).padding(.horizontal, 4).frame(maxWidth: .infinity)
      .background(colorScheme == .dark ? Color(white: 0.17) : FCFlutterStyle.input, in: RoundedRectangle(cornerRadius: 12))
      .accessibilityElement(children: .ignore).accessibilityLabel(label + ", " + value)
  }

  private func bestFlashSale(_ row: NativeJSON) -> NativeJSON? {
    guard case .object(let sales) = row["active_flash_sales"] else { return nil }
    return sales.values.filter { ($0["final_amount"].number ?? 0) > 0 }.min { ($0["final_amount"].number ?? 0) < ($1["final_amount"].number ?? 0) }
  }
  private func flashSaleEnd(_ sale: NativeJSON) -> Double? {
    if let timestamp = sale["ends_at"].number { return timestamp }
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    if let date = formatter.date(from: sale["ends_at"].text) { return date.timeIntervalSince1970 }
    formatter.formatOptions = [.withInternetDateTime]
    return formatter.date(from: sale["ends_at"].text)?.timeIntervalSince1970
  }

  private var inviteDashboard: some View {
    VStack(alignment: .leading, spacing: 16) {
      if case .object(let values) = program, !values.isEmpty {
        NativeReferralGrowthCard(program: program, language: language, currency: currency)
      }
      LazyVGrid(columns: Array(repeating: GridItem(.flexible(), alignment: .leading), count: dynamicTypeSize.isAccessibilitySize ? 1 : 2), alignment: .leading, spacing: 12) {
        inviteMetric(FCFlutterText.get("availableCommission", language: language), value: wallet["commission_balance"].number.map(amount) ?? "—", icon: "dollarsign.circle")
        inviteMetric(FCFlutterText.get("walletBalance", language: language), value: wallet["balance"].number.map(amount) ?? "—", icon: "wallet.pass")
      }
      HStack(spacing: 8) {
        if allowWithdrawal {
          HStack(spacing: 8) {
            Button { showInviteWithdrawal = true } label: { inviteActionLabel("withdraw", icon: "account_balance") }.buttonStyle(FCFlutterPrimaryButtonStyle(horizontalPadding: 6))
            NavigationLink { NativeRecordsPage(session: session, language: language, kind: .tickets).navigationBarHidden(false) } label: { inviteActionLabel("ticketRecords", icon: "confirmation_number_outlined") }.buttonStyle(FCFlutterPrimaryButtonStyle(horizontalPadding: 6))
          }.frame(maxWidth: .infinity)
        }
        Button { showInviteTransfer = true } label: { inviteActionLabel("transferToWallet", icon: "swap_horiz") }.buttonStyle(FCFlutterPrimaryButtonStyle(horizontalPadding: 6)).frame(maxWidth: .infinity)
      }
      HStack(spacing: 6) { FCFlutterIcon(name: "bar_chart", size: 18); Text(FCFlutterText.get("inviteStats", language: language)).fcFont(.input, weight: .bold) }
      LazyVGrid(columns: [GridItem(.adaptive(minimum: dynamicTypeSize.isAccessibilitySize ? 260 : 150), alignment: .leading)], alignment: .leading, spacing: 12) {
        inviteMetric(FCFlutterText.get("totalInvites", language: language), value: result["stat"]["register_count"].number.map { "\(Int($0))" } ?? result["stat"].rows.first?.text ?? "—", icon: "person.2", compact: true)
        inviteMetric(text("有效邀请数", "Effective Invites"), value: program["effective_invites"].text.isEmpty ? "—" : program["effective_invites"].text, icon: "person.crop.circle.badge.checkmark", compact: true)
        inviteMetric(FCFlutterText.get("totalCommission", language: language), value: (result["stat"]["commission_balance"].number ?? (result["stat"].rows.count > 1 ? result["stat"].rows[1].number : nil)).map(amount) ?? "—", icon: "banknote", compact: true)
        inviteMetric(FCFlutterText.get("pendingCommission", language: language), value: (result["stat"]["commission_pending_balance"].number ?? (result["stat"].rows.count > 2 ? result["stat"].rows[2].number : nil)).map(amount) ?? "—", icon: "clock", valueColor: FCStatus.error, compact: true)
      }
      NativeTallModePicker(titles: [text("邀请码", "Codes"), text("邀请用户", "Users"), text("佣金记录", "Commissions")], values: [0, 1, 2], selection: $inviteTab)
        .frame(height: 40).frame(maxWidth: .infinity)
      if inviteTab == 0 {
      VStack(alignment: .leading, spacing: 16) {
        let codes = result["codes"].rows
        ForEach(Array(codes.enumerated()), id: \.offset) { _, code in
          HStack(spacing: 8) {
            Text(code["code"].text).font(.body.monospaced().weight(.semibold)).textSelection(.enabled)
              .fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, alignment: .leading)
            Button { copyInvitation(code["code"].text) } label: {
              Image(systemName: copiedCode == code["code"].text ? "checkmark" : "doc.on.doc").frame(width: 44, height: 44)
            }.buttonStyle(.plain).accessibilityLabel(text("复制邀请码", "Copy invitation code"))
            Button { shareText = invitationLink(code["code"].text) } label: {
              Image(systemName: "square.and.arrow.up").frame(width: 44, height: 44)
            }.buttonStyle(.plain).accessibilityLabel(text("分享邀请链接", "Share invitation link"))
          }.contentShape(Rectangle())
          if copiedCode == code["code"].text { Text(text("已复制邀请码", "Invitation code copied")).fcFont(.caption).foregroundStyle(FCStatus.success) }

        }
        if codes.isEmpty { Text(text("暂无邀请码", "No Invitation Codes")).foregroundColor(.secondary) }
        Button { confirmInvite = true } label: { Label(text("生成邀请码", "Create Invitation Code"), systemImage: "plus").frame(minHeight: 44) }.disabled(loading)
      }.homeCard()
      } else {
        NativeRecordsPage(session: session, language: language, kind: inviteTab == 1 ? .inviteUsers : .commissions, embedded: true).id(inviteTab)
      }
    }
  }

  private func inviteActionLabel(_ key: String, icon: String) -> some View {
    Group {
      if #available(iOS 16.0, *) {
        ViewThatFits(in: .horizontal) {
          HStack(spacing: 6) { FCFlutterIcon(name: icon, size: 18, color: nil); Text(FCFlutterText.get(key, language: language)) }.fixedSize(horizontal: true, vertical: false)
          Text(FCFlutterText.get(key, language: language)).fixedSize(horizontal: false, vertical: true)
        }
      } else { Text(FCFlutterText.get(key, language: language)).fixedSize(horizontal: false, vertical: true) }
    }.fcFont(.body, weight: .medium).frame(maxWidth: .infinity, minHeight: 24)
  }
  private func inviteMetric(_ label: String, value: String, icon: String, valueColor: Color = .accentColor, compact: Bool = false) -> some View {
    VStack(alignment: .leading, spacing: compact ? 4 : 8) {
      HStack(spacing: 8) {
        FCFlutterIcon(name: ["dollarsign.circle": "monetization_on_outlined", "wallet.pass": "account_balance_outlined", "person.2": "people_outline", "person.crop.circle.badge.checkmark": "how_to_reg_outlined", "banknote": "savings_outlined", "clock": "hourglass_top_outlined"][icon] ?? icon, size: 18)
        Text(label).fcFont(.caption).foregroundColor(.secondary).fixedSize(horizontal: false, vertical: true)
      }
      Text(value).fcFont(compact ? .input : .amount, weight: .semibold).foregroundColor(valueColor).fixedSize(horizontal: false, vertical: true)
    }.frame(maxWidth: .infinity, minHeight: compact ? 0 : 60, alignment: .leading).homeCard(vertical: compact ? 8 : 16)
  }

  @ViewBuilder private func plan(_ row: NativeJSON) -> some View {
    Text(row["name"].text).fcFont(.input, weight: .medium)
    if let traffic = row["transfer_enable"].number { Text("\(Int(traffic)) GB").foregroundColor(.secondary) }
    ForEach(["month_price", "quarter_price", "half_year_price", "year_price", "two_year_price", "three_year_price", "onetime_price"], id: \.self) { period in
      if let value = row[period].number {
        NativeAmountRow(title: periodName(period), value: amount(value)).fcFont(.body)
      }
    }
    if !row["content"].text.isEmpty {
      NativeRichText(html: row["content"].text, centered: true, lineHeightMultiplier: 1.5).foregroundStyle(.secondary)
    }
    NavigationLink(text("选择套餐", "Choose Plan")) { NativePurchasePage(session: session, language: language, plan: row) }.frame(minHeight: 44)
  }

  @ViewBuilder private func order(_ row: NativeJSON) -> some View {
    HStack(alignment: .top, spacing: 12) {
      VStack(alignment: .leading, spacing: 6) {
        Text(row["period"].text == "deposit" ? FCFlutterText.get("fcboardRechargeBalance", language: language) : row["plan"]["name"].text.isEmpty ? FCFlutterText.get("fcboardUnknownPlan", language: language) : row["plan"]["name"].text).fcFont(.body, weight: .medium).foregroundStyle(.primary)
        HStack(spacing: 4) { FCFlutterIcon(name: "access_time_outlined", size: 14, color: .secondary); Text(periodName(row["period"].text)).fcFont(.caption).foregroundStyle(.secondary) }
        if let timestamp = row["created_at"].number { Text(NativePlanTiming.dateText(timestamp, includeTime: true).replacingOccurrences(of: "/", with: "-")).fcFont(.caption).foregroundStyle(.secondary) }
        Text(FCFlutterText.get("fcboardOrderNumber", language: language) + ": " + row["trade_no"].text).fcFont(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        if dynamicTypeSize.isAccessibilitySize { orderStatus(row) }
      }.frame(maxWidth: .infinity, alignment: .leading)
      if !dynamicTypeSize.isAccessibilitySize { orderStatus(row) }
      FCFlutterIcon(name: "chevron_right", color: .secondary)
    }
  }
  private func orderStatus(_ row: NativeJSON) -> some View {
    let status = Int(row["status"].number ?? -1)
    let color = FCFlutterStyle.orderStatus(status, scheme: colorScheme)
    return VStack(alignment: .trailing, spacing: 5) {
      Text(FCFlutterText.get(NativeOrderText.statusKey(status), language: language)).fcFont(.caption, weight: .medium).foregroundStyle(color)
        .padding(.horizontal, 8).padding(.vertical, 3).background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
      Text(amount(row["total_amount"].number ?? 0)).fcFont(.body, weight: .medium).foregroundStyle(Color.accentColor)
    }.fixedSize(horizontal: false, vertical: true)
  }

  private func deviceState(_ row: NativeJSON) -> NativeDeviceState {
    NativeDeviceState(status: row["status"].text, online: row["is_online"].flag, lastSeen: NativeDeviceState.date(row["last_seen_at"].text))
  }
  private var orderedDevices: [NativeJSON] {
    result.rows.sorted {
      func rank(_ row: NativeJSON) -> Int { row["is_current"].flag ? 0 : deviceState(row).isOnline ? 1 : 2 }
      if rank($0) != rank($1) { return rank($0) < rank($1) }
      let left = NativeDeviceState.date($0["last_seen_at"].text) ?? .distantPast
      let right = NativeDeviceState.date($1["last_seen_at"].text) ?? .distantPast
      return left == right ? $0["id"].text < $1["id"].text : left > right
    }
  }
  private var deviceOverview: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack(spacing: 12) {
        FCFlutterIcon(name: "devices_outlined", size: 24).frame(width: 44, height: 44)
        VStack(alignment: .leading, spacing: 6) {
          Text(text("设备授权", "Device authorization")).fcFont(.input, weight: .medium)
          Text(text("活跃设备：", "Active devices: ") + (result["active_count"].text.isEmpty ? "\(orderedDevices.filter { deviceState($0).isActive }.count)" : result["active_count"].text)
               + " · " + text("限额：", "Limit: ") + ((result["device_limit"].number ?? 0) > 0 ? result["device_limit"].text : text("无限制", "Unlimited")))
            .fcFont(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
      }.frame(maxWidth: .infinity, alignment: .leading).fcCard(padding: 14)
      Text(text("活跃设备", "Active devices")).fcFont(.body, weight: .medium)
      ForEach(Array(orderedDevices.filter { deviceState($0).isActive }.enumerated()), id: \.offset) { _, row in device(row) }
      if orderedDevices.filter({ deviceState($0).isActive }).isEmpty { Text(text("暂无活跃设备", "No active devices")).fcFont(.body).foregroundStyle(.secondary) }
      if orderedDevices.contains(where: { !deviceState($0).isActive }) {
        DisclosureGroup(text("历史设备", "Historical devices") + " (\(orderedDevices.filter { !deviceState($0).isActive }.count))") {
          VStack(spacing: 12) { ForEach(Array(orderedDevices.filter { !deviceState($0).isActive }.enumerated()), id: \.offset) { _, row in device(row) } }.padding(.top, 12)
        }.fcFont(.body).fcCard(padding: 14)
      }
    }
  }
  private func device(_ row: NativeJSON) -> some View {
    let state = deviceState(row)
    let color = state.isActive ? state.isOnline ? FCStatus.success : FCStatus.warning : row["status"].text == "revoked" ? FCStatus.error : Color.accentColor
    let status = state.isActive ? state.isOnline ? text("在线", "Online") : text("离线", "Offline") : row["status"].text == "revoked" ? text("已撤销", "Revoked") : row["status"].text == "expired" ? text("已过期", "Expired") : text("非活跃", "Inactive")
    return VStack(alignment: .leading, spacing: 4) {
      HStack(alignment: .center, spacing: 8) {
        Text(deviceDisplayName(row)).fcFont(.input, weight: .medium).fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, alignment: .leading)
        Text(status).fcFont(.caption).foregroundStyle(color).padding(6).background(color.opacity(0.1), in: RoundedRectangle(cornerRadius: 6))
        if row["status"].text != "revoked" {
          Button(role: .destructive) { selectedDevice = row; confirmDeviceRemoval = true } label: { Image(systemName: "trash").foregroundStyle(FCStatus.error).frame(width: 44, height: 44).contentShape(Rectangle()) }
            .accessibilityLabel(text("删除设备", "Remove device")).disabled(loading || row["id"].text.isEmpty)
        }
      }
      if row["is_current"].flag { Text(text("当前设备", "This device")).fcFont(.caption).foregroundStyle(Color.accentColor) }
      HStack(spacing: 12) {
        Label(row["platform"].text, systemImage: "desktopcomputer")
        Label(row["app_version"].text.isEmpty ? "—" : row["app_version"].text, systemImage: "waveform.path.ecg")
      }.fcFont(.caption).foregroundStyle(.secondary)
      deviceInfo(text("最近在线", "Last seen"), row["last_seen_at"].text, date: true)
      deviceInfo(text("设备 ID", "Device ID"), row["id"].text)
      deviceInfo(text("系统版本", "OS version"), row["os_version"].text)
      let english = TVLanguage.resolved(from: language).locale.languageCode == "en"
      let region = english && !row["last_ip_region_en"].text.isEmpty ? row["last_ip_region_en"].text : row["last_ip_region"].text
      deviceInfo(text("归属地", "Location"), region)
      deviceInfo(text("创建时间", "Created"), row["created_at"].text, date: true)
      deviceInfo(text("撤销时间", "Revoked"), row["revoked_at"].text, date: true)
      deviceInfo(text("撤销方", "Revoked by"), row["revoked_by"].text)
    }.frame(maxWidth: .infinity, alignment: .leading).fcCard(padding: 14)
  }
  private func deviceDisplayName(_ row: NativeJSON) -> String {
    let storedName = row["device_name"].text.trimmingCharacters(in: .whitespacesAndNewlines)
    let platform = row["platform"].text.lowercased()
    if row["is_current"].flag {
      let localName = UIDevice.current.name.trimmingCharacters(in: .whitespacesAndNewlines)
      let model = UIDevice.current.model
      if !localName.isEmpty && localName != model { return localName }
      if storedName.isEmpty || storedName.lowercased() == "ios" {
        return localName.isEmpty ? model : localName
      }
    }
    if platform == "ios" && (storedName.isEmpty || storedName.lowercased() == "ios") {
      return text("苹果移动设备", "Apple mobile device")
    }
    return storedName.isEmpty ? text("未知设备", "Unknown device") : storedName
  }

  @ViewBuilder private func deviceInfo(_ label: String, _ value: String, date: Bool = false) -> some View {
    if !value.isEmpty {
      Text(label + ": " + (date ? NativeDeviceState.date(value).map { NativePlanTiming.dateText($0.timeIntervalSince1970, includeTime: true) } ?? "—" : value))
        .fcFont(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true).textSelection(.enabled)
    }
  }

  private var inviteContent: some View {
    Group {
      FCFlutterSection(text("邀请统计", "Invitation Summary")) {
        let stat = result["stat"]
        let values = stat.rows
        let count = stat["register_count"].number ?? values.first?.number
        if let count { Text(text("注册人数", "Registrations") + "  \(Int(count))") }
        if let balance = stat["commission_balance"].number ?? (values.count > 1 ? values[1].number : nil) {
          Text(text("佣金余额", "Commission Balance") + "  " + amount(balance))
        }
        if let pending = stat["commission_pending_balance"].number ?? (values.count > 2 ? values[2].number : nil) {
          Text(text("待确认佣金", "Pending Commission") + "  " + amount(pending))
        }
      }
      FCFlutterSection(text("邀请码", "Invitation Codes")) {
        let codes = result["codes"].rows.isEmpty ? result.rows : result["codes"].rows
        ForEach(Array(codes.enumerated()), id: \.offset) { _, code in
          Text(code["code"].text).font(.body.monospaced()).textSelection(.enabled)
          HStack {
            Button(text("复制", "Copy")) { copyInvitation(code["code"].text) }
            Button(text("分享", "Share")) { shareText = invitationLink(code["code"].text) }
          }.buttonStyle(.borderless).frame(minHeight: 44)
        }
        if !loading, codes.isEmpty { Text(text("暂无邀请码", "No Invitation Codes")).foregroundColor(.secondary) }
        Button(text("生成邀请码", "Create Invitation Code")) { confirmInvite = true }.disabled(loading)
      }
      if !program["level"]["name"].text.isEmpty {
        FCFlutterSection(text("会员等级", "Membership")) {
          Text(program["level"]["name"].text).fcFont(.input, weight: .medium)
          Text(text("有效邀请", "Effective Invites") + ": " + program["effective_invites"].text)
          if !program["next_level"]["name"].text.isEmpty { Text(text("下一等级", "Next Level") + ": " + program["next_level"]["name"].text) }
          if let needed = program["next_level"]["required_invites"].number, needed > 0 {
            let count = program["effective_invites"].number ?? 0
            ProgressView(value: min(1, max(0, count / needed))).accessibilityLabel(text("升级进度", "Level Progress")).accessibilityValue("\(Int(count)) / \(Int(needed))")
            Text("\(Int(count)) / \(Int(needed))").fcFont(.caption).foregroundColor(.secondary)
          }
        }
      }
      FCFlutterSection {
        NavigationLink(text("申请提现", "Request Withdrawal")) { NativeWithdrawalPage(session: session, language: language) }
        NavigationLink(text("划转到余额", "Transfer to Balance")) { NativeAccountActionPage(session: session, language: language, action: .transfer) }
        NavigationLink(text("佣金记录", "Commission Records")) { NativeRecordsPage(session: session, language: language, kind: .commissions) }
        NavigationLink(text("邀请用户", "Invited Users")) { NativeRecordsPage(session: session, language: language, kind: .inviteUsers) }
      }
    }
  }

  private func amount(_ cents: Double) -> String {
    NativeMoney.symbol(currency) + " " + String(format: "%.2f", cents / 100)
  }
  private func copyInvitation(_ code: String) {
    guard !code.isEmpty else { return }
    UIPasteboard.general.string = code
    copiedCode = code
    UIAccessibility.post(notification: .announcement, argument: text("已复制邀请码", "Invitation code copied"))
  }
  private func invitationLink(_ code: String) -> String {
    guard let website else { return code }
    let encoded = code.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? code
    return website.absoluteString.trimmingCharacters(in: CharacterSet(charactersIn: "/")) + "/#/register?code=" + encoded
  }
  @MainActor private func createInvite() async {
    guard !loading, let owner = session.loginIdentity else { return }; loading = true; error = nil
    do {
      let client = try await GatewayClient.configured()
      let created: Bool = try await client.nativeRead("/user/invite/save", token: owner.token)
      guard created else { throw GatewayClient.GatewayError.invalidResponse }
      guard session.loginIdentity == owner else { loading = false; return }; loading = false; await load()
    } catch {
      loading = false; guard session.loginIdentity == owner else { return }
      if !session.handleSessionRejection(error, owner: owner) { self.error = error.localizedDescription }
    }
  }
  @MainActor private func removeDevice() async {
    guard let row = selectedDevice, let owner = session.loginIdentity, !loading else { return }
    let id = row["id"].text
    guard !id.isEmpty, id.allSatisfy({ $0.isLetter || $0.isNumber || $0 == "-" }) else { return }
    loading = true; error = nil
    do {
      let client = try await GatewayClient.configured()
      guard session.loginIdentity == owner, !Task.isCancelled else { loading = false; return }
      try await client.nativeMutation("/user/devices/" + id, method: "DELETE", body: [String: String](), token: owner.token)
      guard session.loginIdentity == owner else { loading = false; return }
      if row["is_current"].flag {
        await withCheckedContinuation { continuation in VPNManager.shared.disconnect { _ in continuation.resume() } }
        guard session.loginIdentity == owner else { loading = false; return }
        await GatewayClient.clearCachedSubscription(token: owner.token, account: session.email)
        session.signOut()
      }
      loading = false; selectedDevice = nil
      if session.loginIdentity == owner { await load() }
    } catch {
      loading = false
      guard session.loginIdentity == owner else { return }
      if !session.handleSessionRejection(error, owner: owner) { self.error = error.localizedDescription }
    }
  }
  private func periodName(_ value: String) -> String {
    NativeOrderText.periodKey(value).map { FCFlutterText.get($0, language: language) } ?? value
  }
  @MainActor private func loadOnAppearance() async {
    guard kind == .orders, let owner = session.loginIdentity else {
      await load()
      return
    }
    if dataOwner == owner, loadedOrderLanguage == language { return }
    guard let snapshot = Self.orderSnapshot, snapshot.owner == owner, snapshot.language == language else {
      await load()
      return
    }
    dataOwner = owner
    result = .array(snapshot.rows)
    orderRows = snapshot.rows
    legacyOrders = snapshot.legacyRows
    currency = snapshot.currency
    orderPage = snapshot.page
    hasMoreOrders = snapshot.hasMore
    loadedOrderLanguage = language

    let age: TimeInterval = Date().timeIntervalSince(snapshot.savedAt)
    let lifetime: TimeInterval = 60
    guard age >= lifetime else { return }
    await load()
    if Task.isCancelled, Self.orderSnapshot?.savedAt == snapshot.savedAt {
      loadedOrderLanguage = nil
    }
  }

  @MainActor private func load() async {
    guard let owner = session.loginIdentity else { return }
    if dataOwner != owner {
      result = .null; wallet = .null; program = .null; currency = ""; availableCouponCount = 0
      orderRows = []; legacyOrders = []; hasMoreOrders = false; loadedOrderLanguage = nil; dataOwner = owner
    }
    let generation = UUID(); loadGeneration = generation
    loading = true; error = nil
    defer { if loadGeneration == generation { loading = false } }
    do {
      let client = try await GatewayClient.configured()
      if result.isNull, let snapshot = await client.nativeSnapshot(kind.path, token: owner.token), session.loginIdentity == owner { result = snapshot }
      if kind == .invite {
        if wallet.isNull, let saved = await client.nativeSnapshot("/user/info", token: owner.token), session.loginIdentity == owner { wallet = saved }
        if program.isNull, let saved = await client.nativeSnapshot("/user/invite/program", token: owner.token), session.loginIdentity == owner { program = saved["program"] }
      }
      if let saved = await client.nativeSnapshot("/user/comm/config", token: owner.token), session.loginIdentity == owner {
        let symbol = saved["currency_symbol"].text
        currency = symbol.isEmpty ? saved["currency"].text : symbol
      }
      async let mainRead: NativeJSON = client.nativeRead(kind.path, token: owner.token)
      async let billingRead: NativeJSON? = try? client.nativeRead("/user/comm/config", token: owner.token)
      async let userRead: NativeJSON? = kind == .invite ? try? client.nativeRead("/user/info", token: owner.token) : nil
      async let programRead: NativeJSON? = kind == .invite ? try? client.nativeRead("/user/invite/program", token: owner.token) : nil
      let value = try await mainRead
      guard session.loginIdentity == owner, loadGeneration == generation, !Task.isCancelled else { return }
      if kind != .invite { result = value }
      if kind == .orders {
        legacyOrders = value.rows.count > Self.orderPageSize ? value.rows : []
        orderRows = Array(value.rows.prefix(Self.orderPageSize)); orderPage = 1
        loadedOrderLanguage = language
        hasMoreOrders = value["total"].number.map { Double(orderRows.count) < $0 } ?? (value.rows.count >= Self.orderPageSize)
      }
      if kind == .store {
        let coupons: NativeJSON? = try? await client.nativeRead("/user/coupon/wallet", token: owner.token)
        guard session.loginIdentity == owner, loadGeneration == generation, !Task.isCancelled else { return }
        availableCouponCount = coupons?.rows.filter { $0["status"].text == "available" }.count ?? 0
      }
      let billing = await billingRead
      guard session.loginIdentity == owner, loadGeneration == generation, !Task.isCancelled else { return }
      let symbol = billing?["currency_symbol"].text ?? ""
      if let billing { currency = symbol.isEmpty ? billing["currency"].text : symbol }
      if kind == .orders { saveOrderSnapshot(owner) }
      let withdrawalOpen: Bool
      switch billing?["withdraw_close"] ?? .null {
      case .boolean(let closed): withdrawalOpen = !closed
      case .number(let closed): withdrawalOpen = closed == 0
      case .string(let closed): withdrawalOpen = closed == "0" || closed.lowercased() == "false"
      default: withdrawalOpen = false
      }
      allowWithdrawal = withdrawalOpen && !(billing?["withdraw_methods"].rows.isEmpty ?? true)
      if kind == .invite {
        let user = await userRead
        guard session.loginIdentity == owner, loadGeneration == generation, !Task.isCancelled else { return }
        if let user { wallet = user }
        let value = await programRead
        guard session.loginIdentity == owner, loadGeneration == generation, !Task.isCancelled else { return }; if let value { program = value["program"] }
        result = try await mainRead
      }
    } catch {
      guard session.loginIdentity == owner else { return }
      if loadGeneration == generation && !Task.isCancelled && !session.handleSessionRejection(error, owner: owner) {
        if kind == .devices, case GatewayClient.GatewayError.temporarilyUnavailable(let status) = error {
          self.error = text("设备服务请求失败（HTTP \(status)），请重试。", "Device service request failed (HTTP \(status)). Please retry.")
        } else if kind != .orders || orderRows.isEmpty { self.error = error.localizedDescription }
      }
    }
  }
  @MainActor private func saveOrderSnapshot(_ owner: SessionStore.LoginIdentity) {
    Self.orderSnapshot = OrderSnapshot(owner: owner, language: language, rows: orderRows,
      legacyRows: legacyOrders, currency: currency, page: orderPage, hasMore: hasMoreOrders, savedAt: Date())
  }

  @MainActor private func loadMoreOrders() async {
    guard kind == .orders, hasMoreOrders, !loading, error == nil, let owner = session.loginIdentity else { return }
    if !legacyOrders.isEmpty {
      orderRows = Array(legacyOrders.prefix(orderRows.count + Self.orderPageSize))
      hasMoreOrders = orderRows.count < legacyOrders.count
      saveOrderSnapshot(owner)
      return
    }
    let generation = loadGeneration
    loading = true
    loadingMoreOrders = true
    defer {
      loadingMoreOrders = false
      if loadGeneration == generation { loading = false }
    }
    do {
      let client = try await GatewayClient.configured()
      let page = orderPage + 1
      let value: NativeJSON = try await client.nativeRead("/user/order/fetch?paginate=1&page=\(page)&pageSize=10", token: owner.token)
      guard session.loginIdentity == owner, loadGeneration == generation, !Task.isCancelled else { return }
      let existing = Set(orderRows.map { $0["trade_no"].text }.filter { !$0.isEmpty })
      let additions = value.rows.filter { $0["trade_no"].text.isEmpty || !existing.contains($0["trade_no"].text) }
      orderRows += additions
      orderPage = page
      hasMoreOrders = !additions.isEmpty && (value["total"].number.map { Double(orderRows.count) < $0 } ?? (value.rows.count >= Self.orderPageSize))
      saveOrderSnapshot(owner)
    } catch {
      guard session.loginIdentity == owner, loadGeneration == generation else { return }
      _ = session.handleSessionRejection(error, owner: owner)
    }
  }
}

private struct NativeAuthFlow: View {
  @Environment(\.colorScheme) private var authScheme
  let kind: NativeAuthFlowKind
  let language: String
  let initialEmail: String
  let completed: (String) -> Void
  @Environment(\.dismiss) private var dismiss
  @State private var email = ""
  @State private var password = ""
  @State private var confirmation = ""
  @State private var code = ""
  @State private var invite = ""
  @State private var config: TVGuestConfig?
  @State private var busy = false
  @State private var sending = false
  @State private var error: String?
  @State private var notice: String?
  @State private var sentAt: Date?
  @State private var succeeded = false
  @State private var resetDetails = false
  @State private var acceptedRegistrationTerms = false
  @State private var attempted = false

  private func text(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }
  private var emailRequired: Bool { kind == .resetPassword || config?.requiresEmailVerification == true }
  private var validatedEmail: String { email.trimmingCharacters(in: .whitespacesAndNewlines) }
  private var emailIssue: String? { (!email.isEmpty || attempted) && !NativeAuthRules.validEmail(validatedEmail) ? text("请输入有效的邮箱地址", "Enter a valid email address") : nil }
  private var passwordIssue: String? { (!password.isEmpty || attempted) && password.count < 8 ? text("密码至少 8 位字符", "Use at least 8 characters") : nil }
  private var confirmationIssue: String? { (!confirmation.isEmpty || attempted) && password != confirmation ? text("两次输入的密码不一致", "Passwords do not match") : nil }
  private var codeIssue: String? { (!code.isEmpty || attempted) && !NativeAuthRules.validCode(code) ? text("请输入 6 位数字验证码", "Enter the 6-digit verification code") : nil }

  var body: some View {
    NavigationView {
      FCFlutterForm(maxWidth: 400) {
        if kind == .register && config == nil && busy { ProgressView(text("正在加载注册配置…", "Loading registration settings…")) }
        NativeInputRow(title: text("邮箱", "Email"), value: $email, keyboard: .emailAddress, contentType: .username, icon: "email_outlined", validationMessage: emailIssue)
        if let emailIssue { fieldError(emailIssue) }
        if kind == .register || resetDetails {
          NativeInputRow(title: text("新密码", "New password"), value: $password, secure: true, contentType: .newPassword, icon: "lock_outlined", validationMessage: passwordIssue)
          if let passwordIssue { fieldError(passwordIssue) }
          else { Text(text("至少 8 位字符", "At least 8 characters")).fcFont(.caption).foregroundStyle(.secondary) }
          NativeInputRow(title: text("确认密码", "Confirm password"), value: $confirmation, secure: true, contentType: .newPassword, icon: "lock_outlined", validationMessage: confirmationIssue)
          if let confirmationIssue { fieldError(confirmationIssue) }
        }
        if emailRequired && (kind == .register || resetDetails) {
          Text(text("邮箱验证", "Email Verification")).fcFont(.body, weight: .semibold)
          if kind == .register {
            HStack(spacing: 8) {
              sendCodeButton(expanded: true)
                .buttonStyle(FCFlutterPrimaryButtonStyle(busy: busy || sending))
                .frame(maxWidth: .infinity)
              verificationField.frame(maxWidth: .infinity)
            }
          } else {
            verificationField
          }
          if let codeIssue { fieldError(codeIssue) }
          if kind == .resetPassword { sendCodeButton() }
        }
        if kind == .register {
          NativeInputRow(title: config?.requiresInviteCode == true ? text("邀请码", "Invitation code") : text("邀请码（选填）", "Invitation code (optional)"), value: $invite)
          if attempted && config?.requiresInviteCode == true && invite.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { fieldError(text("请输入邀请码", "Enter your invitation code")) }
          HStack(alignment: .center, spacing: 8) {
            Button { acceptedRegistrationTerms.toggle() } label: {
              Image(systemName: acceptedRegistrationTerms ? "checkmark.square.fill" : "square")
                .font(.system(size: 22)).foregroundStyle(Color.accentColor)
                .frame(width: 44, height: 44).contentShape(Rectangle())
            }.buttonStyle(.plain).disabled(busy)
              .accessibilityLabel(text("同意隐私政策和服务条款", "Agree to Privacy Policy and Terms of Service"))
              .accessibilityValue(acceptedRegistrationTerms ? text("已勾选", "Checked") : text("未勾选", "Unchecked"))
            Text(registrationAgreement).fcFont(.body).fixedSize(horizontal: false, vertical: true)
          }
        }
        if let notice { Text(notice).foregroundColor(.secondary).fixedSize(horizontal: false, vertical: true) }
        if let error { Label(error, systemImage: "exclamationmark.circle").foregroundColor(FCStatus.error).fixedSize(horizontal: false, vertical: true) }
        if config == nil, kind == .register {
          Button(text("重试加载注册配置", "Retry Registration Settings")) { Task { await loadConfig() } }
        }
        Button {
          if kind == .resetPassword && !resetDetails { sendCode() } else { submit() }
        } label: {
          HStack {
            if busy { ProgressView() }
            Text(kind == .resetPassword && !resetDetails ? text("发送验证码", "Send verification code") : text(kind == .register ? "注册" : "重置密码", kind == .register ? "Create Account" : "Reset Password"))
          }.frame(minHeight: 44)
        }.buttonStyle(FCFlutterPrimaryButtonStyle(busy: busy || sending)).disabled(busy || sending || !NativeAuthRules.validEmail(validatedEmail) || (kind == .register && (config == nil || !acceptedRegistrationTerms)))
      }
      .navigationTitle(text(kind == .register ? "注册账号" : "找回密码", kind == .register ? "Create Account" : "Reset Password")).navigationBarTitleDisplayMode(.inline)
      .toolbar { ToolbarItem(placement: .cancellationAction) { Button(text("关闭", "Close")) { dismiss() }.disabled(busy || sending) } }
      .interactiveDismissDisabled(busy || sending)
      .task {
        email = initialEmail
        if kind == .register { await loadConfig() }
#if DEBUG && targetEnvironment(simulator)
        if ProcessInfo.processInfo.environment["FASTCAT_UI_SCENARIO"] != nil {
          let preview = ProcessInfo.processInfo.environment["FASTCAT_UI_STATE"]
          if preview == "invalid" { password = "short"; confirmation = "different"; code = "12ab"; attempted = true }
          if preview == "reset-step" { resetDetails = true; sentAt = Date(); notice = text("验证码已发送，请检查邮箱。", "Code sent. Please check your inbox.") }
        }
#endif
      }
      .alert(text("操作成功", "Success"), isPresented: $succeeded) {
        Button(text("返回登录", "Back to Sign In")) { completed(validatedEmail); dismiss() }
      } message: { Text(text("请使用邮箱和密码登录。", "Sign in using your email and password.")) }
    }.navigationViewStyle(.stack).dynamicTypeSize(...DynamicTypeSize.xxxLarge)
  }

  private var verificationField: some View {
    NativeInputRow(title: text("验证码", "Verification code"), value: $code, keyboard: .numberPad, contentType: .oneTimeCode, validationMessage: codeIssue)
  }

  private func sendCodeButton(expanded: Bool = false) -> some View {
    TimelineView(.periodic(from: .now, by: 1)) { context in
      let remaining = max(0, 60 - Int(context.date.timeIntervalSince(sentAt ?? .distantPast)))
      Button { sendCode() } label: {
        Text(remaining > 0 ? text("\(remaining) 秒后重发", "Resend in \(remaining)s") : text("发送验证码", "Send Code"))
          .multilineTextAlignment(.center).frame(maxWidth: expanded ? .infinity : nil, minHeight: 44)
      }
      .disabled(sending || busy || remaining > 0 || !NativeAuthRules.validEmail(validatedEmail))
    }
  }

  private var registrationAgreement: AttributedString {
    var privacy = AttributedString(text("隐私政策", "Privacy Policy"))
    privacy.link = registrationLegalURL("FastCatPrivacyPolicyURL", path: "privacy")
    privacy.underlineStyle = .single
    var terms = AttributedString(text("服务条款", "Terms of Service"))
    terms.link = registrationLegalURL("FastCatTermsOfServiceURL", path: "terms")
    terms.underlineStyle = .single
    var agreement = AttributedString(text("我已阅读并同意", "I have read and agree to the "))
    agreement += privacy
    agreement += AttributedString(text("和", " and "))
    agreement += terms
    return agreement
  }

  @MainActor private func loadConfig() async {
    guard !busy else { return }
#if DEBUG && targetEnvironment(simulator)
    if ProcessInfo.processInfo.environment["FASTCAT_UI_SCENARIO"] != nil {
      let preview = ProcessInfo.processInfo.environment["FASTCAT_UI_STATE"]
      if preview == "error" { config = nil; error = text("配置加载失败，请重试。", "Could not load settings. Retry.") }
      else { config = TVGuestConfig(requiresEmailVerification: preview != "optional", requiresInviteCode: preview != "optional"); error = nil }
      return
    }
#endif
    busy = true
    defer { busy = false }
    do { config = try await GatewayClient.configured().fetchGuestConfig(); error = nil }
    catch { self.error = error.localizedDescription }
  }

  private func sendCode() {
    guard !sending, !busy, NativeAuthRules.validEmail(validatedEmail) else { return }
#if DEBUG && targetEnvironment(simulator)
    if ProcessInfo.processInfo.environment["FASTCAT_UI_SCENARIO"] != nil { error = text("模拟预览不发送验证码", "Layout preview does not send verification codes"); return }
#endif
    sending = true; error = nil
    Task { @MainActor in
      defer { sending = false }
      do {
        try await GatewayClient.configured().sendEmailVerification(to: validatedEmail)
        sentAt = Date()
        if kind == .resetPassword { resetDetails = true }
        notice = kind == .resetPassword ? FCFlutterText.format("verificationCodeSentTo", language: language, arguments: [validatedEmail]) : FCFlutterText.get("verificationCodeSentCheckEmail", language: language)
      } catch { self.error = error.localizedDescription }
    }
  }

  private func submit() {
    attempted = true
    guard NativeAuthRules.validEmail(validatedEmail), password.count >= 8, password == confirmation else {
      error = text("请填写有效邮箱，密码至少 8 个字符且两次输入一致。", "Enter a valid email and matching passwords with at least 8 characters.")
      return
    }
    guard !emailRequired || NativeAuthRules.validCode(code) else {
      error = text("请输入 6 位数字验证码。", "Enter the 6-digit verification code."); return
    }
    if kind == .register {
      guard config != nil else { error = text("请先加载注册配置", "Load registration settings first"); return }
      guard config?.requiresInviteCode != true || !invite.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { error = text("请输入邀请码", "Enter your invitation code"); return }
      guard acceptedRegistrationTerms else { error = text("请先阅读并同意隐私政策和服务条款", "Read and agree to the Privacy Policy and Terms of Service first"); return }
    }
#if DEBUG && targetEnvironment(simulator)
    if ProcessInfo.processInfo.environment["FASTCAT_UI_SCENARIO"] != nil { error = text("模拟预览不提交账号操作", "Layout preview does not submit account actions"); return }
#endif
    busy = true; error = nil
    Task { @MainActor in
      defer { busy = false }
      do {
        let client = try await GatewayClient.configured()
        if kind == .register {
          try await client.register(email: validatedEmail, password: password,
                                    emailCode: emailRequired ? code : nil, inviteCode: invite.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : invite.trimmingCharacters(in: .whitespacesAndNewlines))
        } else { try await client.resetPassword(email: validatedEmail, password: password, emailCode: code) }
        password = ""; confirmation = ""; succeeded = true
      } catch { self.error = error.localizedDescription }
    }
  }
  private func fieldError(_ value: String) -> some View { Text(value).fcFont(.caption).foregroundStyle(FCFlutterStyle.fieldError(authScheme)).fixedSize(horizontal: false, vertical: true).accessibilityLabel(value) }
  private func registrationLegalURL(_ field: String, path: String) -> URL {
    if let raw = Bundle.main.object(forInfoDictionaryKey: field) as? String, let url = URL(string: raw), url.scheme == "https", url.host != nil { return url }
    return URL(string: "https://www.fastcat6.com/" + path)!
  }
}

private final class NativeNetworkState: ObservableObject {
  @Published private(set) var available = true
  private let monitor = NWPathMonitor()
  init() {
    monitor.pathUpdateHandler = { [weak self] path in
      DispatchQueue.main.async { self?.available = path.status == .satisfied }
    }
    monitor.start(queue: DispatchQueue(label: "fastcat.native-ios.network"))
  }
  deinit { monitor.cancel() }
}

private struct NativeReplicaBackground: View {
  @Environment(\.colorScheme) private var scheme
  var body: some View {
    (scheme == .dark ? FCFlutterStyle.darkPage : FCFlutterStyle.page).ignoresSafeArea()
  }
}

private struct NativeReplicaHeader<Actions: View>: View {
  let title: String
  @ViewBuilder var actions: () -> Actions
  @Environment(\.dynamicTypeSize) private var size
  var body: some View {
    Group {
      if size.isAccessibilitySize {
        VStack(alignment: .leading, spacing: 8) { Text(title).fcFont(.page, weight: .medium); actions() }
      } else {
        HStack(spacing: 12) { Text(title).fcFont(.page, weight: .medium); Spacer(minLength: 8); actions() }
      }
    }.fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
  }
}

private struct NativeReplicaRow: View {
  let icon: String
  let title: String
  var detail: String? = nil
  var body: some View {
    HStack(spacing: 12) {
      Image(systemName: icon).font(.system(size: 18)).foregroundColor(.accentColor)
        .frame(width: 36, height: 36).background(Color.accentColor.opacity(0.09), in: RoundedRectangle(cornerRadius: 10)).accessibilityHidden(true)
      VStack(alignment: .leading, spacing: 4) {
        Text(title).font(.subheadline.weight(.medium)).foregroundColor(.primary).fixedSize(horizontal: false, vertical: true)
        if let detail { Text(detail).fcFont(.caption).foregroundColor(.secondary).fixedSize(horizontal: false, vertical: true) }
      }.frame(maxWidth: .infinity, alignment: .leading)
      Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundColor(.secondary).accessibilityHidden(true)
    }.frame(minHeight: 56).padding(.vertical, 4).contentShape(Rectangle())
  }
}

private extension View {
  func homeCard(vertical: CGFloat = 16) -> some View {
    self.padding(.horizontal, 16).padding(.vertical, vertical)
      .frame(maxWidth: .infinity, alignment: .leading)
      .fcCard(padding: 0)
  }
  func nativeCard() -> some View {
    self.padding(20).frame(maxWidth: .infinity, alignment: .leading)
      .fcCard(padding: 0)
  }
  func nativeInput() -> some View {
    modifier(NativeInputStyle())
  }
}

private struct NativeInputStyle: ViewModifier {
  @FocusState private var focused: Bool
  func body(content: Content) -> some View {
    content.focused($focused).padding(.horizontal, 14).padding(.vertical, 8).frame(minHeight: 48)
      .background(Color(UIColor.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 12))
      .overlay(RoundedRectangle(cornerRadius: 12).stroke(focused ? Color.accentColor : Color.clear, lineWidth: 2))
  }
}
