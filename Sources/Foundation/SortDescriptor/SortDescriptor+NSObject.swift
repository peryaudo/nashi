// SPDX-License-Identifier: Apache-2.0
// SortDescriptor members of Apple's Foundation that the vendored swift-foundation leaves out
// (docs/spec/Foundation/SortDescriptor.md, "Declarations in Nashi").

import ObjectiveC
import FoundationEssentials
import FoundationInternationalization
internal import NashiRuntime

extension String.StandardComparator {
    public static var localizedStandard: String.StandardComparator {
        nashiUnimplemented("String.StandardComparator.localizedStandard")
    }

    public static var localized: String.StandardComparator {
        nashiUnimplemented("String.StandardComparator.localized")
    }
}

extension SortComparator where Self == String.Comparator {
    public static var localizedStandard: String.Comparator {
        nashiUnimplemented("SortComparator.localizedStandard")
    }

    public static var localized: String.Comparator {
        nashiUnimplemented("SortComparator.localized")
    }
}

extension SortDescriptor where Compared: NSObject {
    public init?(_ descriptor: NSSortDescriptor, comparing comparedType: Compared.Type) {
        nashiUnimplemented("SortDescriptor.init(_:comparing:)")
    }

    public init(_ keyPath: KeyPath<Compared, Bool> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, Bool?> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, Double> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, Double?> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, Float> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, Float?> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, Int8> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, Int8?> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, Int16> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, Int16?> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, Int32> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, Int32?> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, Int64> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, Int64?> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, Int> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, Int?> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, UInt8> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, UInt8?> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, UInt16> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, UInt16?> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, UInt32> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, UInt32?> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, UInt64> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, UInt64?> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, UInt> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, UInt?> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, Date> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, Date?> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, UUID> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, UUID?> & Sendable, order: SortOrder = .forward) {
        nashiUnimplemented("SortDescriptor.init(_:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, String> & Sendable, comparator: String.StandardComparator = .localizedStandard) {
        nashiUnimplemented("SortDescriptor.init(_:comparator:)")
    }

    public init(_ keyPath: KeyPath<Compared, String?> & Sendable, comparator: String.StandardComparator = .localizedStandard) {
        nashiUnimplemented("SortDescriptor.init(_:comparator:)")
    }

    public init(_ keyPath: KeyPath<Compared, String> & Sendable, comparator: String.StandardComparator = .localizedStandard, order: SortOrder) {
        nashiUnimplemented("SortDescriptor.init(_:comparator:order:)")
    }

    public init(_ keyPath: KeyPath<Compared, String?> & Sendable, comparator: String.StandardComparator = .localizedStandard, order: SortOrder) {
        nashiUnimplemented("SortDescriptor.init(_:comparator:order:)")
    }
}
