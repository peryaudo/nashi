// SPDX-License-Identifier: Apache-2.0

// Declaration-only surface from docs/spec/UIKit/FirstAppInventory.md,
// UIImage.md and UIGraphicsImageRenderer.md. Runtime behavior belongs to those areas.
import Foundation
import CoreGraphics
internal import NashiRuntime

@frozen public enum UIBackgroundFetchResult: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    case newData, noData, failed

    public init?(rawValue: UInt) { nashiUnimplemented("UIBackgroundFetchResult.init(rawValue:)") }
    public var rawValue: UInt { nashiUnimplemented("UIBackgroundFetchResult.rawValue") }
}

@MainActor
@objc(UIFeedbackGenerator)
open class UIFeedbackGenerator: NSObject {
    public override init() { nashiUnimplemented("UIFeedbackGenerator.init()") }
}

@MainActor
@objc(UIImpactFeedbackGenerator)
open class UIImpactFeedbackGenerator: UIFeedbackGenerator {
    @frozen public enum FeedbackStyle: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case light, medium, heavy, soft, rigid

        public init?(rawValue: Int) { nashiUnimplemented("UIImpactFeedbackGenerator.FeedbackStyle.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UIImpactFeedbackGenerator.FeedbackStyle.rawValue") }
    }

    public init(style: FeedbackStyle) { nashiUnimplemented("UIImpactFeedbackGenerator.init(style:)") }
    open func impactOccurred() { nashiUnimplemented("UIImpactFeedbackGenerator.impactOccurred()") }
}

@MainActor
@objc(UINotificationFeedbackGenerator)
open class UINotificationFeedbackGenerator: UIFeedbackGenerator {
    @frozen public enum FeedbackType: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case success, warning, error

        public init?(rawValue: Int) { nashiUnimplemented("UINotificationFeedbackGenerator.FeedbackType.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UINotificationFeedbackGenerator.FeedbackType.rawValue") }
    }

    public override init() { nashiUnimplemented("UINotificationFeedbackGenerator.init()") }
    open func notificationOccurred(_ notificationType: FeedbackType) { nashiUnimplemented("UINotificationFeedbackGenerator.notificationOccurred(_:)") }
}

@MainActor
@objc(UIScene)
open class UIScene: UIResponder {
    @MainActor
    @objc(UISceneConnectionOptions)
    open class ConnectionOptions: NSObject {}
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
}

@MainActor
@objc(UISceneConfiguration)
open class UISceneConfiguration: NSObject {
    public init(name: String?, sessionRole: UISceneSession.Role) { nashiUnimplemented("UISceneConfiguration.init(name:sessionRole:)") }
    open var delegateClass: AnyClass? {
        get { nashiUnimplemented("UISceneConfiguration.delegateClass") }
        set { nashiUnimplemented("UISceneConfiguration.delegateClass") }
    }
}

@MainActor
@objc(UISceneDelegate)
public protocol UISceneDelegate: NSObjectProtocol {}

@MainActor
@objc(UIWindowSceneDelegate)
public protocol UIWindowSceneDelegate: UISceneDelegate {}

@MainActor
@objc(UIOpenURLContext)
open class UIOpenURLContext: NSObject {
    open var url: URL { nashiUnimplemented("UIOpenURLContext.url") }
}

@objc(UIImage)
open class UIImage: NSObject, @unchecked Sendable {
    public override init() { nashiUnimplemented("UIImage.init()") }
    public init?(data: Data) { nashiUnimplemented("UIImage.init(data:)") }
}

@objc(UIGraphicsRenderer)
open class UIGraphicsRenderer: NSObject {}

@objc(UIGraphicsRendererContext)
open class UIGraphicsRendererContext: NSObject {}

@objc(UIGraphicsImageRendererContext)
open class UIGraphicsImageRendererContext: UIGraphicsRendererContext {}

@objc(UIGraphicsImageRenderer)
open class UIGraphicsImageRenderer: UIGraphicsRenderer {
    public convenience init(size: CGSize) { nashiUnimplemented("UIGraphicsImageRenderer.init(size:)") }
    open func image(actions: (UIGraphicsImageRendererContext) -> Void) -> UIImage { nashiUnimplemented("UIGraphicsImageRenderer.image(actions:)") }
}

public func UIImageWriteToSavedPhotosAlbum(_ image: UIImage, _ completionTarget: Any?, _ completionSelector: Selector?, _ contextInfo: UnsafeMutableRawPointer?) {
    nashiUnimplemented("UIImageWriteToSavedPhotosAlbum(_:_:_:_:)")
}
