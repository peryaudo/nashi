// SPDX-License-Identifier: Apache-2.0

// The application object, its delegate and the entry point (docs/spec/UIKit/AppLaunch.md).
import Foundation
import Dispatch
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
        let object = delegateType == principal ? application : delegateType.init()
        guard let delegate = object as? UIApplicationDelegate else {
            preconditionFailure("Invalid application delegate")
        }
        application.launch(delegate)
    }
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

    fileprivate static var instance = UIApplication()
    private var retainedDelegate: (any UIApplicationDelegate)?
    private var state: State = .inactive
    private var sessionRequests: DispatchSourceRead?

    open class var shared: UIApplication { instance }
    open unowned(unsafe) var delegate: (any UIApplicationDelegate)?
    open func sendEvent(_ event: UIEvent) { nashiUnimplemented("UIApplication.sendEvent(_:)") }
    open func sendAction(_ action: Selector, to target: Any?, from sender: Any?, for event: UIEvent?) -> Bool { nashiUnimplemented("UIApplication.sendAction(_:to:from:for:)") }
    open var applicationState: UIApplication.State { state }

    nonisolated open class var didFinishLaunchingNotification: NSNotification.Name {
        NSNotification.Name(rawValue: "UIApplicationDidFinishLaunchingNotification")
    }
    nonisolated open class var didBecomeActiveNotification: NSNotification.Name {
        NSNotification.Name(rawValue: "UIApplicationDidBecomeActiveNotification")
    }

    // Documented sequence D6–D12, docs/spec/UIKit/AppLaunch.md.
    fileprivate func launch(_ delegate: any UIApplicationDelegate) -> Never {
        retainedDelegate = delegate
        self.delegate = delegate
        _ = delegate.application?(self, willFinishLaunchingWithOptions: [:])
        _ = delegate.application?(self, didFinishLaunchingWithOptions: [:])
        NotificationCenter.default.post(name: Self.didFinishLaunchingNotification, object: self)
        RunLoop.main.perform { [self] in
            MainActor.assumeIsolated {
                state = .active
                delegate.applicationDidBecomeActive?(self)
                NotificationCenter.default.post(name: Self.didBecomeActiveNotification, object: self)
            }
        }
        startSessionRequests()
        let port = Port()
        RunLoop.main.add(port, forMode: .default)
        while true { RunLoop.main.run() }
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

    @objc optional var window: UIWindow? { get set }
}

extension UIApplicationDelegate {
    @MainActor @preconcurrency
    public static func main() {
        _ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(Self.self))
    }
}
