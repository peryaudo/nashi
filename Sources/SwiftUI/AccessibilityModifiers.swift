// SPDX-License-Identifier: Apache-2.0

import Foundation
import UIKit
internal import NashiRuntime

// docs/spec/SwiftUI/AccessibilityModifiers.md

// What one modifier call wrote, kept in call order for a client to read.
internal enum AccessibilityWrite {
    case identifier(String)
    case label(Text), labelResource(LocalizedStringResource)
    case value(Text), valueResource(LocalizedStringResource)
    case hint(Text), hintResource(LocalizedStringResource)
    case addTraits(AccessibilityTraits), removeTraits(AccessibilityTraits)
    case hidden(Bool)
    case element(AccessibilityChildBehavior)

    // The member whose write changes what a tree holds; neither a hint nor an identifier does.
    var changingMember: String? {
        switch self {
        case .identifier, .hint, .hintResource: nil
        case .label, .labelResource: "View.accessibilityLabel(_:)"
        case .value, .valueResource: "View.accessibilityValue(_:)"
        case .addTraits: "View.accessibilityAddTraits(_:)"
        case .removeTraits: "View.accessibilityRemoveTraits(_:)"
        case .hidden: "View.accessibilityHidden(_:)"
        case .element: "View.accessibilityElement(children:)"
        }
    }
}

public nonisolated struct AccessibilityAttachmentModifier: ViewModifier {
    public typealias Body = Never
    internal var writes: [AccessibilityWrite]

    // Without a client the written properties reach no view, so the content stands for itself.
    // With one they change the elements the content makes (AccessibilityElements.swift).
    @MainActor internal func layout<Content: View>(_ content: Content, engine: ViewEngine, node: ViewNode,
                                                   environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var layout = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        if environment.servesAccessibilityClient { layout = applied(layout, engine: engine, environment: environment) }
        return layout
    }

    // A stack around a group draws its members one by one, and a list takes its rows from the entries and
    // the deferred rows: each takes the writes.
    @MainActor private func applied(_ layout: ViewLayout, engine: ViewEngine, environment: EnvironmentValues) -> ViewLayout {
        var result = layout
        if let deferred = layout.deferredRow {
            result.deferredRow = ListDeferredRow(node: deferred.node) {
                applied(deferred.build(), engine: engine, environment: environment)
            }
            return result
        }
        result.listEntries = layout.listEntries?.map { applied($0, engine: engine, environment: environment) }
        result.members = layout.members?.map { applied($0, engine: engine, environment: environment) }
        let draw = layout.draw
        result.draw = { rect, proposal in
            engine.accessibility.apply(writes, environment: environment) { draw(rect, proposal) }
        }
        return result
    }

    @MainActor private func applied(_ entry: ListEntry, engine: ViewEngine, environment: EnvironmentValues) -> ListEntry {
        switch entry {
        case .row(let layout): .row(applied(layout, engine: engine, environment: environment))
        case .footer(let layout): .footer(applied(layout, engine: engine, environment: environment))
        case .section(let header, let rows):
            .section(header: applied(header, engine: engine, environment: environment),
                     rows: rows.map { applied($0, engine: engine, environment: environment) })
        }
    }
}

public struct AccessibilityChildBehavior: Hashable {
    private enum Kind: Hashable { case ignore, combine, contain }
    private let kind: Kind
    public static var ignore: AccessibilityChildBehavior { AccessibilityChildBehavior(kind: .ignore) }
    public static var combine: AccessibilityChildBehavior { AccessibilityChildBehavior(kind: .combine) }
    public static var contain: AccessibilityChildBehavior { AccessibilityChildBehavior(kind: .contain) }
}

public struct AccessibilityTraits: SetAlgebra, Sendable {
    public typealias Element = AccessibilityTraits

    // One private bit for each constant; the type documents no raw value.
    private var members: UInt32
    private init(members: UInt32) { self.members = members }
    private static func member(_ position: Int) -> AccessibilityTraits { AccessibilityTraits(members: 1 << position) }

