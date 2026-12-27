// SPDX-License-Identifier: Apache-2.0

// The application object, its delegate and the entry point (docs/spec/UIKit/AppLaunch.md).
import Foundation
import Dispatch
import CoreGraphics
internal import NashiRuntime

public func UIApplicationMain(
    _ argc: Int32,
    _ argv: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>,
    _ principalClassName: String?,
    _ delegateClassName: String?
) -> Int32 {
    NashiCostParts.enteredMain()
    return MainActor.assumeIsolated {
        let principal: UIApplication.Type
        if let principalClassName {
            guard let type = NSClassFromString(principalClassName) as? UIApplication.Type else {
                preconditionFailure("Invalid application class")
            }
            principal = type
        } else {
            principal = UIApplication.self
        }
        guard let delegateClassName,
              let delegateType = NSClassFromString(delegateClassName) as? NSObject.Type else {
            nashiUnimplemented("UIApplicationMain(_:_:_:_:)")
        }
        let application = (principal as NSObject.Type).init() as! UIApplication
        UIApplication.instance = application
        application.state = .background
        let object = delegateType == principal ? application : delegateType.init()
        guard let delegate = object as? UIApplicationDelegate else {
            preconditionFailure("Invalid application delegate")
        }
        application.launch(delegate)
    }
}

// The SwiftUI entry point uses this Nashi-owned Swift ABI bridge.
@_silgen_name("_NashiLaunchSceneApplication")
@usableFromInline
@MainActor
internal func nashiLaunchSceneApplication(delegate: any UIApplicationDelegate, window: @escaping @MainActor (UIWindowScene) -> UIWindow) -> Never {
    UIApplication.launchSceneApplication(delegate: delegate, window: window)
}

