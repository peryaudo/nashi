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
        public init?(rawValue: Int) { self.rawValue = rawValue }
        public let rawValue: Int
        public static let unattached = Self(rawValue: -1)!
        public static let foregroundInactive = Self(rawValue: 1)!
        public static let foregroundActive = Self(rawValue: 0)!
        public static let background = Self(rawValue: 2)!
    }

    nonisolated public class var willConnectNotification: NSNotification.Name { .init("UISceneWillConnectNotification") }
    nonisolated public class var willEnterForegroundNotification: NSNotification.Name { .init("UISceneWillEnterForegroundNotification") }
    nonisolated public class var didEnterBackgroundNotification: NSNotification.Name { .init("UISceneDidEnterBackgroundNotification") }
    nonisolated public class var didActivateNotification: NSNotification.Name { .init("UISceneDidActivateNotification") }
    nonisolated public class var willDeactivateNotification: NSNotification.Name { .init("UISceneWillDeactivateNotification") }

    @objc(initWithSession:connectionOptions:)
    public init(session: UISceneSession, connectionOptions: UIScene.ConnectionOptions) {
        self.session = session
        super.init()
        session.scene = self
    }

    open private(set) var session: UISceneSession
    open var delegate: (any UISceneDelegate)?
    open internal(set) var activationState: ActivationState = .unattached
}

@MainActor
@objc(UIWindowScene)
open class UIWindowScene: UIScene {
    private final class WindowReference {
        weak var value: UIWindow?
        init(_ value: UIWindow) { self.value = value }
    }
    private var members: [WindowReference] = []
    private var keyHistory: [WindowReference] = []
    private var visibilityHistory: [WindowReference] = []
    open var windows: [UIWindow] { members.compactMap(\.value) }
    open var keyWindow: UIWindow? { windows.first(where: \.isKeyWindow) }
    open var screen: UIScreen { .main }
    open override var next: UIResponder? { UIApplication.shared }

    internal func addWindow(_ window: UIWindow) {
        members.removeAll { $0.value == nil }
        members.append(WindowReference(window))
        if !window.isHidden { rememberShownWindow(window) }
    }

    internal func removeWindow(_ window: UIWindow) {
        members.removeAll { $0.value == nil || $0.value === window }
        keyHistory.removeAll { $0.value == nil || $0.value === window }
        visibilityHistory.removeAll { $0.value == nil || $0.value === window }
    }

    internal func rememberKeyWindow(_ window: UIWindow) {
        keyHistory.removeAll { $0.value == nil || $0.value === window }
        keyHistory.append(WindowReference(window))
    }

    internal func rememberShownWindow(_ window: UIWindow) {
        visibilityHistory.removeAll { $0.value == nil || $0.value === window }
        visibilityHistory.append(WindowReference(window))
    }

    internal func restoreKeyWindow() {
        // SceneLifecycle Q12: fallback can disagree with membership order.
        let history = keyHistory.reversed().compactMap(\.value)
        let remaining = visibilityHistory.reversed().compactMap(\.value).filter { window in !history.contains { $0 === window } }
        (history + remaining).first { !$0.isHidden && $0.canBecomeKey }?.makeKey()
    }
}

@MainActor
@objc(UISceneSession)
open class UISceneSession: NSObject {
    public struct Role: RawRepresentable, Hashable, Sendable {
        public init(rawValue: String) { self.rawValue = rawValue }
        public let rawValue: String
        public static let windowApplication = Role(rawValue: "UIWindowSceneSessionRoleApplication")
    }

    internal init(configuration: UISceneConfiguration) {
        storedConfiguration = configuration.copyConfiguration()
        super.init()
    }

    internal var storedConfiguration: UISceneConfiguration
    open var role: Role { storedConfiguration.role }
    open internal(set) weak var scene: UIScene?
    open var configuration: UISceneConfiguration { storedConfiguration.copyConfiguration() }
}

@MainActor
@objc(UISceneConfiguration)
open class UISceneConfiguration: NSObject {
    private let configurationName: String?
    public init(name: String?, sessionRole: UISceneSession.Role) {
        let configurations = Self.manifestConfigurations(for: sessionRole)
        let entry = configurations.first { ($0["UISceneConfigurationName"] as? String) == name }
        configurationName = entry?["UISceneConfigurationName"] as? String
        role = sessionRole
        super.init()
        applyClasses(from: entry)
    }

    internal init(entry: [String: Any]?, role: UISceneSession.Role) {
        configurationName = entry?["UISceneConfigurationName"] as? String
        self.role = role
        super.init()
        applyClasses(from: entry)
    }

    private func applyClasses(from entry: [String: Any]?) {
        if let className = entry?["UISceneClassName"] as? String { sceneClass = Self.resolveClass(className) }
        if let className = entry?["UISceneDelegateClassName"] as? String { delegateClass = Self.resolveClass(className) }
    }

    private static func resolveClass(_ name: String) -> AnyClass? {
        NSClassFromString(name) ?? (_typeByName(name) as? AnyClass)
    }

    internal static func manifestConfigurations(for role: UISceneSession.Role) -> [[String: Any]] {
        let manifest = Bundle.main.object(forInfoDictionaryKey: "UIApplicationSceneManifest") as? [String: Any]
        let configurations = manifest?["UISceneConfigurations"] as? [String: Any]
        return configurations?[role.rawValue] as? [[String: Any]] ?? []
    }

    internal func copyConfiguration() -> UISceneConfiguration {
        let copy = UISceneConfiguration(entry: name.map { ["UISceneConfigurationName": $0] }, role: role)
        copy.sceneClass = sceneClass
        copy.delegateClass = delegateClass
        return copy
    }

    open var name: String? { configurationName }
    open private(set) var role: UISceneSession.Role
    open var sceneClass: AnyClass?
    open var delegateClass: AnyClass?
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
