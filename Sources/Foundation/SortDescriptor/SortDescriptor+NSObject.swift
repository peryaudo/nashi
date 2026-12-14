// SPDX-License-Identifier: Apache-2.0
// SortDescriptor members of Apple's Foundation that the vendored swift-foundation leaves out
// (docs/spec/Foundation/SortDescriptor.md, "Declarations in Nashi").

import ObjectiveC
import FoundationEssentials
@_spi(Nashi) import FoundationInternationalization

extension SortDescriptor where Compared: NSObject {
    public init?(_ descriptor: NSSortDescriptor, comparing comparedType: Compared.Type) {
        guard let key = descriptor.key, let selector = descriptor.selector else { return nil }
        let comparator: String.StandardComparator?
        switch NSStringFromSelector(selector) {
        case "compare:": comparator = nil
        case "localizedCompare:": comparator = .localized
        case "localizedStandardCompare:": comparator = .localizedStandard
        default: return nil
        }
        self.init(_keyString: key, order: descriptor.ascending ? .forward : .reverse, comparator: comparator)
    }

    private init(objectKeyPath: PartialKeyPath<Compared>, order: SortOrder, comparator: String.StandardComparator? = nil) {
        self.init(_keyString: codingKey(for: objectKeyPath), order: order, comparator: comparator)
    }

    public init(_ keyPath: KeyPath<Compared, Bool> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, Bool?> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, Double> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, Double?> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, Float> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, Float?> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, Int8> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, Int8?> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, Int16> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, Int16?> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, Int32> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, Int32?> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, Int64> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, Int64?> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, Int> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, Int?> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, UInt8> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, UInt8?> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, UInt16> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, UInt16?> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, UInt32> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, UInt32?> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, UInt64> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, UInt64?> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, UInt> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, UInt?> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, Date> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, Date?> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, UUID> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, UUID?> & Sendable, order: SortOrder = .forward) {
        self.init(objectKeyPath: keyPath, order: order)
    }

    public init(_ keyPath: KeyPath<Compared, String> & Sendable, comparator: String.StandardComparator = .localizedStandard) {
        self.init(objectKeyPath: keyPath, order: comparator.order, comparator: comparator)
    }

    public init(_ keyPath: KeyPath<Compared, String?> & Sendable, comparator: String.StandardComparator = .localizedStandard) {
        self.init(objectKeyPath: keyPath, order: comparator.order, comparator: comparator)
    }

    public init(_ keyPath: KeyPath<Compared, String> & Sendable, comparator: String.StandardComparator = .localizedStandard, order: SortOrder) {
        self.init(objectKeyPath: keyPath, order: order, comparator: comparator)
    }

    public init(_ keyPath: KeyPath<Compared, String?> & Sendable, comparator: String.StandardComparator = .localizedStandard, order: SortOrder) {
        self.init(objectKeyPath: keyPath, order: order, comparator: comparator)
    }
}

@_spi(Nashi) extension NSObject: _SortDescriptorObject {
    public static func _compareForSortDescriptor(
        _ lhs: Any, _ rhs: Any, key: String?, order: SortOrder, comparator: String.StandardComparator?
    ) -> ComparisonResult {
        NSSortDescriptor(key: key, ascending: order == .forward, selector: sortSelector(for: comparator))
            .compare(lhs, to: rhs)
    }
}

func sortSelector(for comparator: String.StandardComparator?) -> Selector? {
    switch comparator {
    case .localized: return NSSelectorFromString("localizedCompare:")
    case .localizedStandard: return NSSelectorFromString("localizedStandardCompare:")
    default: return nil
    }
}