@MainActor
@objc(UIApplication)
open class UIApplication: UIResponder {
    @frozen public struct State: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }

        public static let active = Self(rawValue: 0)!
        public static let inactive = Self(rawValue: 1)!
        public static let background = Self(rawValue: 2)!
    }

    public struct LaunchOptionsKey: Hashable, RawRepresentable, Sendable {
        public init(rawValue: String) { self.rawValue = rawValue }
        public let rawValue: String
    }

    // Declaration-only members from docs/spec/UIKit/FirstAppInventory.md.
    public struct OpenExternalURLOptionsKey: RawRepresentable, Hashable, Sendable {
        public init(rawValue: String) { self.rawValue = rawValue }
        public let rawValue: String
        public static var universalLinksOnly: Self { Self(rawValue: "UIApplicationOpenURLOptionUniversalLinksOnly") }
        public static var eventAttribution: Self { Self(rawValue: "UIApplicationOpenExternalURLOptionsEventAttributionKey") }
    }

    // The recorded text: docs/spec/UIKit/UIApplication.md, U13.
    nonisolated public class var openSettingsURLString: String { "app-settings:" }
    @MainActor @preconcurrency open var windows: [UIWindow] { windowReferences.compactMap(\.value) }

    private final class WindowReference {
        weak var value: UIWindow?
        init(_ value: UIWindow) { self.value = value }
    }
    private var windowReferences: [WindowReference] = []

    internal func registerWindow(_ window: UIWindow) {
        windowReferences.removeAll { $0.value == nil }
        windowReferences.append(WindowReference(window))
    }
    open func open(_ url: URL, options: [OpenExternalURLOptionsKey: Any] = [:], completionHandler completion: (@MainActor @Sendable (Bool) -> Void)? = nil) {
        if url.scheme == "app-settings" {
            openSettings(universalLinksOnly: options[.universalLinksOnly] as? Bool == true, completion: completion)
            return
        }
        requireNobodyHandles(url, "UIApplication.open(_:options:completionHandler:)")
        // The answer comes from outside the process: after what the caller queues on the main queue next.
        DispatchQueue.main.async {
            DispatchQueue.main.async { MainActor.assumeIsolated { completion?(false) } }
        }
    }
    open func open(_ url: URL, options: [OpenExternalURLOptionsKey: Any] = [:]) async -> Bool {
        await withCheckedContinuation { continuation in
            open(url, options: options, completionHandler: { continuation.resume(returning: $0) })
        }
    }

    fileprivate static var instance: UIApplication = {
        let application = UIApplication()
        application.createImplicitScene()
        // An app nobody launched, as a probe's host, stands as a running one does.
        application.setState(.active, sceneState: .foregroundActive)
        return application
    }()
    private var retainedDelegate: (any UIApplicationDelegate)?
    fileprivate var state: State = .inactive
    internal private(set) var usesScenes = false
    nonisolated let backgroundTasks = BackgroundTaskRegistry()
    internal func setState(_ newState: State, sceneState: UIScene.ActivationState) {
        windowScene?.activationState = sceneState
        state = newState
    }
    private var sceneWindow: UIWindow?
    private var idleTimerDisabled = false
    internal var hasLeft = false
    internal var settingsDepartures = 0
    private var sceneWindowFactory: (@MainActor (UIWindowScene) -> UIWindow)?
    private var sessionRequests: DispatchSourceRead?
    internal private(set) var sessionLive: SessionLive?

    @MainActor @preconcurrency open class var shared: UIApplication { instance }
    open private(set) var connectedScenes: Set<UIScene> = []
    internal var windowScene: UIWindowScene? { connectedScenes.first as? UIWindowScene }
    nonisolated public class var willResignActiveNotification: NSNotification.Name { NSNotification.Name("UIApplicationWillResignActiveNotification") }
    open unowned(unsafe) var delegate: (any UIApplicationDelegate)?
    open override var next: UIResponder? {
        guard let responder = delegate as? UIResponder, responder !== self,
              !(responder is UIView), !(responder is UIViewController) else { return nil }
        return responder
    }
    open func sendEvent(_ event: UIEvent) { event.touch?.window?.sendEvent(event) }
    package func injectTap(at point: CGPoint, in window: UIWindow, timestamp: TimeInterval = 0) {
        precondition(point.x.isFinite && point.y.isFinite && timestamp.isFinite && timestamp >= 0)
        let (touch, event) = tap(at: timestamp)
        touch.position = point
        touch.hitWindow = window
        // TouchEvents O2: the window that is hit is asked twice.
        _ = window.hitTest(point, with: event)
        deliverTap(touch, with: event)
    }
    // A tap at a point of the screen; `window` takes it when no shown window is hit there.
    internal func injectTap(onScreenAt point: CGPoint, otherwise window: UIWindow, timestamp: TimeInterval) {
        precondition(point.x.isFinite && point.y.isFinite && timestamp.isFinite && timestamp >= 0)
        let (touch, event) = tap(at: timestamp)
        if !UIWindow.receiver(of: point, for: touch, with: event) {
            touch.position = CGPoint(x: point.x - window.frame.minX, y: point.y - window.frame.minY)
            touch.hitWindow = window
        }
        deliverTap(touch, with: event)
    }
    private func tap(at timestamp: TimeInterval) -> (UITouch, UIEvent) {
        let touch = UITouch()
        touch.count = 1
        touch.time = timestamp
        let event = UIEvent()
        event.touch = touch
        return (touch, event)
    }
    private func deliverTap(_ touch: UITouch, with event: UIEvent) {
        touch.start = touch.position
        touch.window?.beginTouch(touch, with: event)
        sendEvent(event)
        touch.currentPhase = .ended
        sendEvent(event)
    }
    package func injectDrag(points: [CGPoint], in window: UIWindow) {
        precondition(points.count >= 2 && points.allSatisfy { $0.x.isFinite && $0.y.isFinite })
        let touch = UITouch()
        touch.position = points[0]
        touch.hitWindow = window
        touch.count = 1
        let event = UIEvent()
        event.touch = touch
        touch.start = touch.position
        window.beginTouch(touch, with: event)
        sendEvent(event)
        for point in points.dropFirst().dropLast() {
            touch.move(to: point)
            touch.currentPhase = .moved
            sendEvent(event)
        }
        touch.move(to: points.last!)
        touch.currentPhase = .ended
        sendEvent(event)
    }
    open func sendAction(_ action: Selector, to target: Any?, from sender: Any?, for event: UIEvent?) -> Bool {
        let object: NSObject
        if let target {
            guard let explicitTarget = target as? NSObject, explicitTarget.responds(to: action) else {
                preconditionFailure("Unrecognized action selector")
            }
            object = explicitTarget
        } else {
            // TouchEvents Q11: begin with focus, or the responder sender when none exists.
            var candidate = UIWindow.keyWindow?.focusedResponder ?? sender as? UIResponder
            var visited = Set<ObjectIdentifier>()
            var receiver: UIResponder?
            while let current = candidate, visited.insert(ObjectIdentifier(current)).inserted {
                if current.responds(to: action) {
                    receiver = current
                    break
                }
                candidate = current.next
            }
            guard let receiver else { return false }
            object = receiver
        }
        let count = NSStringFromSelector(action).filter { $0 == ":" }.count
        switch count {
        case 0: _ = object.perform(action)
        case 1: _ = object.perform(action, with: sender)
        case 2: _ = object.perform(action, with: sender, with: event)
        default: preconditionFailure("Invalid action selector")
        }
        return true
    }
    open var applicationState: UIApplication.State { state }

    // docs/spec/UIKit/UIApplication.md.
    nonisolated open class var didEnterBackgroundNotification: NSNotification.Name { NSNotification.Name("UIApplicationDidEnterBackgroundNotification") }
    nonisolated open class var willEnterForegroundNotification: NSNotification.Name { NSNotification.Name("UIApplicationWillEnterForegroundNotification") }
    nonisolated open class var willTerminateNotification: NSNotification.Name { NSNotification.Name("UIApplicationWillTerminateNotification") }
    nonisolated open class var didReceiveMemoryWarningNotification: NSNotification.Name { NSNotification.Name("UIApplicationDidReceiveMemoryWarningNotification") }
    nonisolated open class var significantTimeChangeNotification: NSNotification.Name { NSNotification.Name("UIApplicationSignificantTimeChangeNotification") }
    nonisolated open class var protectedDataDidBecomeAvailableNotification: NSNotification.Name { nashiUnimplemented("UIApplication.protectedDataDidBecomeAvailableNotification") }
    nonisolated open class var protectedDataWillBecomeUnavailableNotification: NSNotification.Name { nashiUnimplemented("UIApplication.protectedDataWillBecomeUnavailableNotification") }
    nonisolated open class var userDidTakeScreenshotNotification: NSNotification.Name { nashiUnimplemented("UIApplication.userDidTakeScreenshotNotification") }
    nonisolated open class var backgroundRefreshStatusDidChangeNotification: NSNotification.Name { nashiUnimplemented("UIApplication.backgroundRefreshStatusDidChangeNotification") }
    nonisolated open class var openNotificationSettingsURLString: String { nashiUnimplemented("UIApplication.openNotificationSettingsURLString") }
    nonisolated open class var openDefaultApplicationsSettingsURLString: String { nashiUnimplemented("UIApplication.openDefaultApplicationsSettingsURLString") }
    public class var backgroundFetchIntervalMinimum: TimeInterval { nashiUnimplemented("UIApplication.backgroundFetchIntervalMinimum") }
    public class var backgroundFetchIntervalNever: TimeInterval { nashiUnimplemented("UIApplication.backgroundFetchIntervalNever") }
    public class var invalidInterfaceOrientationException: NSExceptionName { nashiUnimplemented("UIApplication.invalidInterfaceOrientationException") }
    public class var stateRestorationBundleVersionKey: String { nashiUnimplemented("UIApplication.stateRestorationBundleVersionKey") }
    public class var stateRestorationSystemVersionKey: String { nashiUnimplemented("UIApplication.stateRestorationSystemVersionKey") }
    public class var stateRestorationTimestampKey: String { nashiUnimplemented("UIApplication.stateRestorationTimestampKey") }
    public class var stateRestorationUserInterfaceIdiomKey: String { nashiUnimplemented("UIApplication.stateRestorationUserInterfaceIdiomKey") }
    public class var stateRestorationViewControllerStoryboardKey: String { nashiUnimplemented("UIApplication.stateRestorationViewControllerStoryboardKey") }
    open var isIdleTimerDisabled: Bool {
        get { idleTimerDisabled }
        set { idleTimerDisabled = newValue }
    }
    open var applicationSupportsShakeToEdit: Bool {
        get { nashiUnimplemented("UIApplication.applicationSupportsShakeToEdit") }
        set { nashiUnimplemented("UIApplication.applicationSupportsShakeToEdit") }
    }
    open var supportsMultipleScenes: Bool { nashiUnimplemented("UIApplication.supportsMultipleScenes") }
    open var openSessions: Set<UISceneSession> { nashiUnimplemented("UIApplication.openSessions") }
    open var isRegisteredForRemoteNotifications: Bool { nashiUnimplemented("UIApplication.isRegisteredForRemoteNotifications") }
    nonisolated open var isProtectedDataAvailable: Bool { nashiUnimplemented("UIApplication.isProtectedDataAvailable") }
    nonisolated open var backgroundTimeRemaining: TimeInterval {
        if backgroundTasks.isRemainingTimeUnknown { nashiUnimplemented("UIApplication.backgroundTimeRemaining") }
        return .greatestFiniteMagnitude
    }
    open var supportsAlternateIcons: Bool { nashiUnimplemented("UIApplication.supportsAlternateIcons") }
    open var alternateIconName: String? { nashiUnimplemented("UIApplication.alternateIconName") }
    open var preferredContentSizeCategory: UIContentSizeCategory { nashiUnimplemented("UIApplication.preferredContentSizeCategory") }
    nonisolated open func beginBackgroundTask(expirationHandler handler: (@MainActor @Sendable () -> Void)? = nil) -> UIBackgroundTaskIdentifier { backgroundTasks.begin(handler) }
    nonisolated open func beginBackgroundTask(withName taskName: String?, expirationHandler handler: (@MainActor @Sendable () -> Void)? = nil) -> UIBackgroundTaskIdentifier { backgroundTasks.begin(handler) }
    nonisolated open func endBackgroundTask(_ identifier: UIBackgroundTaskIdentifier) { backgroundTasks.end(identifier) }
    nonisolated open func isDefault(_ category: UIApplication.Category) throws -> Bool { nashiUnimplemented("UIApplication.isDefault(_:)") }
    open func setAlternateIconName(_ alternateIconName: String?, completionHandler: (@Sendable ((any Error)?) -> Void)? = nil) { nashiUnimplemented("UIApplication.setAlternateIconName(_:completionHandler:)") }
    open func setAlternateIconName(_ alternateIconName: String?) async throws { nashiUnimplemented("UIApplication.setAlternateIconName(_:)") }
    open func requestSceneSessionRefresh(_ sceneSession: UISceneSession) { nashiUnimplemented("UIApplication.requestSceneSessionRefresh(_:)") }
    open func registerForRemoteNotifications() { nashiUnimplemented("UIApplication.registerForRemoteNotifications()") }
    open func unregisterForRemoteNotifications() { nashiUnimplemented("UIApplication.unregisterForRemoteNotifications()") }
    open func extendStateRestoration() { nashiUnimplemented("UIApplication.extendStateRestoration()") }
    open func completeStateRestoration() { nashiUnimplemented("UIApplication.completeStateRestoration()") }
    open func ignoreSnapshotOnNextApplicationLaunch() { nashiUnimplemented("UIApplication.ignoreSnapshotOnNextApplicationLaunch()") }
    open func beginReceivingRemoteControlEvents() { nashiUnimplemented("UIApplication.beginReceivingRemoteControlEvents()") }
    open func endReceivingRemoteControlEvents() { nashiUnimplemented("UIApplication.endReceivingRemoteControlEvents()") }

    // Deprecated members.
    nonisolated open func canOpenURL(_ url: URL) -> Bool {
        if url.scheme == "app-settings" { return true }
        requireNobodyHandles(url, "UIApplication.canOpenURL(_:)")
        return false
    }
    open func openURL(_ url: URL) -> Bool { nashiUnimplemented("UIApplication.openURL(_:)") }
    open var applicationIconBadgeNumber: Int {
        get { nashiUnimplemented("UIApplication.applicationIconBadgeNumber") }
        set { nashiUnimplemented("UIApplication.applicationIconBadgeNumber") }
    }
    open var isNetworkActivityIndicatorVisible: Bool {
        get { nashiUnimplemented("UIApplication.isNetworkActivityIndicatorVisible") }
        set { nashiUnimplemented("UIApplication.isNetworkActivityIndicatorVisible") }
    }
    open var isStatusBarHidden: Bool {
        get { nashiUnimplemented("UIApplication.isStatusBarHidden") }
        set { nashiUnimplemented("UIApplication.isStatusBarHidden") }
    }
    open var statusBarHidden: Bool {
        get { nashiUnimplemented("UIApplication.statusBarHidden") }
        set { nashiUnimplemented("UIApplication.statusBarHidden") }
    }
    open var isIgnoringInteractionEvents: Bool { nashiUnimplemented("UIApplication.isIgnoringInteractionEvents") }
    open var keyWindow: UIWindow? { nashiUnimplemented("UIApplication.keyWindow") }
    open var statusBarFrame: CGRect { nashiUnimplemented("UIApplication.statusBarFrame") }
    open var statusBarOrientationAnimationDuration: TimeInterval { nashiUnimplemented("UIApplication.statusBarOrientationAnimationDuration") }
    open func beginIgnoringInteractionEvents() { nashiUnimplemented("UIApplication.beginIgnoringInteractionEvents()") }
    open func endIgnoringInteractionEvents() { nashiUnimplemented("UIApplication.endIgnoringInteractionEvents()") }
    open func cancelAllLocalNotifications() { nashiUnimplemented("UIApplication.cancelAllLocalNotifications()") }
    open func clearKeepAliveTimeout() { nashiUnimplemented("UIApplication.clearKeepAliveTimeout()") }
    open func setMinimumBackgroundFetchInterval(_ minimumBackgroundFetchInterval: TimeInterval) { nashiUnimplemented("UIApplication.setMinimumBackgroundFetchInterval(_:)") }
    open func setKeepAliveTimeout(_ timeout: TimeInterval, handler keepAliveHandler: (() -> Void)? = nil) -> Bool { nashiUnimplemented("UIApplication.setKeepAliveTimeout(_:handler:)") }
    open func setNewsstandIconImage(_ image: UIImage?) { nashiUnimplemented("UIApplication.setNewsstandIconImage(_:)") }
    nonisolated open class var willChangeStatusBarFrameNotification: NSNotification.Name { nashiUnimplemented("UIApplication.willChangeStatusBarFrameNotification") }
    nonisolated open class var didChangeStatusBarFrameNotification: NSNotification.Name { nashiUnimplemented("UIApplication.didChangeStatusBarFrameNotification") }
    nonisolated open class var willChangeStatusBarOrientationNotification: NSNotification.Name { nashiUnimplemented("UIApplication.willChangeStatusBarOrientationNotification") }
    nonisolated open class var didChangeStatusBarOrientationNotification: NSNotification.Name { nashiUnimplemented("UIApplication.didChangeStatusBarOrientationNotification") }
    nonisolated open class var statusBarFrameUserInfoKey: String { nashiUnimplemented("UIApplication.statusBarFrameUserInfoKey") }
    nonisolated open class var statusBarOrientationUserInfoKey: String { nashiUnimplemented("UIApplication.statusBarOrientationUserInfoKey") }

    nonisolated open class var didFinishLaunchingNotification: NSNotification.Name {
        NSNotification.Name(rawValue: "UIApplicationDidFinishLaunchingNotification")
    }
    nonisolated open class var didBecomeActiveNotification: NSNotification.Name {
        NSNotification.Name(rawValue: "UIApplicationDidBecomeActiveNotification")
    }

    // Documented sequence D6–D12, docs/spec/UIKit/AppLaunch.md.
    fileprivate static func launchSceneApplication(delegate: any UIApplicationDelegate, window: @escaping @MainActor (UIWindowScene) -> UIWindow) -> Never {
        let application = UIApplication()
        instance = application
        application.state = .background
        application.sceneWindowFactory = window
        application.launch(delegate)
    }

    fileprivate func launch(_ delegate: any UIApplicationDelegate) -> Never {
        retainedDelegate = delegate
        self.delegate = delegate
        UIView.servesAccessibility = SessionTransport.isRequested
        let usesScenes = sceneWindowFactory != nil || Bundle.main.object(forInfoDictionaryKey: "UIApplicationSceneManifest") != nil
            || delegate.responds(to: #selector(UIApplicationDelegate.application(_:configurationForConnecting:options:)))
        self.usesScenes = usesScenes
        if !usesScenes {
            createImplicitScene()
            windowScene?.activationState = .foregroundInactive
            state = .inactive
        }
        _ = delegate.application?(self, willFinishLaunchingWithOptions: nil)
        // The older method stands in only where the one with the options is missing.
        if delegate.responds(to: #selector(UIApplicationDelegate.application(_:didFinishLaunchingWithOptions:))) {
            _ = delegate.application?(self, didFinishLaunchingWithOptions: nil)
        } else {
            delegate.applicationDidFinishLaunching?(self)
        }
        NotificationCenter.default.post(name: Self.didFinishLaunchingNotification, object: self)
        RunLoop.main.perform { [self] in
            MainActor.assumeIsolated {
                if usesScenes {
                    connectScene(delegate, window: sceneWindowFactory)
                } else {
                    windowScene?.activationState = .foregroundActive
                    state = .active
                    delegate.applicationDidBecomeActive?(self)
                    NotificationCenter.default.post(name: Self.didBecomeActiveNotification, object: self)
                }
            }
        }
        startSessionRequests()
        let port = Port()
        RunLoop.main.add(port, forMode: .default)
        while true { RunLoop.main.run() }
    }

    private func createImplicitScene() {
        let configuration = UISceneConfiguration(name: nil, sessionRole: .windowApplication)
        let scene = UIWindowScene(session: UISceneSession(configuration: configuration), connectionOptions: UIScene.ConnectionOptions())
        connectedScenes.insert(scene)
    }

    internal func connectScene(_ delegate: any UIApplicationDelegate, window: (@MainActor (UIWindowScene) -> UIWindow)? = nil) {
        let role = UISceneSession.Role.windowApplication
        let entry = UISceneConfiguration.manifestConfigurations(for: role).first
        let session = UISceneSession(configuration: UISceneConfiguration(entry: entry, role: role))
        let options = UIScene.ConnectionOptions()
        if let configuration = delegate.application?(self, configurationForConnecting: session, options: options) {
            session.storedConfiguration = configuration.copyConfiguration()
        }
        let configuration = session.configuration
        let scene: UIScene
        if configuration.sceneClass == nil || configuration.sceneClass == UIWindowScene.self {
            scene = UIWindowScene(session: session, connectionOptions: options)
        } else if configuration.sceneClass == UIScene.self {
            scene = UIScene(session: session, connectionOptions: options)
        } else {
            nashiUnimplemented("UISceneConfiguration.sceneClass")
        }
        if let delegateClass = configuration.delegateClass {
            guard let type = delegateClass as? NSObject.Type,
                  let sceneDelegate = type.init() as? UISceneDelegate else {
                preconditionFailure("Invalid scene delegate class")
            }
            scene.delegate = sceneDelegate
        }
        connectedScenes.insert(scene)
        // The session does not give its scene until the connection is announced.
        session.scene = nil
        if let window {
            guard let windowScene = scene as? UIWindowScene else {
                preconditionFailure("SwiftUI requires a window scene")
            }
            let created = window(windowScene)
            sceneWindow = created
            let setter = #selector(setter: UIWindowSceneDelegate.window)
            if let delegate = scene.delegate as? (NSObject & UIWindowSceneDelegate), delegate.responds(to: setter) {
                _ = delegate.perform(setter, with: created)
            }
            created.makeKeyAndVisible()
        }
        scene.delegate?.scene?(scene, willConnectTo: session, options: options)
        NotificationCenter.default.post(name: UIScene.willConnectNotification, object: scene)
        session.scene = scene
        scene.delegate?.sceneWillEnterForeground?(scene)
        NotificationCenter.default.post(name: UIScene.willEnterForegroundNotification, object: scene)
        scene.activationState = .foregroundInactive
        state = .inactive
        UIWindow.completePendingAppearances()
        setSceneActive(true)
    }

    package func setSceneActive(_ active: Bool) {
        guard let scene = connectedScenes.first else { return }
        let target: UIScene.ActivationState = active ? .foregroundActive : .foregroundInactive
        guard scene.activationState != target else { return }
        if active {
            scene.activationState = target
            scene.delegate?.sceneDidBecomeActive?(scene)
            NotificationCenter.default.post(name: UIScene.didActivateNotification, object: scene)
            state = .active
            NotificationCenter.default.post(name: Self.didBecomeActiveNotification, object: self)
        } else {
            scene.delegate?.sceneWillResignActive?(scene)
            NotificationCenter.default.post(name: UIScene.willDeactivateNotification, object: scene)
            scene.activationState = target
            NotificationCenter.default.post(name: Self.willResignActiveNotification, object: self)
            state = .inactive
        }
    }

    private func startSessionRequests() {
        do {
            guard let transport = try SessionTransport(response: { request in
                MainActor.assumeIsolated { sessionSnapshotResponse(request) }
            }) else { return }
            let source = DispatchSource.makeReadSource(fileDescriptor: transport.listener, queue: .main)
            source.setEventHandler {
                do {
                    try transport.serveNextRequest()
                } catch {
                    fatalError("Session request failed: \(error)")
                }
            }
            sessionRequests = source
            let live = SessionLive(picture: { sessionPicture() }, deliver: { sessionTouches.deliver($0) })
            sessionLive = live
            transport.drivesClock = true
            UIWindow.sessionDidCommit = { [weak live] in live?.pictureMayHaveChanged() }
            transport.live = { connection in MainActor.assumeIsolated { live.add(connection) } }
            source.resume()
        } catch {
            fatalError("Session server failed: \(error)")
        }
    }
}

