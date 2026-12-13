// SPDX-License-Identifier: Apache-2.0
// What comparing and searching UTF-16 text take from Nashi: the code units of a text, the
// properties of a character, which are the standard library's, and the options of
// https://developer.apple.com/documentation/foundation/nsstring/compareoptions. The comparison
// and the search themselves are in ThirdParty/swift-corelibs-foundation
// (CFStringComparison.swift).

@_spi(_Unicode) import Swift
internal import NashiRuntime

/// Code units read by index; an index outside the text reads as zero.
struct StringUnits {
    let units: [UInt16]
    let start: Int
    let count: Int

    init(_ units: [UInt16]) {
        self.init(units, start: 0, count: units.count)
    }

    init(_ units: [UInt16], start: Int, count: Int) {
        self.units = units
        self.start = start
        self.count = count
    }

    func at(_ index: Int) -> UInt32 {
        index >= 0 && index < count ? UInt32(units[start + index]) : 0
    }
}

func isHighSurrogate(_ unit: UInt32) -> Bool { unit >= 0xD800 && unit <= 0xDBFF }
func isLowSurrogate(_ unit: UInt32) -> Bool { unit >= 0xDC00 && unit <= 0xDFFF }
func scalarOfPair(_ high: UInt32, _ low: UInt32) -> UInt32 { 0x10000 + ((high - 0xD800) << 10) + (low - 0xDC00) }

func appendUnits(of scalar: UInt32, to units: inout [UInt16]) {
    if scalar < 0x10000 {
        units.append(UInt16(scalar))
    } else {
        units.append(UInt16(0xD800 + ((scalar - 0x10000) >> 10)))
        units.append(UInt16(0xDC00 + ((scalar - 0x10000) & 0x3FF)))
    }
}

/// Foundation's graphemeExtend set also includes emoji modifiers
/// (swift-foundation BuiltInUnicodeScalarSet, docs/spec/Foundation/String.md X14).
func isGraphemeExtend(_ scalar: UInt32) -> Bool {
    guard scalar >= 0x300, let scalar = assignedScalar(scalar) else {
        return false
    }
    return scalar.properties.isGraphemeExtend || scalar.properties.isEmojiModifier
}

/// The canonical decomposition of one character, or nil where it has none.
func canonicalDecomposition(_ scalar: UInt32) -> [UInt32]? {
    guard scalar >= 0xC0, let scalar = assignedScalar(scalar) else {
        return nil
    }
    let decomposed = String(scalar)._nfd.map { $0.value }
    return decomposed.count == 1 && decomposed[0] == scalar.value ? nil : decomposed
}

/// The full case folding of one character, or nil where it folds to itself.
func caseFolding(_ scalar: UInt32) -> [UInt32]? {
    guard let scalar = assignedScalar(scalar) else {
        return nil
    }
    guard let folded = mappingOnTarget(scalar.properties._caseFolded)?.unicodeScalars.map({ $0.value }) else {
        return nil
    }
    return folded.count == 1 && folded[0] == scalar.value ? nil : folded
}

func combiningClass(_ scalar: UInt32) -> UInt8 {
    assignedScalar(scalar)?.properties.canonicalCombiningClass.rawValue ?? 0
}

struct ComparisonFlags {
    var caseInsensitive = false
    var nonliteral = false
    var diacriticInsensitive = false
    var widthInsensitive = false
    var numeric = false
    var forcedOrdering = false
    var backwards = false
    var anchored = false
    /// The case of a Turkish or Azerbaijani locale: capital I folds to dotless small i, and
    /// capital I with dot above to small i (CFStringComparison.swift).
    var turkic = false

    /// `regularExpression` belongs to the area of regular expressions
    /// (https://developer.apple.com/documentation/foundation/nsstring/compareoptions/regularexpression).
    init(_ options: String.CompareOptions) {
        if options.contains(.regularExpression) {
            nashiUnimplemented("NSString.CompareOptions.regularExpression")
        }
        caseInsensitive = options.contains(.caseInsensitive)
        nonliteral = !options.contains(.literal)
        diacriticInsensitive = options.contains(.diacriticInsensitive)
        widthInsensitive = options.contains(.widthInsensitive)
        numeric = options.contains(.numeric)
        forcedOrdering = options.contains(.forcedOrdering)
        backwards = options.contains(.backwards)
        anchored = options.contains(.anchored)
    }
}
