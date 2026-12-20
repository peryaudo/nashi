// SPDX-License-Identifier: Apache-2.0

// Scenes, their sessions, configurations and delegates (docs/spec/UIKit/SceneLifecycle.md).
import Foundation
internal import NashiRuntime

@MainActor
@objc(UIScene)
open class UIScene: UIResponder {
    @MainActor
    @objc(UISceneConnectionOptions)
    open class ConnectionOptions: NSObject {}

    @frozen public struct ActivationState: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public init?(rawValue: Int) { nashiUnimplemented("UIScene.ActivationState.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UIScene.ActivationState.rawValue") }
        public static var unattached: Self { nashiUnimplemented("UIScene.ActivationState.unattached") }
        public static var foregroundInactive: Self { nashiUnimplemented("UIScene.ActivationState.foregroundInactive") }
        public static var foregroundActive: Self { nashiUnimplemented("UIScene.ActivationState.foregroundActive") }
        public static var background: Self { nashiUnimplemented("UIScene.ActivationState.background") }
    }

    nonisolated public class var willConnectNotification: NSNotification.Name { nashiUnimplemented("UIScene.willConnectNotification") }
    nonisolated public class var willEnterForegroundNotification: NSNotification.Name { nashiUnimplemented("UIScene.willEnterForegroundNotification") }
    nonisolated public class var didActivateNotification: NSNotification.Name { nashiUnimplemented("UIScene.didActivateNotification") }
    nonisolated public class var willDeactivateNotification: NSNotification.Name { nashiUnimplemented("UIScene.willDeactivateNotification") }

    @objc(initWithSession:connectionOptions:)
    public init(session: UISceneSession, connectionOptions: UIScene.ConnectionOptions) { nashiUnimplemented("UIScene.init(session:connectionOptions:)") }

    open var session: UISceneSession { nashiUnimplemented("UIScene.session") }
    open var delegate: (any UISceneDelegate)? {
        get { nashiUnimplemented("UIScene.delegate") }
        set { nashiUnimplemented("UIScene.delegate") }
    }
    open var activationState: ActivationState { nashiUnimplemented("UIScene.activationState") }
}

@MainActor
@objc(UIWindowScene)
open class UIWindowScene: UIScene {
    open var windows: [UIWindow] { nashiUnimplemented("UIWindowScene.windows") }
    open var keyWindow: UIWindow? { nashiUnimplemented("UIWindowScene.keyWindow") }
    open var screen: UIScreen { nashiUnimplemented("UIWindowScene.screen") }
    open override var next: UIResponder? { nashiUnimplemented("UIWindowScene.next") }
}

@MainActor
@objc(UISceneSession)
open class UISceneSession: NSObject {
    public struct Role: RawRepresentable, Hashable, Sendable {
        private let storage: String
        public init(rawValue: String) { nashiUnimplemented("UISceneSession.Role.init(rawValue:)") }
        public var rawValue: String { nashiUnimplemented("UISceneSession.Role.rawValue") }
        public static var windowApplication: Role { nashiUnimplemented("UISceneSession.Role.windowApplication") }
    }

    open var role: Role { nashiUnimplemented("UISceneSession.role") }
    open var scene: UIScene? { nashiUnimplemented("UISceneSession.scene") }
    open var configuration: UISceneConfiguration { nashiUnimplemented("UISceneSession.configuration") }
}

@MainActor
@objc(UISceneConfiguration)
open class UISceneConfiguration: NSObject {
    public init(name: String?, sessionRole: UISceneSession.Role) { nashiUnimplemented("UISceneConfiguration.init(name:sessionRole:)") }
    open var name: String? { nashiUnimplemented("UISceneConfiguration.name") }
    open var role: UISceneSession.Role { nashiUnimplemented("UISceneConfiguration.role") }
    open var sceneClass: AnyClass? {
        get { nashiUnimplemented("UISceneConfiguration.sceneClass") }
        set { nashiUnimplemented("UISceneConfiguration.sceneClass") }
    }
    open var delegateClass: AnyClass? {
        get { nashiUnimplemented("UISceneConfiguration.delegateClass") }
        set { nashiUnimplemented("UISceneConfiguration.delegateClass") }
    }
}

@MainActor
@objc(UISceneDelegate)
public protocol UISceneDelegate: NSObjectProtocol {
    @objc(scene:willConnectToSession:options:)
    optional func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions)

    @objc(sceneWillEnterForeground:)
    optional func sceneWillEnterForeground(_ scene: UIScene)

    @objc(sceneDidBecomeActive:)
    optional func sceneDidBecomeActive(_ scene: UIScene)

    @objc(sceneWillResignActive:)
    optional func sceneWillResignActive(_ scene: UIScene)
}

@MainActor
@objc(UIWindowSceneDelegate)
public protocol UIWindowSceneDelegate: UISceneDelegate {
    @objc optional var window: UIWindow? { get set }
}
