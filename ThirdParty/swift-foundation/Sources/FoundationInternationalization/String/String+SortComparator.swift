//===----------------------------------------------------------------------===//
//
// This source file is part of the Swift.org open source project
//
// Copyright (c) 2022 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
//===----------------------------------------------------------------------===//

#if canImport(FoundationEssentials)
import FoundationEssentials
#endif

#if !FOUNDATION_FRAMEWORK
@_spi(_Unicode) import Swift
internal import _FoundationICU
#endif

@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, *)
extension String {
    /// Compares `String`s using one of a fixed set of standard comparison
    /// algorithms.
    public struct StandardComparator: SortComparator, Codable, Sendable {
        public typealias Compared = String
        /// Compares `String`s as compared by the Finder.
        ///
        /// Uses a localized, numeric comparison in the current locale.
        ///
        /// The default `SortComparator` used in `String` comparisons.
        public static let localizedStandard = StandardComparator(
            options: [
                .numeric,
                .caseInsensitive,
                .widthInsensitive,
                .forcedOrdering
            ],
            localized: true
        )

        /// Compares `String`s using a localized comparison in the current
        /// locale.
        public static let localized = StandardComparator(options: [], localized: true)

        /// Compares `String`s lexically.
        public static let lexical = StandardComparator(options: [], localized: false)

#if FOUNDATION_FRAMEWORK
        private static let validAlgorithms: [StandardComparator: Selector] = [
            .localizedStandard:
                #selector(NSString.localizedStandardCompare(_:)),
            .localizedStandard.flipped:
                #selector(NSString.localizedStandardCompare(_:)),
            .localized: #selector(NSString.localizedCompare(_:)),
            .localized.flipped: #selector(NSString.localizedCompare(_:)),
            .lexical: #selector(NSString.compare(_:)),
            .lexical.flipped: #selector(NSString.compare(_:)),
        ]
#else
        // https://github.com/apple/swift-foundation/issues/284
        private static let validAlgorithms: [StandardComparator: Bool] = [
            .localized: true,
            .localized.flipped: true,
            .localizedStandard: true,
            .localizedStandard.flipped: true,
            .lexical: true,
            .lexical.flipped: true,
        ]
#endif
        
        private var flipped: StandardComparator {
            var result = self
            result.order = self.order == .forward ? .reverse : .forward
            return result
        }

#if FOUNDATION_FRAMEWORK
        var associatedSelector: Selector {
            guard let selector = Self.validAlgorithms[self] else {
                fatalError("""
                Attempted to retrieve selector from a \
                String.StandardSortComparator with an invalid configuration.
                """)
            }
            return selector
        }
#endif

        func equalsIgnoringOrder(_ other: Self) -> Bool {
            return options == other.options && isLocalized == other.isLocalized
        }

        enum CodingKeys: String, CodingKey {
            case options
            case isLocalized
            case order
        }

        /// The `String.CompareOptions` used in the
        /// `String.compare(_:,options:)`invocation that performs an
        /// equivalent comparison.
        fileprivate let options: String.CompareOptions

        /// If the comparator is localized.
        private let isLocalized: Bool

        public var order: SortOrder

        private init(options: String.CompareOptions, localized: Bool) {
            self.options = options
            self.isLocalized = localized
            self.order = .forward
        }

        /// Create a `StandardComparator` from the given `StandardComparator`
        /// with the given new `order`.
        ///
        /// - Parameters:
        ///     - base: The standard comparator to modify the order of.
        ///     - order: The initial order of the new `StandardComparator`.
        public init(_ base: StandardComparator, order: SortOrder = .forward) {
            self = base
            self.order = order
        }

        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let rawOptions = try container.decode(
                UInt.self, forKey: .options)
            options = String.CompareOptions(rawValue: rawOptions)
            isLocalized = try container.decode(Bool.self, forKey: .isLocalized)
            order = try container.decode(SortOrder.self, forKey: .order)
            // Check if the decoded value is one of the valid cases.
            // If in future, more flexibility is afforded to standard
            // string comparators, this restriction can be removed.
            if Self.validAlgorithms[self] == nil {
                throw DecodingError.dataCorrupted(
                    DecodingError.Context(
                        codingPath: container.codingPath,
                        debugDescription: """
                        Attempted to decode \
                        \(String(describing: Self.self)) in invalid \
                        configuration.
                        """))
            }
        }