/// The launch options dictionary of the delegate's `@objc` methods needs a key that bridges.
extension UIApplication.LaunchOptionsKey: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSString

    public func _bridgeToObjectiveC() -> NSString {
        rawValue as NSString
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSString, result: inout UIApplication.LaunchOptionsKey?) {
        result = Self(rawValue: source as String)
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSString, result: inout UIApplication.LaunchOptionsKey?) -> Bool {
        result = Self(rawValue: source as String)
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSString?) -> UIApplication.LaunchOptionsKey {
        Self(rawValue: source.map { $0 as String } ?? "")
    }
}

@MainActor
@objc(UIApplicationDelegate)
public protocol UIApplicationDelegate: NSObjectProtocol {
    @objc(application:willFinishLaunchingWithOptions:)
    optional func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool

    @objc(application:didFinishLaunchingWithOptions:)
    optional func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool

    @objc(applicationDidBecomeActive:)
    optional func applicationDidBecomeActive(_ application: UIApplication)

    @objc(application:supportedInterfaceOrientationsForWindow:)
    optional func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask

    @objc(application:configurationForConnectingSceneSession:options:)
    optional func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration

    // Requirements of docs/spec/UIKit/UIApplication.md. A requirement has no body.
    @objc(applicationDidFinishLaunching:)
    optional func applicationDidFinishLaunching(_ application: UIApplication)

