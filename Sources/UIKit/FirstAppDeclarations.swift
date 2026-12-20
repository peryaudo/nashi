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
    @MainActor @preconcurrency public override init() { nashiUnimplemented("UIFeedbackGenerator.init()") }
}

@MainActor
@objc(UIImpactFeedbackGenerator)
open class UIImpactFeedbackGenerator: UIFeedbackGenerator {
    @frozen public enum FeedbackStyle: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case light, medium, heavy, soft, rigid

        public init?(rawValue: Int) { nashiUnimplemented("UIImpactFeedbackGenerator.FeedbackStyle.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UIImpactFeedbackGenerator.FeedbackStyle.rawValue") }
    }

    @MainActor @preconcurrency public init(style: FeedbackStyle) { nashiUnimplemented("UIImpactFeedbackGenerator.init(style:)") }
    @MainActor @preconcurrency open func impactOccurred() { nashiUnimplemented("UIImpactFeedbackGenerator.impactOccurred()") }
}

@MainActor
@objc(UINotificationFeedbackGenerator)
open class UINotificationFeedbackGenerator: UIFeedbackGenerator {
    @frozen public enum FeedbackType: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case success, warning, error

        public init?(rawValue: Int) { nashiUnimplemented("UINotificationFeedbackGenerator.FeedbackType.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UINotificationFeedbackGenerator.FeedbackType.rawValue") }
    }

    @MainActor @preconcurrency public override init() { nashiUnimplemented("UINotificationFeedbackGenerator.init()") }
    @MainActor @preconcurrency open func notificationOccurred(_ notificationType: FeedbackType) { nashiUnimplemented("UINotificationFeedbackGenerator.notificationOccurred(_:)") }
}

@MainActor
@objc(UIOpenURLContext)
open class UIOpenURLContext: NSObject {
    open var url: URL { nashiUnimplemented("UIOpenURLContext.url") }
}

@objc(UIGraphicsRenderer)
open class UIGraphicsRenderer: NSObject {}

@objc(UIGraphicsRendererContext)
open class UIGraphicsRendererContext: NSObject {
    open var cgContext: CGContext { nashiUnimplemented("UIGraphicsRendererContext.cgContext") }
}

@objc(UIGraphicsImageRendererContext)
open class UIGraphicsImageRendererContext: UIGraphicsRendererContext {}

@objc(UIGraphicsRendererFormat)
open class UIGraphicsRendererFormat: NSObject {
    // UIGraphicsImageRenderer memo U1 and UIImage memo U49: standalone formats have zero bounds.
    open var bounds: CGRect { .zero }
}

@objc(UIGraphicsImageRendererFormat)
open class UIGraphicsImageRendererFormat: UIGraphicsRendererFormat {
    // UIGraphicsImageRenderer memo U2 records an open raw-value domain.
    @frozen public struct Range: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        public static let unspecified = Self(rawValue: -1)!
        public static let automatic = Self(rawValue: 0)!
        public static let extended = Self(rawValue: 1)!
        public static let standard = Self(rawValue: 2)!
    }
    // UIGraphicsImageRenderer memo U1: pinned screen scale and standalone defaults.
    open var scale: CGFloat = 3
    open var opaque: Bool = false
    open var preferredRange: Range = .automatic

    internal convenience init(imageScale: CGFloat, opaque: Bool) {
        self.init()
        scale = imageScale
        self.opaque = opaque
        preferredRange = .unspecified
    }
}

@objc(UIGraphicsImageRenderer)
open class UIGraphicsImageRenderer: UIGraphicsRenderer {
    public convenience init(size: CGSize) { nashiUnimplemented("UIGraphicsImageRenderer.init(size:)") }
    public init(size: CGSize, format: UIGraphicsImageRendererFormat) { nashiUnimplemented("UIGraphicsImageRenderer.init(size:format:)") }
    open func image(actions: (UIGraphicsImageRendererContext) -> Void) -> UIImage { nashiUnimplemented("UIGraphicsImageRenderer.image(actions:)") }
}

public func UIImageWriteToSavedPhotosAlbum(_ image: UIImage, _ completionTarget: Any?, _ completionSelector: Selector?, _ contextInfo: UnsafeMutableRawPointer?) {
    nashiUnimplemented("UIImageWriteToSavedPhotosAlbum(_:_:_:_:)")
}