        public func compare(_ lhs: String, _ rhs: String) -> ComparisonResult {
#if FOUNDATION_FRAMEWORK
            // https://github.com/apple/swift-foundation/issues/284
            
            if isLocalized {
                return lhs.compare(rhs, options: options, locale: Locale.current).withOrder(order)
            } else {
                return lhs.compare(rhs, options: options).withOrder(order)
            }
#else
            return compareStrings(lhs, rhs, options: options, locale: isLocalized ? .current : nil).withOrder(order)
#endif
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(options.rawValue)
            hasher.combine(isLocalized)
            hasher.combine(order)
        }

        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(options.rawValue, forKey: .options)
            try container.encode(isLocalized, forKey: .isLocalized)
            try container.encode(order, forKey: .order)
        }
    }

    /// A `String` comparison performed using the given comparison options
    /// and locale.
    public struct Comparator: SortComparator, Codable, Sendable {
        enum CodingKeys: String, CodingKey {
            case options
            case locale
            case order
        }

        /// The options to use for comparison.
        public let options: String.CompareOptions

        /// The locale to use for comparison if the comparator is localized,
        /// otherwise nil.
        public let locale: Locale?

        public var order: SortOrder

        /// Creates a `String.Comparator` with the given `CompareOptions` and
        /// `Locale`.
        ///
        /// - Parameters:
        ///     - options: The options to use for comparison.
        ///     - locale: The locale to use for comparison. If `nil`, the
        ///       comparison is unlocalized.
        ///     - order: The initial order to use for ordered comparison.
        public init(options: String.CompareOptions, locale: Locale? = Locale.current, order: SortOrder = .forward) {
            self.options = options
            self.locale = locale
            self.order = order
        }

        /// Creates a `String.Comparator` that represents the same comparison
        /// as the given `String.StandardComparator`.
        ///
        /// - Parameters:
        ///    - standardComparison: The `String.StandardComparator` to convert.
        public init(_ standardComparison: StandardComparator) {
            self.order = standardComparison.order
            self.options = standardComparison.options
            self.locale = Locale.current
        }

        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let rawOptions = try container.decode(UInt.self, forKey: .options)
            options = String.CompareOptions(rawValue: rawOptions)
            locale = try container.decode(Locale?.self, forKey: .locale)
            order = try container.decode(SortOrder.self, forKey: .order)
        }

        public func compare(_ lhs: String, _ rhs: String) -> ComparisonResult {
#if FOUNDATION_FRAMEWORK
            return lhs.compare(rhs, options: options, locale: locale).withOrder(order)
#else
            return compareStrings(lhs, rhs, options: options, locale: locale).withOrder(order)
#endif
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(options.rawValue)
            hasher.combine(locale)
            hasher.combine(order)
        }

        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(options.rawValue, forKey: .options)
            try container.encode(locale, forKey: .locale)
            try container.encode(order, forKey: .order)
        }
    }
}

// Provide access to standard string comparators via leading dot syntax
// in the generic case.
@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, *)
extension SortComparator where Self == String.Comparator {
    /// A comparator that compares a string using a localized, numeric
    /// comparison in the current locale.
    public static var localizedStandard: String.Comparator {
        String.Comparator(.localizedStandard)
    }

    /// A comparator that compares a string using a localized comparison in
    /// the current locale.
    public static var localized: String.Comparator {
        String.Comparator(.localized)
    }

    /// Compares `String`s lexically.
    static var lexical: String.Comparator {
        String.Comparator(.lexical)
    }
}