    public static var allowsDirectInteraction: AccessibilityTraits { member(0) }
    public static var causesPageTurn: AccessibilityTraits { member(1) }
    public static var isButton: AccessibilityTraits { member(2) }
    public static var isHeader: AccessibilityTraits { member(3) }
    public static var isImage: AccessibilityTraits { member(4) }
    public static var isKeyboardKey: AccessibilityTraits { member(5) }
    public static var isLink: AccessibilityTraits { member(6) }
    public static var isModal: AccessibilityTraits { member(7) }
    public static var isSearchField: AccessibilityTraits { member(8) }
    public static var isSelected: AccessibilityTraits { member(9) }
    public static var isStaticText: AccessibilityTraits { member(10) }
    public static var isSummaryElement: AccessibilityTraits { member(11) }
    public static var isToggle: AccessibilityTraits { member(12) }
    public static var playsSound: AccessibilityTraits { member(13) }
    public static var startsMediaSession: AccessibilityTraits { member(14) }
    public static var updatesFrequently: AccessibilityTraits { member(15) }
    public static var isTabBar: AccessibilityTraits { member(16) }

    // The bit a client reads for each constant, in the order of the constants above; isModal adds none.
    internal var uiTraits: UIAccessibilityTraits {
        let bits: [UInt64] = [8192, 16384, 1, 65536, 4, 32, 2, 0, 1024, 8, 64, 128, 1 << 53, 16, 2048, 512, 32768]
        var raw: UInt64 = 0
        for (position, bit) in bits.enumerated() where contains(.member(position)) { raw |= bit }
        return UIAccessibilityTraits(rawValue: raw)
    }

    public init() { members = 0 }
    public func contains(_ member: AccessibilityTraits) -> Bool { members & member.members == member.members }
    public mutating func insert(_ newMember: AccessibilityTraits) -> (inserted: Bool, memberAfterInsert: AccessibilityTraits) {
        if contains(newMember) { return (false, intersection(newMember)) }
        formUnion(newMember)
        return (true, newMember)
    }
    // Unlike a set's usual answers: remove(_:) answers what is left, and update(with:) keeps only what
    // the argument shares and answers it.
    public mutating func remove(_ member: AccessibilityTraits) -> AccessibilityTraits? {
        members &= ~member.members
        return self
    }
    public mutating func update(with newMember: AccessibilityTraits) -> AccessibilityTraits? {
        formIntersection(newMember)
        return isEmpty ? nil : self
    }
    public func union(_ other: AccessibilityTraits) -> AccessibilityTraits { AccessibilityTraits(members: members | other.members) }
    public func intersection(_ other: AccessibilityTraits) -> AccessibilityTraits { AccessibilityTraits(members: members & other.members) }
    public func symmetricDifference(_ other: AccessibilityTraits) -> AccessibilityTraits { AccessibilityTraits(members: members ^ other.members) }
    public mutating func formUnion(_ other: AccessibilityTraits) { members |= other.members }
    public mutating func formIntersection(_ other: AccessibilityTraits) { members &= other.members }
    public mutating func formSymmetricDifference(_ other: AccessibilityTraits) { members ^= other.members }
}

public extension View {
    private nonisolated func accessibilityWrite(_ write: AccessibilityWrite) -> ModifiedContent<Self, AccessibilityAttachmentModifier> {
        ModifiedContent(content: self, modifier: AccessibilityAttachmentModifier(writes: [write]))
    }

    nonisolated func accessibilityIdentifier(_ identifier: String) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { accessibilityWrite(.identifier(identifier)) }
    nonisolated func accessibilityLabel(_ labelKey: LocalizedStringKey) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { accessibilityWrite(.label(Text(labelKey))) }
    nonisolated func accessibilityLabel(_ label: Text) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { accessibilityWrite(.label(label)) }
    @_disfavoredOverload nonisolated func accessibilityLabel<S>(_ label: S) -> ModifiedContent<Self, AccessibilityAttachmentModifier> where S: StringProtocol { accessibilityWrite(.label(Text(verbatim: String(label)))) }
    @_disfavoredOverload nonisolated func accessibilityLabel(_ label: LocalizedStringResource) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { accessibilityWrite(.labelResource(label)) }
    nonisolated func accessibilityValue(_ valueKey: LocalizedStringKey) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { accessibilityWrite(.value(Text(valueKey))) }
    nonisolated func accessibilityValue(_ valueDescription: Text) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { accessibilityWrite(.value(valueDescription)) }
    @_disfavoredOverload nonisolated func accessibilityValue<S>(_ value: S) -> ModifiedContent<Self, AccessibilityAttachmentModifier> where S: StringProtocol { accessibilityWrite(.value(Text(verbatim: String(value)))) }
    @_disfavoredOverload nonisolated func accessibilityValue(_ valueResource: LocalizedStringResource) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { accessibilityWrite(.valueResource(valueResource)) }
    nonisolated func accessibilityHint(_ hintKey: LocalizedStringKey) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { accessibilityWrite(.hint(Text(hintKey))) }
    nonisolated func accessibilityHint(_ hint: Text) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { accessibilityWrite(.hint(hint)) }
    @_disfavoredOverload nonisolated func accessibilityHint<S>(_ hint: S) -> ModifiedContent<Self, AccessibilityAttachmentModifier> where S: StringProtocol { accessibilityWrite(.hint(Text(verbatim: String(hint)))) }
    @_disfavoredOverload nonisolated func accessibilityHint(_ hint: LocalizedStringResource) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { accessibilityWrite(.hintResource(hint)) }
    nonisolated func accessibilityAddTraits(_ traits: AccessibilityTraits) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { accessibilityWrite(.addTraits(traits)) }
    nonisolated func accessibilityRemoveTraits(_ traits: AccessibilityTraits) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { accessibilityWrite(.removeTraits(traits)) }
    nonisolated func accessibilityHidden(_ hidden: Bool) -> ModifiedContent<Self, AccessibilityAttachmentModifier> { accessibilityWrite(.hidden(hidden)) }