    @objc(applicationWillResignActive:)
    optional func applicationWillResignActive(_ application: UIApplication)

    @objc(applicationDidEnterBackground:)
    optional func applicationDidEnterBackground(_ application: UIApplication)

    @objc(applicationWillEnterForeground:)
    optional func applicationWillEnterForeground(_ application: UIApplication)

    @objc(applicationWillTerminate:)
    optional func applicationWillTerminate(_ application: UIApplication)

    @objc(applicationProtectedDataDidBecomeAvailable:)
    optional func applicationProtectedDataDidBecomeAvailable(_ application: UIApplication)

    @objc(applicationProtectedDataWillBecomeUnavailable:)
    optional func applicationProtectedDataWillBecomeUnavailable(_ application: UIApplication)

    @objc(applicationDidReceiveMemoryWarning:)
    optional func applicationDidReceiveMemoryWarning(_ application: UIApplication)

    @objc(applicationSignificantTimeChange:)
    optional func applicationSignificantTimeChange(_ application: UIApplication)

    @objc(applicationShouldRequestHealthAuthorization:)
    optional func applicationShouldRequestHealthAuthorization(_ application: UIApplication)

    @objc(applicationShouldAutomaticallyLocalizeKeyCommands:)
    optional func applicationShouldAutomaticallyLocalizeKeyCommands(_ application: UIApplication) -> Bool

