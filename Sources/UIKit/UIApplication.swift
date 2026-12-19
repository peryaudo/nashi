// SPDX-License-Identifier: Apache-2.0

// The application object, its delegate and the entry point (docs/spec/UIKit/AppLaunch.md).
import Foundation
internal import NashiRuntime

public func UIApplicationMain(
    _ argc: Int32,
    _ argv: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>,
    _ principalClassName: String?,
    _ delegateClassName: String?
) -> Int32 {
    nashiUnimplemented("UIApplicationMain(_:_:_:_:)")
}

@MainActor
@objc(UIApplication)
open class UIApplication: UIResponder {
    public enum State: Int, Sendable {
        case active
        case inactive
        case background
    }

    public struct LaunchOptionsKey: Hashable, RawRepresentable, Sendable {
        public init(rawValue: String) { nashiUnimplemented("UIApplication.LaunchOptionsKey.init(rawValue:)") }
        public var rawValue: String { nashiUnimplemented("UIApplication.LaunchOptionsKey.rawValue") }
    }

    open class var shared: UIApplication { nashiUnimplemented("UIApplication.shared") }
    open var delegate: (any UIApplicationDelegate)? {
        get { nashiUnimplemented("UIApplication.delegate") }
        set { nashiUnimplemented("UIApplication.delegate") }
    }
    open var applicationState: UIApplication.State { nashiUnimplemented("UIApplication.applicationState") }

    nonisolated open class var didFinishLaunchingNotification: NSNotification.Name {
        nashiUnimplemented("UIApplication.didFinishLaunchingNotification")
    }
    nonisolated open class var didBecomeActiveNotification: NSNotification.Name {
        nashiUnimplemented("UIApplication.didBecomeActiveNotification")
    }
}

/// The launch options dictionary of the delegate's `@objc` methods needs a key that bridges.
extension UIApplication.LaunchOptionsKey: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSString

    public func _bridgeToObjectiveC() -> NSString {
        nashiUnimplemented("UIApplication.LaunchOptionsKey._bridgeToObjectiveC()")
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSString, result: inout UIApplication.LaunchOptionsKey?) {
        nashiUnimplemented("UIApplication.LaunchOptionsKey._forceBridgeFromObjectiveC(_:result:)")
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSString, result: inout UIApplication.LaunchOptionsKey?) -> Bool {
        nashiUnimplemented("UIApplication.LaunchOptionsKey._conditionallyBridgeFromObjectiveC(_:result:)")
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSString?) -> UIApplication.LaunchOptionsKey {
        nashiUnimplemented("UIApplication.LaunchOptionsKey._unconditionallyBridgeFromObjectiveC(_:)")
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
    public static func main() { nashiUnimplemented("UIApplicationDelegate.main()") }
}
