// SPDX-License-Identifier: Apache-2.0

// Declarations from docs/spec/UIKit/FeedbackGenerators.md.
import Foundation
import CoreGraphics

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
    @MainActor @preconcurrency public override init() { super.init() }
    @MainActor @preconcurrency public convenience init(view: UIView) {
        self.init()
        move(to: view)
    }
    // docs/spec/UIKit/FeedbackGenerators.md, U5.
    @MainActor @preconcurrency open func prepare() {}

    private weak var storedView: UIView?
    @MainActor @preconcurrency open var view: UIView? { storedView }
    // docs/spec/UIKit/FeedbackGenerators.md, U4.
    @MainActor @preconcurrency open func willMove(to view: UIView?) {}
    @MainActor @preconcurrency open func didMove(to view: UIView?) { storedView = view }

    fileprivate func move(to view: UIView) {
        willMove(to: view)
        didMove(to: view)
    }
}

@MainActor
@objc(UIImpactFeedbackGenerator)
open class UIImpactFeedbackGenerator: UIFeedbackGenerator {
    @frozen public struct FeedbackStyle: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public static let light = Self(rawValue: 0)!
        public static let medium = Self(rawValue: 1)!
        public static let heavy = Self(rawValue: 2)!
        public static let soft = Self(rawValue: 3)!
        public static let rigid = Self(rawValue: 4)!

        public init?(rawValue: Int) { self.rawValue = rawValue }
        public let rawValue: Int
    }

    @MainActor @preconcurrency public override init() { super.init() }
    @MainActor @preconcurrency public init(style: FeedbackStyle) { super.init() }
    @MainActor @preconcurrency public convenience init(style: FeedbackStyle, view: UIView) {
        self.init(style: style)
        move(to: view)
    }
    // docs/spec/UIKit/FeedbackGenerators.md, U6 and U9.
    @MainActor @preconcurrency open func impactOccurred() {}
    // docs/spec/UIKit/FeedbackGenerators.md, U7 and U9.
    @MainActor @preconcurrency open func impactOccurred(intensity: CGFloat) {}
    // docs/spec/UIKit/FeedbackGenerators.md, U6 and U9.
    @MainActor @preconcurrency open func impactOccurred(at location: CGPoint) {}
    // docs/spec/UIKit/FeedbackGenerators.md, U7 and U9.
    @MainActor @preconcurrency open func impactOccurred(intensity: CGFloat, at location: CGPoint) {}
}

@MainActor
@objc(UINotificationFeedbackGenerator)
open class UINotificationFeedbackGenerator: UIFeedbackGenerator {
    @frozen public struct FeedbackType: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public static let success = Self(rawValue: 0)!
        public static let warning = Self(rawValue: 1)!
        public static let error = Self(rawValue: 2)!

        public init?(rawValue: Int) { self.rawValue = rawValue }
        public let rawValue: Int
    }

    @MainActor @preconcurrency public override init() { super.init() }
    // docs/spec/UIKit/FeedbackGenerators.md, U6 and U9.
    @MainActor @preconcurrency open func notificationOccurred(_ notificationType: FeedbackType) {}
    // docs/spec/UIKit/FeedbackGenerators.md, U6 and U9.
    @MainActor @preconcurrency open func notificationOccurred(_ notificationType: FeedbackType, at location: CGPoint) {}
}

@MainActor
@objc(UISelectionFeedbackGenerator)
open class UISelectionFeedbackGenerator: UIFeedbackGenerator {
    // docs/spec/UIKit/FeedbackGenerators.md, U6 and U9.
    @MainActor @preconcurrency open func selectionChanged() {}
    // docs/spec/UIKit/FeedbackGenerators.md, U6 and U9.
    @MainActor @preconcurrency open func selectionChanged(at location: CGPoint) {}
}