    nonisolated func accessibilityElement(children: AccessibilityChildBehavior = .ignore) -> some View {
        accessibilityWrite(.element(children))
    }
}

public extension ModifiedContent where Modifier == AccessibilityAttachmentModifier {
    private nonisolated func accessibilityWrite(_ write: AccessibilityWrite) -> ModifiedContent<Content, Modifier> {
        ModifiedContent(content: content, modifier: AccessibilityAttachmentModifier(writes: modifier.writes + [write]))
    }

    nonisolated func accessibilityIdentifier(_ identifier: String) -> ModifiedContent<Content, Modifier> { accessibilityWrite(.identifier(identifier)) }
    nonisolated func accessibilityLabel(_ labelKey: LocalizedStringKey) -> ModifiedContent<Content, Modifier> { accessibilityWrite(.label(Text(labelKey))) }
    nonisolated func accessibilityLabel(_ label: Text) -> ModifiedContent<Content, Modifier> { accessibilityWrite(.label(label)) }
    @_disfavoredOverload nonisolated func accessibilityLabel<S>(_ label: S) -> ModifiedContent<Content, Modifier> where S: StringProtocol { accessibilityWrite(.label(Text(verbatim: String(label)))) }
    @_disfavoredOverload nonisolated func accessibilityLabel(_ label: LocalizedStringResource) -> ModifiedContent<Content, Modifier> { accessibilityWrite(.labelResource(label)) }
    nonisolated func accessibilityValue(_ valueKey: LocalizedStringKey) -> ModifiedContent<Content, Modifier> { accessibilityWrite(.value(Text(valueKey))) }
    nonisolated func accessibilityValue(_ valueDescription: Text) -> ModifiedContent<Content, Modifier> { accessibilityWrite(.value(valueDescription)) }
    @_disfavoredOverload nonisolated func accessibilityValue<S>(_ value: S) -> ModifiedContent<Content, Modifier> where S: StringProtocol { accessibilityWrite(.value(Text(verbatim: String(value)))) }
    @_disfavoredOverload nonisolated func accessibilityValue(_ valueResource: LocalizedStringResource) -> ModifiedContent<Content, Modifier> { accessibilityWrite(.valueResource(valueResource)) }
    nonisolated func accessibilityHint(_ hintKey: LocalizedStringKey) -> ModifiedContent<Content, Modifier> { accessibilityWrite(.hint(Text(hintKey))) }
    nonisolated func accessibilityHint(_ hint: Text) -> ModifiedContent<Content, Modifier> { accessibilityWrite(.hint(hint)) }
    @_disfavoredOverload nonisolated func accessibilityHint<S>(_ hint: S) -> ModifiedContent<Content, Modifier> where S: StringProtocol { accessibilityWrite(.hint(Text(verbatim: String(hint)))) }
    @_disfavoredOverload nonisolated func accessibilityHint(_ hint: LocalizedStringResource) -> ModifiedContent<Content, Modifier> { accessibilityWrite(.hintResource(hint)) }
    nonisolated func accessibilityAddTraits(_ traits: AccessibilityTraits) -> ModifiedContent<Content, Modifier> { accessibilityWrite(.addTraits(traits)) }
    nonisolated func accessibilityRemoveTraits(_ traits: AccessibilityTraits) -> ModifiedContent<Content, Modifier> { accessibilityWrite(.removeTraits(traits)) }
    nonisolated func accessibilityHidden(_ hidden: Bool) -> ModifiedContent<Content, Modifier> { accessibilityWrite(.hidden(hidden)) }
}
