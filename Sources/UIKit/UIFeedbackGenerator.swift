// SPDX-License-Identifier: Apache-2.0

// Declarations from docs/spec/UIKit/FeedbackGenerators.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

@MainActor
@objc(UIInteraction)
public protocol UIInteraction: NSObjectProtocol {
    var view: UIView? { get }
    @objc(willMoveToView:)
    func willMove(to view: UIView?)
    @objc(didMoveToView:)
    func didMove(to view: UIView?)
}

@MainActor
@objc(UIFeedbackGenerator)
open class UIFeedbackGenerator: NSObject, UIInteraction {
    @MainActor @preconcurrency public override init() { nashiUnimplemented("UIFeedbackGenerator.init()") }
    @MainActor @preconcurrency public convenience init(view: UIView) { nashiUnimplemented("UIFeedbackGenerator.init(view:)") }
    @MainActor @preconcurrency open func prepare() { nashiUnimplemented("UIFeedbackGenerator.prepare()") }
    @MainActor @preconcurrency open var view: UIView? { nashiUnimplemented("UIFeedbackGenerator.view") }
    @MainActor @preconcurrency open func willMove(to view: UIView?) { nashiUnimplemented("UIFeedbackGenerator.willMove(to:)") }
    @MainActor @preconcurrency open func didMove(to view: UIView?) { nashiUnimplemented("UIFeedbackGenerator.didMove(to:)") }
}

@MainActor
@objc(UIImpactFeedbackGenerator)
open class UIImpactFeedbackGenerator: UIFeedbackGenerator {
    @frozen public enum FeedbackStyle: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case light, medium, heavy, soft, rigid

        public init?(rawValue: Int) { nashiUnimplemented("UIImpactFeedbackGenerator.FeedbackStyle.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UIImpactFeedbackGenerator.FeedbackStyle.rawValue") }
    }

    @MainActor @preconcurrency public override init() { nashiUnimplemented("UIImpactFeedbackGenerator.init()") }
    @MainActor @preconcurrency public init(style: FeedbackStyle) { nashiUnimplemented("UIImpactFeedbackGenerator.init(style:)") }
    @MainActor @preconcurrency public convenience init(style: FeedbackStyle, view: UIView) { nashiUnimplemented("UIImpactFeedbackGenerator.init(style:view:)") }
    @MainActor @preconcurrency open func impactOccurred() { nashiUnimplemented("UIImpactFeedbackGenerator.impactOccurred()") }
    @MainActor @preconcurrency open func impactOccurred(intensity: CGFloat) { nashiUnimplemented("UIImpactFeedbackGenerator.impactOccurred(intensity:)") }
    @MainActor @preconcurrency open func impactOccurred(at location: CGPoint) { nashiUnimplemented("UIImpactFeedbackGenerator.impactOccurred(at:)") }
    @MainActor @preconcurrency open func impactOccurred(intensity: CGFloat, at location: CGPoint) { nashiUnimplemented("UIImpactFeedbackGenerator.impactOccurred(intensity:at:)") }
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
    @MainActor @preconcurrency open func notificationOccurred(_ notificationType: FeedbackType, at location: CGPoint) { nashiUnimplemented("UINotificationFeedbackGenerator.notificationOccurred(_:at:)") }
}

@MainActor
@objc(UISelectionFeedbackGenerator)
open class UISelectionFeedbackGenerator: UIFeedbackGenerator {
    @MainActor @preconcurrency open func selectionChanged() { nashiUnimplemented("UISelectionFeedbackGenerator.selectionChanged()") }
    @MainActor @preconcurrency open func selectionChanged(at location: CGPoint) { nashiUnimplemented("UISelectionFeedbackGenerator.selectionChanged(at:)") }
}