    @objc(application:didDiscardSceneSessions:)
    optional func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>)

    @objc(application:shouldSaveSecureApplicationState:)
    optional func application(_ application: UIApplication, shouldSaveSecureApplicationState coder: NSCoder) -> Bool

    @objc(application:shouldRestoreSecureApplicationState:)
    optional func application(_ application: UIApplication, shouldRestoreSecureApplicationState coder: NSCoder) -> Bool

    @objc(application:shouldSaveApplicationState:)
    optional func application(_ application: UIApplication, shouldSaveApplicationState coder: NSCoder) -> Bool

    @objc(application:shouldRestoreApplicationState:)
    optional func application(_ application: UIApplication, shouldRestoreApplicationState coder: NSCoder) -> Bool

    @objc(application:viewControllerWithRestorationIdentifierPath:coder:)
    optional func application(_ application: UIApplication, viewControllerWithRestorationIdentifierPath identifierComponents: [String], coder: NSCoder) -> UIViewController?

    @objc(application:willEncodeRestorableStateWithCoder:)
    optional func application(_ application: UIApplication, willEncodeRestorableStateWith coder: NSCoder)

    @objc(application:didDecodeRestorableStateWithCoder:)
    optional func application(_ application: UIApplication, didDecodeRestorableStateWith coder: NSCoder)

    @objc(application:handleEventsForBackgroundURLSession:completionHandler:)
    optional func application(_ application: UIApplication, handleEventsForBackgroundURLSession identifier: String, completionHandler: @escaping () -> Void)

    @objc(application:didRegisterForRemoteNotificationsWithDeviceToken:)
    optional func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data)

    @objc(application:didFailToRegisterForRemoteNotificationsWithError:)
    optional func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: any Error)

    @objc(application:didReceiveRemoteNotification:)
    optional func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any])

    @objc(application:handleActionWithIdentifier:forRemoteNotification:completionHandler:)
    optional func application(_ application: UIApplication, handleActionWithIdentifier identifier: String?, forRemoteNotification userInfo: [AnyHashable: Any], completionHandler: @escaping () -> Void)

    @objc(application:handleActionWithIdentifier:forRemoteNotification:withResponseInfo:completionHandler:)
    optional func application(_ application: UIApplication, handleActionWithIdentifier identifier: String?, forRemoteNotification userInfo: [AnyHashable: Any], withResponseInfo responseInfo: [AnyHashable: Any], completionHandler: @escaping () -> Void)

    @objc(application:handleWatchKitExtensionRequest:reply:)
    optional func application(_ application: UIApplication, handleWatchKitExtensionRequest userInfo: [AnyHashable: Any]?, reply: @escaping ([AnyHashable: Any]?) -> Void)

    @objc(application:shouldAllowExtensionPointIdentifier:)
    optional func application(_ application: UIApplication, shouldAllowExtensionPointIdentifier extensionPointIdentifier: UIApplication.ExtensionPointIdentifier) -> Bool

    @objc(application:handleOpenURL:)
    optional func application(_ application: UIApplication, handleOpen url: URL) -> Bool

    @objc(application:openURL:sourceApplication:annotation:)
    optional func application(_ application: UIApplication, open url: URL, sourceApplication: String?, annotation: Any) -> Bool

    @objc(application:openURL:options:)
    optional func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any]) -> Bool

    @objc(application:willChangeStatusBarFrame:)
    optional func application(_ application: UIApplication, willChangeStatusBarFrame newStatusBarFrame: CGRect)

    @objc(application:didChangeStatusBarFrame:)
    optional func application(_ application: UIApplication, didChangeStatusBarFrame oldStatusBarFrame: CGRect)

    @objc(application:willContinueUserActivityWithType:)
    optional func application(_ application: UIApplication, willContinueUserActivityWithType userActivityType: String) -> Bool

    @objc(application:didUpdateUserActivity:)
    optional func application(_ application: UIApplication, didUpdate userActivity: NSUserActivity)

    @objc(application:didFailToContinueUserActivityWithType:error:)
    optional func application(_ application: UIApplication, didFailToContinueUserActivityWithType userActivityType: String, error: any Error)

    @objc optional var window: UIWindow? { get set }
}

extension UIApplicationDelegate {
    @MainActor @preconcurrency
    public static func main() {
        _ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(Self.self))
    }
}
