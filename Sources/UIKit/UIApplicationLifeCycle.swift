// SPDX-License-Identifier: Apache-2.0

// The transitions of an app without scenes, the background tasks and the URL requests
// (docs/spec/UIKit/UIApplication.md).
import Foundation
internal import NashiRuntime

/// The background tasks of the application; the methods that reach it may run on any thread.
final class BackgroundTaskRegistry: @unchecked Sendable {
    private let lock = NSLock()
    private var lastIdentifier = 0
    private var handlers: [Int: (@MainActor @Sendable () -> Void)?] = [:]
    private var backgrounded = false

    func begin(_ handler: (@MainActor @Sendable () -> Void)?) -> UIBackgroundTaskIdentifier {
        lock.lock()
        defer { lock.unlock() }
        lastIdentifier += 1
        handlers.updateValue(handler, forKey: lastIdentifier)
        return UIBackgroundTaskIdentifier(rawValue: lastIdentifier)
    }

    func end(_ identifier: UIBackgroundTaskIdentifier) {
        lock.lock()
        // The handler is released after the lock: what it captured may begin or end a task when it goes.
        let removed = handlers.removeValue(forKey: identifier.rawValue)
        lock.unlock()
        withExtendedLifetime(removed) {}
    }

    var isBackgrounded: Bool {
        get {
            lock.lock()
            defer { lock.unlock() }
            return backgrounded
        }
        set {
            lock.lock()
            defer { lock.unlock() }
            backgrounded = newValue
        }
    }
}

extension UIApplication {
    /// Leaves the foreground for the background, for the host process and tests: the target has no Home button.
    package func enterBackground() {
        requireSceneless("UIApplication.enterBackground()")
        guard !backgroundTasks.isBackgrounded else { return }
        backgroundTasks.isBackgrounded = true
        delegate?.applicationWillResignActive?(self)
        NotificationCenter.default.post(name: Self.willResignActiveNotification, object: self)
        // A callback may have brought the app back.
        guard backgroundTasks.isBackgrounded else { return }
        setState(.background, sceneState: .background)
        delegate?.applicationDidEnterBackground?(self)
        NotificationCenter.default.post(name: Self.didEnterBackgroundNotification, object: self)
    }

    /// Comes back from `enterBackground()`.
    package func enterForeground() {
        requireSceneless("UIApplication.enterForeground()")
        guard backgroundTasks.isBackgrounded else { return }
        backgroundTasks.isBackgrounded = false
        NotificationCenter.default.post(name: Self.willEnterForegroundNotification, object: self)
        delegate?.applicationWillEnterForeground?(self)
        guard !backgroundTasks.isBackgrounded else { return }
        setState(.active, sceneState: .foregroundActive)
        delegate?.applicationDidBecomeActive?(self)
        NotificationCenter.default.post(name: Self.didBecomeActiveNotification, object: self)
    }

    /// Announces the end of the process; ending it is the caller's part.
    package func terminate() {
        requireSceneless("UIApplication.terminate()")
        delegate?.applicationWillTerminate?(self)
        NotificationCenter.default.post(name: Self.willTerminateNotification, object: self)
    }

    private func requireSceneless(_ member: String) {
        // The scene delegate's side of these transitions is not there (docs/known-gaps).
        if usesScenes { nashiUnimplemented(member) }
    }

    /// Ends the process for a URL whose answer the target does not have.
    nonisolated func requireNobodyHandles(_ url: URL, _ member: String) {
        guard let scheme = url.scheme?.lowercased() else { return }
        let types = Bundle.main.object(forInfoDictionaryKey: "CFBundleURLTypes") as? [[String: Any]] ?? []
        let own = types.flatMap { $0["CFBundleURLSchemes"] as? [String] ?? [] }
        if own.contains(where: { $0.lowercased() == scheme }) { nashiUnimplemented(member) }
    }
}
