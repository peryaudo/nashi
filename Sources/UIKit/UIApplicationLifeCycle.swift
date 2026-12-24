// SPDX-License-Identifier: Apache-2.0

// The transitions to the background and back, termination, the background tasks and the URL requests
// (docs/spec/UIKit/UIApplication.md).
import Foundation
internal import NashiRuntime

/// The background tasks of the application; the methods that reach it may run on any thread.
final class BackgroundTaskRegistry: @unchecked Sendable {
    private let lock = NSLock()
    // The first task an app began was given 3 (memo, "Recorded launch").
    private var lastIdentifier = 2
    private var handlers: [Int: (@MainActor @Sendable () -> Void)?] = [:]
    private var timeUnknown = false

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

    /// Whether the app has been in the background for longer than the calls that announce it.
    var isRemainingTimeUnknown: Bool {
        get {
            lock.lock()
            defer { lock.unlock() }
            return timeUnknown
        }
        set {
            lock.lock()
            defer { lock.unlock() }
            timeUnknown = newValue
        }
    }
}

extension UIApplication {
    /// Leaves the foreground for the background. The host asks it: the target has no Home button.
    package func enterBackground() {
        guard !hasLeft else { return }
        resignForBackground()
        finishEnteringBackground()
    }

    private func resignForBackground() {
        hasLeft = true
        // An app with scenes hears of it from the scene's delegate, not from its own.
        if usesScenes {
            setSceneActive(false)
            return
        }
        windowScene?.activationState = .foregroundInactive
        delegate?.applicationWillResignActive?(self)
        NotificationCenter.default.post(name: Self.willResignActiveNotification, object: self)
        // A callback may have brought the app back.
        if hasLeft { setState(.inactive, sceneState: .foregroundInactive) }
    }

    private func finishEnteringBackground() {
        guard hasLeft else { return }
        setState(.background, sceneState: .background)
        ApplicationPresence.isInBackground = true
        if usesScenes, let scene = connectedScenes.first {
            NotificationCenter.default.post(name: UIScene.didEnterBackgroundNotification, object: scene)
        } else {
            delegate?.applicationDidEnterBackground?(self)
        }
        NotificationCenter.default.post(name: Self.didEnterBackgroundNotification, object: self)
        backgroundTasks.isRemainingTimeUnknown = hasLeft
    }

    /// Comes back to the foreground, from the background or from the page in Settings.
    package func enterForeground() {
        guard hasLeft else {
            // An app with scenes that opened Settings has resigned and gone no further.
            if isAway { setSceneActive(true) }
            return
        }
        hasLeft = false
        ApplicationPresence.isInBackground = false
        backgroundTasks.isRemainingTimeUnknown = false
        if usesScenes, let scene = connectedScenes.first {
            scene.delegate?.sceneWillEnterForeground?(scene)
            NotificationCenter.default.post(name: UIScene.willEnterForegroundNotification, object: scene)
        }
        NotificationCenter.default.post(name: Self.willEnterForegroundNotification, object: self)
        if !usesScenes { delegate?.applicationWillEnterForeground?(self) }
        guard !hasLeft else { return }
        if usesScenes {
            setState(.inactive, sceneState: .foregroundInactive)
            setSceneActive(true)
        } else {
            setState(.active, sceneState: .foregroundActive)
            delegate?.applicationDidBecomeActive?(self)
            NotificationCenter.default.post(name: Self.didBecomeActiveNotification, object: self)
        }
    }

    /// Announces the end of the process; ending it is the caller's part.
    package func terminate() {
        delegate?.applicationWillTerminate?(self)
        NotificationCenter.default.post(name: Self.willTerminateNotification, object: self)
    }

    /// Whether the app is off the screen, so that no input reaches it.
    var isAway: Bool {
        hasLeft || (usesScenes && applicationState == .inactive && !connectedScenes.isEmpty)
    }

    /// Whether the launch has come far enough for the host to move the app.
    var hasLaunched: Bool { isAway || applicationState == .active }

    /// Opening the app's page in Settings leaves the app: the recorded way out (memo, "Recorded launch").
    func openSettings(universalLinksOnly: Bool, completion: (@MainActor @Sendable (Bool) -> Void)?) {
        let member = "UIApplication.open(_:options:completionHandler:)"
        // Recorded from an active app, and without the option.
        if applicationState != .active || universalLinksOnly { nashiUnimplemented(member) }
        DispatchQueue.main.async {
            MainActor.assumeIsolated {
                if self.isAway { nashiUnimplemented(member) }
                // With scenes the record ends at the resignation: the background waits for the host.
                if self.usesScenes {
                    self.setSceneActive(false)
                    completion?(true)
                    return
                }
                self.resignForBackground()
                completion?(true)
                DispatchQueue.main.async { MainActor.assumeIsolated { self.finishEnteringBackground() } }
            }
        }
    }

    /// Ends the process for a URL whose answer the target does not have.
    nonisolated func requireNobodyHandles(_ url: URL, _ member: String) {
        guard let scheme = url.scheme?.lowercased() else { return }
        // The schemes Apple documents for its own apps (memo, D19).
        let system = ["http", "https", "mailto", "tel", "sms", "facetime", "facetime-audio"]
        let types = Bundle.main.object(forInfoDictionaryKey: "CFBundleURLTypes") as? [[String: Any]] ?? []
        let own = types.flatMap { $0["CFBundleURLSchemes"] as? [String] ?? [] }
        if (system + own).contains(where: { $0.lowercased() == scheme }) { nashiUnimplemented(member) }
    }
}
