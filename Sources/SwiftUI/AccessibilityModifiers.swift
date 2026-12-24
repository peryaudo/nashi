// SPDX-License-Identifier: Apache-2.0

import Foundation
internal import NashiRuntime

// docs/spec/SwiftUI/AccessibilityModifiers.md

public nonisolated struct AccessibilityAttachmentModifier: ViewModifier {
    public typealias Body = Never
}

public struct AccessibilityChildBehavior: Hashable {
    public static var ignore: AccessibilityChildBehavior { nashiUnimplemented("AccessibilityChildBehavior.ignore") }
    public static var combine: AccessibilityChildBehavior { nashiUnimplemented("AccessibilityChildBehavior.combine") }
    public static var contain: AccessibilityChildBehavior { nashiUnimplemented("AccessibilityChildBehavior.contain") }
}

public struct AccessibilityTraits: SetAlgebra, Sendable {
    public typealias Element = AccessibilityTraits

    public static var allowsDirectInteraction: AccessibilityTraits { nashiUnimplemented("AccessibilityTraits.allowsDirectInteraction") }
    public static var causesPageTurn: AccessibilityTraits { nashiUnimplemented("AccessibilityTraits.causesPageTurn") }
    public static var isButton: AccessibilityTraits { nashiUnimplemented("AccessibilityTraits.isButton") }
    public static var isHeader: AccessibilityTraits { nashiUnimplemented("AccessibilityTraits.isHeader") }
    public static var isImage: AccessibilityTraits { nashiUnimplemented("AccessibilityTraits.isImage") }
    public static var isKeyboardKey: AccessibilityTraits { nashiUnimplemented("AccessibilityTraits.isKeyboardKey") }
    public static var isLink: AccessibilityTraits { nashiUnimplemented("AccessibilityTraits.isLink") }
    public static var isModal: AccessibilityTraits { nashiUnimplemented("AccessibilityTraits.isModal") }
    public static var isSearchField: AccessibilityTraits { nashiUnimplemented("AccessibilityTraits.isSearchField") }
    public static var isSelected: AccessibilityTraits { nashiUnimplemented("AccessibilityTraits.isSelected") }
    public static var isStaticText: AccessibilityTraits { nashiUnimplemented("AccessibilityTraits.isStaticText") }
    public static var isSummaryElement: AccessibilityTraits { nashiUnimplemented("AccessibilityTraits.isSummaryElement") }
    public static var isToggle: AccessibilityTraits { nashiUnimplemented("AccessibilityTraits.isToggle") }
    public static var playsSound: AccessibilityTraits { nashiUnimplemented("AccessibilityTraits.playsSound") }
    public static var startsMediaSession: AccessibilityTraits { nashiUnimplemented("AccessibilityTraits.startsMediaSession") }
    public static var updatesFrequently: AccessibilityTraits { nashiUnimplemented("AccessibilityTraits.updatesFrequently") }
    public static var isTabBar: AccessibilityTraits { nashiUnimplemented("AccessibilityTraits.isTabBar") }

    public init() { nashiUnimplemented("AccessibilityTraits.init()") }
    public func contains(_ member: AccessibilityTraits) -> Bool { nashiUnimplemented("AccessibilityTraits.contains(_:)") }
    public mutating func insert(_ newMember: AccessibilityTraits) -> (inserted: Bool, memberAfterInsert: AccessibilityTraits) { nashiUnimplemented("AccessibilityTraits.insert(_:)") }
    public mutating func remove(_ member: AccessibilityTraits) -> AccessibilityTraits? { nashiUnimplemented("AccessibilityTraits.remove(_:)") }
    public mutating func update(with newMember: AccessibilityTraits) -> AccessibilityTraits? { nashiUnimplemented("AccessibilityTraits.update(with:)") }
    public func union(_ other: AccessibilityTraits) -> AccessibilityTraits { nashiUnimplemented("AccessibilityTraits.union(_:)") }
    public func intersection(_ other: AccessibilityTraits) -> AccessibilityTraits { nashiUnimplemented("AccessibilityTraits.intersection(_:)") }
    public func symmetricDifference(_ other: AccessibilityTraits) -> AccessibilityTraits { nashiUnimplemented("AccessibilityTraits.symmetricDifference(_:)") }
    public mutating func formUnion(_ other: AccessibilityTraits) { nashiUnimplemented("AccessibilityTraits.formUnion(_:)") }
    public mutating func formIntersection(_ other: AccessibilityTraits) { nashiUnimplemented("AccessibilityTraits.formIntersection(_:)") }
    public mutating func formSymmetricDifference(_ other: AccessibilityTraits) { nashiUnimplemented("AccessibilityTraits.formSymmetricDifference(_:)") }
}

