// SPDX-License-Identifier: Apache-2.0
import Combine
import Foundation
import SwiftData
import SwiftUI
import UIKit
import UserNotifications

// Prints, with the milliseconds since launch, each step between the launch and a searchable list
// that has its rows, and the size of the image in the search field after each.
@MainActor
enum LaunchLog {
    static let start = ContinuousClock.now
    private static var seen: Set<String> = []
    private static var poller: Timer?
    private static var lastImage = ""

    static func milliseconds(_ duration: Duration) -> String {
        let parts = duration.components
        return String(format: "%.3f", Double(parts.seconds) * 1000 + Double(parts.attoseconds) / 1e15)
    }

    static func line(_ text: String) {
        print("NASHI_LAUNCH: \(milliseconds(ContinuousClock.now - start)) \(text)")
        fflush(nil)
    }

    static func step(_ text: String) {
        line(text)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            MainActor.assumeIsolated { line("100ms after \(text): \(searchImage())") }
        }
    }

    static func once(_ key: String, _ text: String) {
        if seen.insert(key).inserted { step(text) }
    }

    static func poll() {
        guard poller == nil else { return }
        let timer = Timer(timeInterval: 1.0 / 60, repeats: true) { _ in
            MainActor.assumeIsolated {
                let image = searchImage()
                if image != lastImage {
                    lastImage = image
                    line("changed: \(image)")
                }
            }
        }
        poller = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    private static func descendants(_ view: UIView) -> [UIView] {
        [view] + view.subviews.flatMap { descendants($0) }
    }

    static func searchImage() -> String {
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
        let fields = windows.flatMap { descendants($0) }.compactMap { $0 as? UISearchTextField }
        guard let field = fields.first else { return "no search field" }
        guard let image = descendants(field).compactMap({ $0 as? UIImageView }).first else { return "no image" }
        let size = image.bounds.size
        return String(format: "image %.6f x %.6f", Double(size.width), Double(size.height))
    }
}

// Answers the app's one request where the app runs on its own. The scenario runner replaces a session's
// protocol classes with its own, which serves the same bytes from fixtures/trees.json.
final class StubProtocol: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool { request.url?.host == "launch-order.invalid" }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        let data = Data(#"["Alder","Birch","Cedar","Elm","Fir","Hazel"]"#.utf8)
        let response = URLResponse(url: request.url!, mimeType: "application/json",
                                   expectedContentLength: data.count, textEncodingName: "utf-8")
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: data)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

@Model
final class Tree {
    var name: String

    init(name: String) {
        self.name = name
    }
}

@ModelActor
actor TreeWriter {
    func store(_ names: [String]) throws {
        for name in names { modelContext.insert(Tree(name: name)) }
        try modelContext.save()
    }
}

struct TreeQuery: View {
    @Query() private var found: [Tree]
    @Binding var trees: [Tree]

    init(trees: Binding<[Tree]>) {
        _trees = trees
    }

    var body: some View {
        Color.clear
            .onChange(of: found) { trees = found.sorted { $0.name < $1.name } }
    }
}

// Logs the environment's accessibility value, at first and at each change. A view of its own, so that the
// screen does not depend on the value.
struct AccessibilityLog: View {
    @Environment(\.accessibilityEnabled) private var enabled

    var body: some View {
        Color.clear
            .onChange(of: enabled, initial: true) { LaunchLog.step("accessibility enabled is \(enabled)") }
    }
}

// The answer of the settings, kept so that a view that subscribes late still gets it.
@MainActor
enum Permission {
    static let offered = CurrentValueSubject<Bool, Never>(false)
}

final class SceneDelegate: NSObject, UIWindowSceneDelegate {
    private var asked = false

    func sceneDidBecomeActive(_ scene: UIScene) {
        guard !asked else { return }
        asked = true
        LaunchLog.step("scene became active")
        Task {
            LaunchLog.step("settings requested")
            let status = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
            LaunchLog.step("settings arrived with status \(status.rawValue)")
            Permission.offered.send(status != .authorized)
        }
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }
}

struct TreesScreen: View {
    let container: ModelContainer
    @State private var loaded = false
    @State private var trees: [Tree] = []
    @State private var searchText = ""
    @State private var offersNotifications = false

    var body: some View {
        NavigationStack {
            content
                .background { TreeQuery(trees: $trees) }
                .background { AccessibilityLog() }
                .onChange(of: trees.count) {
                    LaunchLog.step("rows changed to \(trees.count)")
                }
                .navigationTitle("Trees")
                .toolbar {
                    ToolbarItem {
                        if offersNotifications {
                            Button(action: {}) { Text("Allow") }
                                .onAppear { LaunchLog.once("button", "button appeared") }
                        }
                    }
                }
        }
        .onReceive(Permission.offered) { offersNotifications = $0 }
        .onReceive(NotificationCenter.default.publisher(for: UIScene.didActivateNotification)) { _ in
            LaunchLog.once("activation", "the view received the activation notification")
        }
    }

    @ViewBuilder private var content: some View {
        if loaded {
            list
        } else {
            ProgressView()
                .onAppear { Task { await load() } }
        }
    }

    private var list: some View {
        let _ = LaunchLog.once("list", "first body with the list, \(trees.count) rows")
        return List(trees) { tree in
            Text(tree.name)
        }
        .searchable(text: $searchText)
    }

    private func load() async {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubProtocol.self]
        do {
            let session = URLSession(configuration: configuration)
            let (data, _) = try await session.data(from: URL(string: "https://launch-order.invalid/trees")!)
            let names = try JSONDecoder().decode([String].self, from: data)
            try await TreeWriter(modelContainer: container).store(names)
        } catch {
            LaunchLog.line("the load failed: \(error)")
            fatalError("The list could not be loaded: \(error)")
        }
        LaunchLog.step("write ended")
        loaded = true
    }
}

// After the list has its rows, times ten more requests of the settings and ends the log.
@MainActor
func finishLog() async {
    do {
        try await Task.sleep(for: .milliseconds(1500))
        for index in 1...10 {
            let start = ContinuousClock.now
            _ = await UNUserNotificationCenter.current().notificationSettings()
            LaunchLog.line("later settings request \(index) took \(LaunchLog.milliseconds(ContinuousClock.now - start)) ms")
        }
    } catch {
        fatalError("The log could not be finished: \(error)")
    }
    LaunchLog.line("at the end: \(LaunchLog.searchImage())")
    print("NASHI_LAUNCH_ACTIVE")
    fflush(nil)
}

@main
struct LaunchOrderApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    private let container: ModelContainer

    init() {
        _ = LaunchLog.start
        do {
            let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
            container = try ModelContainer(for: Tree.self, configurations: configuration)
        } catch {
            fatalError("The store could not be opened: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            TreesScreen(container: container)
                .modelContainer(container)
                .onAppear {
                    LaunchLog.poll()
                    Task { await finishLog() }
                }
        }
    }
}