#if !FOUNDATION_FRAMEWORK
private func compareStrings(_ lhs: String, _ rhs: String, options: String.CompareOptions, locale: Locale?) -> ComparisonResult {
    let caseInsensitive = options.contains(.caseInsensitive)
    let diacriticInsensitive = options.contains(.diacriticInsensitive)
    // The localized comparators use regional collation even with the POSIX current locale.
    // See docs/spec/Foundation/SortDescriptor.md, string_standard_forced_ordering.
    let collationLocale: Locale? = if let locale, locale == .current, locale.variant == .posix {
        Locale(languageComponents: .init(language: locale.language))
    } else {
        locale
    }
    let useCollation = collationLocale != nil

    func prepare(_ string: String) -> String {
        var text = options.contains(.widthInsensitive) ? foldWidth(string) : string
        if caseInsensitive, text.utf8.count <= Int32.max {
            if let locale {
                text = text._lowercased(with: locale)
            } else {
                text = ICU.CaseMap.caseMappingForLocale(nil)?.foldcase(text) ?? text.lowercased()
            }
        }
        if diacriticInsensitive && !useCollation {
            text = String(String.UnicodeScalarView(text._nfd.filter { $0.properties.canonicalCombiningClass.rawValue == 0 }))
        }
        return text
    }

    let left = prepare(lhs)
    let right = prepare(rhs)
    let lexicalOptions = options.intersection([.literal, .numeric])
    let result = (useCollation ? collationLocale.flatMap {
        collate(left, right, locale: $0, options: options)
    } : nil) ?? left.compare(right, options: lexicalOptions)
    if result == .orderedSame && options.contains(.forcedOrdering) {
        if options.contains(.numeric) {
            let numericOrder = left.compare(right, options: [.numeric, .forcedOrdering])
            if numericOrder != .orderedSame { return numericOrder }
        }
        if let collationLocale, let order = collate(lhs, rhs, locale: collationLocale, options: options.subtracting(.caseInsensitive)),
           order != .orderedSame {
            return order
        }
        return lhs.compare(rhs, options: .literal)
    }
    return result
}

private func collate(_ lhs: String, _ rhs: String, locale: Locale, options: String.CompareOptions) -> ComparisonResult? {
    guard let lhsCount = Int32(exactly: lhs.utf8.count), let rhsCount = Int32(exactly: rhs.utf8.count) else {
        return nil
    }

    var status = U_ZERO_ERROR
    guard let collator = locale.identifier.withCString({ ucol_open($0, &status) }) else {
        return nil
    }
    defer { ucol_close(collator) }

    if options.contains(.diacriticInsensitive) {
        ucol_setStrength(collator, UCOL_PRIMARY)
        if !options.contains(.caseInsensitive) {
            ucol_setAttribute(collator, UCOL_CASE_LEVEL, UCOL_ON, &status)
        }
    } else if options.contains(.caseInsensitive) {
        ucol_setStrength(collator, UCOL_SECONDARY)
    }
    if options.contains(.numeric) {
        ucol_setAttribute(collator, UCOL_NUMERIC_COLLATION, UCOL_ON, &status)
    }
    let result = lhs.withCString { left in
        rhs.withCString { right in
            ucol_strcollUTF8(collator, left, lhsCount, right, rhsCount, &status)
        }
    }
    guard status.rawValue <= U_ZERO_ERROR.rawValue else { return nil }
    if result == UCOL_LESS { return .orderedAscending }
    if result == UCOL_GREATER { return .orderedDescending }
    return .orderedSame
}

private func foldWidth(_ string: String) -> String {
    var status = U_ZERO_ERROR
    guard let normalizer = unorm2_getNFKCInstance(&status) else { return string }
    var result = String()
    for scalar in string.unicodeScalars {
        let value = Int32(scalar.value)
        switch u_getIntPropertyValue(value, UCHAR_DECOMPOSITION_TYPE) {
        case Int32(U_DT_WIDE.rawValue), Int32(U_DT_NARROW.rawValue):
            // Width decompositions map one character to one Unicode scalar.
            withUnsafeTemporaryAllocation(of: UInt16.self, capacity: 2) { buffer in
                var status = U_ZERO_ERROR
                let count = unorm2_getRawDecomposition(normalizer, value, buffer.baseAddress, 2, &status)
                if status == U_ZERO_ERROR && (1...2).contains(count) {
                    result += String(decoding: buffer.prefix(Int(count)), as: UTF16.self)
                } else {
                    result.unicodeScalars.append(scalar)
                }
            }
        default:
            result.unicodeScalars.append(scalar)
        }
    }
    return result
}
#endif
