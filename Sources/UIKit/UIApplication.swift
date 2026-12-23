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
    MainActor.assumeIsolated {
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
        private let storage: String
        public init(rawValue: String) { nashiUnimplemented("UIApplication.OpenExternalURLOptionsKey.init(rawValue:)") }
        public var rawValue: String { nashiUnimplemented("UIApplication.OpenExternalURLOptionsKey.rawValue") }
        public static var universalLinksOnly: Self { nashiUnimplemented("UIApplication.OpenExternalURLOptionsKey.universalLinksOnly") }
        public static var eventAttribution: Self { nashiUnimplemented("UIApplication.OpenExternalURLOptionsKey.eventAttribution") }
    }

    nonisolated public class var openSettingsURLString: String { nashiUnimplemented("UIApplication.openSettingsURLString") }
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
        nashiUnimplemented("UIApplication.open(_:options:completionHandler:)")
    }
    open func open(_ url: URL, options: [OpenExternalURLOptionsKey: Any] = [:]) async -> Bool {
        nashiUnimplemented("UIApplication.open(_:options:)")
    }

    fileprivate static var instance: UIApplication = {
        let application = UIApplication()
        application.createImplicitScene()
        return application
    }()
    private var retainedDelegate: (any UIApplicationDelegate)?
    fileprivate var state: State = .inactive
    private var sceneWindow: UIWindow?
    private var sceneWindowFactory: (@MainActor (UIWindowScene) -> UIWindow)?
    private var sessionRequests: DispatchSourceRead?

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
        window.beginTouch(touch, with: event)
        sendEvent(event)
        for point in points.dropFirst().dropLast() {
            touch.position = point
            touch.currentPhase = .moved
            sendEvent(event)
        }
        touch.position = points.last!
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
        if !usesScenes {
            createImplicitScene()
            windowScene?.activationState = .foregroundInactive
            state = .inactive
        }
        _ = delegate.application?(self, willFinishLaunchingWithOptions: nil)
        _ = delegate.application?(self, didFinishLaunchingWithOptions: nil)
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

    @objc(application:configurationForConnectingSceneSession:options:)
    optional func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration

    @objc optional var window: UIWindow? { get set }
}

extension UIApplicationDelegate {
    @MainActor @preconcurrency
    public static func main() {
        _ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(Self.self))
    }
}