public extension View {
    nonisolated func accessibilityIdentifier(_ identifier: String) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { nashiUnimplemented("View.accessibilityIdentifier(_:)") }
    nonisolated func accessibilityLabel(_ labelKey: LocalizedStringKey) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { nashiUnimplemented("View.accessibilityLabel(_:)") }
    nonisolated func accessibilityLabel(_ label: Text) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { nashiUnimplemented("View.accessibilityLabel(_:)") }
    @_disfavoredOverload nonisolated func accessibilityLabel<S>(_ label: S) -> ModifiedContent<Self, AccessibilityAttachmentModifier> where S: StringProtocol { nashiUnimplemented("View.accessibilityLabel(_:)") }
    @_disfavoredOverload nonisolated func accessibilityLabel(_ label: LocalizedStringResource) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { nashiUnimplemented("View.accessibilityLabel(_:)") }
    nonisolated func accessibilityValue(_ valueKey: LocalizedStringKey) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { nashiUnimplemented("View.accessibilityValue(_:)") }
    nonisolated func accessibilityValue(_ valueDescription: Text) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { nashiUnimplemented("View.accessibilityValue(_:)") }
    @_disfavoredOverload nonisolated func accessibilityValue<S>(_ value: S) -> ModifiedContent<Self, AccessibilityAttachmentModifier> where S: StringProtocol { nashiUnimplemented("View.accessibilityValue(_:)") }
    @_disfavoredOverload nonisolated func accessibilityValue(_ valueResource: LocalizedStringResource) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { nashiUnimplemented("View.accessibilityValue(_:)") }
    nonisolated func accessibilityHint(_ hintKey: LocalizedStringKey) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { nashiUnimplemented("View.accessibilityHint(_:)") }
    nonisolated func accessibilityHint(_ hint: Text) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { nashiUnimplemented("View.accessibilityHint(_:)") }
    @_disfavoredOverload nonisolated func accessibilityHint<S>(_ hint: S) -> ModifiedContent<Self, AccessibilityAttachmentModifier> where S: StringProtocol { nashiUnimplemented("View.accessibilityHint(_:)") }
    @_disfavoredOverload nonisolated func accessibilityHint(_ hint: LocalizedStringResource) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { nashiUnimplemented("View.accessibilityHint(_:)") }
    nonisolated func accessibilityAddTraits(_ traits: AccessibilityTraits) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { nashiUnimplemented("View.accessibilityAddTraits(_:)") }
    nonisolated func accessibilityRemoveTraits(_ traits: AccessibilityTraits) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { nashiUnimplemented("View.accessibilityRemoveTraits(_:)") }
    nonisolated func accessibilityHidden(_ hidden: Bool) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { nashiUnimplemented("View.accessibilityHidden(_:)") }

    nonisolated func accessibilityElement(children: AccessibilityChildBehavior = .ignore) -> some View {
        return nashiUnimplemented("View.accessibilityElement(children:)") as Never
    }
}

public extension ModifiedContent where Modifier == AccessibilityAttachmentModifier {
    nonisolated func accessibilityIdentifier(_ identifier: String) -> ModifiedContent<Content, Modifier> { nashiUnimplemented("ModifiedContent.accessibilityIdentifier(_:)") }
    nonisolated func accessibilityLabel(_ labelKey: LocalizedStringKey) -> ModifiedContent<Content, Modifier> { nashiUnimplemented("ModifiedContent.accessibilityLabel(_:)") }
    nonisolated func accessibilityLabel(_ label: Text) -> ModifiedContent<Content, Modifier> { nashiUnimplemented("ModifiedContent.accessibilityLabel(_:)") }
    @_disfavoredOverload nonisolated func accessibilityLabel<S>(_ label: S) -> ModifiedContent<Content, Modifier> where S: StringProtocol { nashiUnimplemented("ModifiedContent.accessibilityLabel(_:)") }
    @_disfavoredOverload nonisolated func accessibilityLabel(_ label: LocalizedStringResource) -> ModifiedContent<Content, Modifier> { nashiUnimplemented("ModifiedContent.accessibilityLabel(_:)") }
    nonisolated func accessibilityValue(_ valueKey: LocalizedStringKey) -> ModifiedContent<Content, Modifier> { nashiUnimplemented("ModifiedContent.accessibilityValue(_:)") }
    nonisolated func accessibilityValue(_ valueDescription: Text) -> ModifiedContent<Content, Modifier> { nashiUnimplemented("ModifiedContent.accessibilityValue(_:)") }
    @_disfavoredOverload nonisolated func accessibilityValue<S>(_ value: S) -> ModifiedContent<Content, Modifier> where S: StringProtocol { nashiUnimplemented("ModifiedContent.accessibilityValue(_:)") }
    @_disfavoredOverload nonisolated func accessibilityValue(_ valueResource: LocalizedStringResource) -> ModifiedContent<Content, Modifier> { nashiUnimplemented("ModifiedContent.accessibilityValue(_:)") }
    nonisolated func accessibilityHint(_ hintKey: LocalizedStringKey) -> ModifiedContent<Content, Modifier> { nashiUnimplemented("ModifiedContent.accessibilityHint(_:)") }
    nonisolated func accessibilityHint(_ hint: Text) -> ModifiedContent<Content, Modifier> { nashiUnimplemented("ModifiedContent.accessibilityHint(_:)") }
    @_disfavoredOverload nonisolated func accessibilityHint<S>(_ hint: S) -> ModifiedContent<Content, Modifier> where S: StringProtocol { nashiUnimplemented("ModifiedContent.accessibilityHint(_:)") }
    @_disfavoredOverload nonisolated func accessibilityHint(_ hint: LocalizedStringResource) -> ModifiedContent<Content, Modifier> { nashiUnimplemented("ModifiedContent.accessibilityHint(_:)") }
    nonisolated func accessibilityAddTraits(_ traits: AccessibilityTraits) -> ModifiedContent<Content, Modifier> { nashiUnimplemented("ModifiedContent.accessibilityAddTraits(_:)") }
    nonisolated func accessibilityRemoveTraits(_ traits: AccessibilityTraits) -> ModifiedContent<Content, Modifier> { nashiUnimplemented("ModifiedContent.accessibilityRemoveTraits(_:)") }
    nonisolated func accessibilityHidden(_ hidden: Bool) -> ModifiedContent<Content, Modifier> { nashiUnimplemented("ModifiedContent.accessibilityHidden(_:)") }
}
