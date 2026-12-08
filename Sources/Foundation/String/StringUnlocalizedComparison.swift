// SPDX-License-Identifier: Apache-2.0
// The comparison of compare(_:options:range:locale:) and the search of range(of:options:range:locale:)
// without a locale. The oracle orders "\u{E4}" after "z" and U+1F600 after U+FF5E under `literal`,
// and finds neither a mark alone nor one person of a joined emoji (docs/spec/Foundation/String.md,
// compare_locale, compare_non_bmp, range_partial_grapheme, range_zwj_sequence), which the string
// class, folding decomposed characters and comparing code units, does not give; swift-foundation's
// Substring._unlocalizedCompare(other:options:) and Substring._range(of:options:) do: without
// options, characters (Swift's String order); with `literal`, Unicode scalars one by one; under
// the other options, elements folded where two differ. This file adapts those functions, _compare
// and _range of FoundationEssentials/String/String+Comparison.swift and _range(of:anchored:backwards:)
// of FoundationEssentials/String/BidirectionalCollection.swift in swiftlang/swift-foundation (tag
// swift-6.4.3-RELEASE), Copyright Apple Inc. and the Swift project authors, Apache License v2.0
// with Runtime Library Exception; the record is in THIRD_PARTY_NOTICES.md. The foldings the
// framework build takes from Core Foundation are the string class's (StringComparison.swift,
// StringWidthTable.swift).

/// An element compared under options: a character or a Unicode scalar.
private protocol ComparedElement: Comparable {
    /// What the element is compared as under the options, as elements.
    func transformed(toHalfWidth: Bool, stripDiacritics: Bool, caseFolding: Bool) -> [Self]
    var integerValue: Int? { get }
    var isExtend: Bool { get }
    var utf16Length: Int { get }
}

private func halfWidth(_ scalar: Unicode.Scalar) -> Unicode.Scalar {
    scalar.value >= 0xFF00 && scalar.value < 0xFFEF ? Unicode.Scalar(narrowForm(scalar.value)) ?? scalar : scalar
}

/// A canonically decomposable character whose decomposition begins with a Latin, Greek or
/// Cyrillic letter becomes that letter.
private func strippingDiacritics(_ scalar: Unicode.Scalar) -> Unicode.Scalar {
    guard let decomposed = canonicalDecomposition(scalar.value), let first = decomposed.first, first < 0x0510 else {
        return scalar
    }
    return Unicode.Scalar(first) ?? scalar
}

private func caseFolded(_ scalar: Unicode.Scalar) -> [Unicode.Scalar] {
    (caseFolding(scalar.value) ?? [scalar.value]).compactMap(Unicode.Scalar.init)
}

extension Character: ComparedElement {
    fileprivate func transformed(toHalfWidth: Bool, stripDiacritics: Bool, caseFolding: Bool) -> [Character] {
        if isASCII {
            return caseFolding ? Array(lowercased()) : [self]
        }
        var scalars = String.UnicodeScalarView()
        for scalar in unicodeScalars {
            var current = toHalfWidth ? halfWidth(scalar) : scalar
            if stripDiacritics {
                if isGraphemeExtend(scalar.value) {
                    continue
                }
                current = strippingDiacritics(current)
            }
            scalars += caseFolding ? caseFolded(current) : [current]
        }
        return Array(String(scalars))
    }

    fileprivate var integerValue: Int? { wholeNumberValue }

    fileprivate var isExtend: Bool {
        !isASCII && unicodeScalars.allSatisfy { isGraphemeExtend($0.value) }
    }

    fileprivate var utf16Length: Int { utf16.count }
}

extension Unicode.Scalar: ComparedElement {
    fileprivate func transformed(toHalfWidth: Bool, stripDiacritics: Bool, caseFolding: Bool) -> [Unicode.Scalar] {
        var current = toHalfWidth ? halfWidth(self) : self
        if stripDiacritics {
            if isGraphemeExtend(current.value) {
                return []
            }
            current = strippingDiacritics(current)
        }
        return caseFolding ? caseFolded(current) : [current]
    }

    fileprivate var integerValue: Int? {
        properties.numericValue.flatMap { Int(exactly: $0) }
    }

    fileprivate var isExtend: Bool { isGraphemeExtend(value) }

    fileprivate var utf16Length: Int { value > 0xFFFF ? 2 : 1 }
}

private func order<T: Comparable>(_ first: T, _ second: T) -> ComparisonResult {
    first < second ? .orderedAscending : first > second ? .orderedDescending : .orderedSame
}

/// The digits from `index` on as one number, stopping before a digit that would overflow.
private func consumeNumber<E: ComparedElement>(_ elements: [E], from index: inout Int) -> Int {
    var value = 0
    while index < elements.count, let digit = elements[index].integerValue {
        let multiplied = value.multipliedReportingOverflow(by: 10)
        guard !multiplied.overflow else { break }
        let added = multiplied.partialValue.addingReportingOverflow(digit)
        guard !added.overflow else { break }
        value = added.partialValue
        index += 1
    }
    return value
}

private struct Options {
    var toHalfWidth = false, diacriticsInsensitive = false, caseFold = false, numeric = false, forceOrdering = false
}

private func compareElements<E: ComparedElement>(_ text1: [E], _ text2: [E], _ options: Options) -> ComparisonResult {
    var index1 = 0, index2 = 0
    var result: ComparisonResult = .orderedSame
    var buffer1: [E] = [], buffer2: [E] = []
    var position1 = 0, position2 = 0
    while index1 < text1.count && index2 < text2.count {
        var c1: E, c2: E
        if buffer1.isEmpty {
            c1 = text1[index1]
        } else {
            c1 = buffer1[position1]
            position1 += 1
        }
        if buffer2.isEmpty {
            c2 = text2[index2]
        } else {
            c2 = buffer2[position2]
            position2 += 1
        }
        if options.numeric, buffer1.isEmpty, buffer2.isEmpty, c1.integerValue != nil, c2.integerValue != nil {
            let value1 = consumeNumber(text1, from: &index1)
            let value2 = consumeNumber(text2, from: &index2)
            guard value1 == value2 else {
                return order(value1, value2)
            }
            if options.forceOrdering && index1 != index2 {
                result = order(index1, index2)
            }
            continue
        }
        if options.diacriticsInsensitive && index1 > 0 {
            var skip1 = false, skip2 = false
            if buffer1.isEmpty && c1.isExtend {
                c1 = c2
                skip1 = true
            }
            if buffer2.isEmpty && c2.isExtend {
                c2 = c1
                skip2 = true
            }
            if skip1 != skip2 {
                if skip1 {
                    index2 -= 1
                } else {
                    index1 -= 1
                }
            }
        }
        if c1 != c2 {
            if !(options.toHalfWidth || options.diacriticsInsensitive || options.caseFold) {
                return order(c1, c2)
            }
            if options.forceOrdering && result == .orderedSame {
                result = order(c1, c2)
            }
            if buffer1.isEmpty {
                let folded = c1.transformed(toHalfWidth: options.toHalfWidth, stripDiacritics: options.diacriticsInsensitive, caseFolding: options.caseFold)
                if let first = folded.first {
                    c1 = first
                    buffer1 = folded
                    position1 = 1
                }
            }
            if buffer1.isEmpty && !buffer2.isEmpty {
                return order(c1, c2)
            }
            if buffer2.isEmpty && (buffer1.isEmpty || c1 != c2) {
                let folded = c2.transformed(toHalfWidth: options.toHalfWidth, stripDiacritics: options.diacriticsInsensitive, caseFolding: options.caseFold)
                if let first = folded.first {
                    c2 = first
                    buffer2 = folded
                    position2 = 1
                }
                if buffer2.isEmpty || c1 != c2 {
                    return order(c1, c2)
                }
            }
            if !buffer1.isEmpty && !buffer2.isEmpty {
                while position1 < buffer1.count && position2 < buffer2.count && buffer1[position1] == buffer2[position2] {
                    position1 += 1
                    position2 += 1
                }
                if position1 < buffer1.count && position2 < buffer2.count {
                    return order(buffer1[position1], buffer2[position2])
                }
            }
        }
        if !buffer1.isEmpty && position1 == buffer1.count {
            buffer1 = []
        }
        if !buffer2.isEmpty && position2 == buffer2.count {
            buffer2 = []
        }
        if buffer1.isEmpty {
            index1 += 1
        }
        if buffer2.isEmpty {
            index2 += 1
        }
    }
    if options.diacriticsInsensitive {
        while index1 < text1.count && text1[index1].isExtend { index1 += 1 }
        while index2 < text2.count && text2[index2].isExtend { index2 += 1 }
    }
    let ended: ComparisonResult = index1 == text1.count && index2 == text2.count ? .orderedSame : index1 == text1.count ? .orderedAscending : .orderedDescending
    return ended == .orderedSame ? result : ended
}

/// Substring._unlocalizedCompare(other:options:) of swift-foundation.
func unlocalizedCompare(_ text1: Substring, _ text2: Substring, _ mask: String.CompareOptions) -> ComparisonResult {
    if mask.isEmpty {
        return order(text1, text2)
    }
    var options = Options()
    options.diacriticsInsensitive = mask.contains(.diacriticInsensitive)
    options.toHalfWidth = mask.contains(.widthInsensitive)
    options.caseFold = mask.contains(.caseInsensitive)
    options.numeric = mask.contains(.numeric)
    options.forceOrdering = mask.contains(.forcedOrdering)
    let scalars1 = Array(text1.unicodeScalars), scalars2 = Array(text2.unicodeScalars)
    var result = mask.contains(.literal)
        ? compareElements(scalars1, scalars2, options)
        : compareElements(Array(text1), Array(text2), options)
    if result == .orderedSame && options.forceOrdering {
        result = compareElements(scalars1, scalars2, Options())
    }
    return result
}

/// The first match of `wanted` in `text` (the last with `backwards`) in element positions.
private func rangeOfElements<E: ComparedElement>(_ wanted: [E], in text: [E], _ options: Options, anchored: Bool, backwards: Bool) -> Range<Int>? {
    let lengthVariants = options.caseFold || options.diacriticsInsensitive
    let folding = lengthVariants || options.toHalfWidth
    var from: Int, to: Int
    if backwards {
        if lengthVariants {
            from = text.count - 1
        } else {
            guard wanted.count <= text.count else { return nil }
            from = text.count - wanted.count
        }
        to = anchored && !lengthVariants ? from : 0
    } else {
        from = 0
        if anchored {
            to = from
        } else if lengthVariants {
            to = text.count - 1
        } else {
            guard wanted.count <= text.count else { return nil }
            to = text.count - wanted.count
        }
    }
    let delta = from <= to ? 1 : -1
    while true {
        var index1 = from, index2 = 0
        var buffer1: [E] = [], buffer2: [E] = []
        var position1 = 0, position2 = 0
        while index2 < wanted.count {
            var c1: E, c2: E
            if buffer1.isEmpty {
                if index1 == text.count {
                    break
                }
                c1 = text[index1]
            } else {
                c1 = buffer1[position1]
                position1 += 1
            }
            if buffer2.isEmpty {
                c2 = wanted[index2]
            } else {
                c2 = buffer2[position2]
                position2 += 1
            }
            if c1 != c2 {
                guard folding else {
                    break
                }
                if buffer1.isEmpty {
                    let folded = c1.transformed(toHalfWidth: options.toHalfWidth, stripDiacritics: options.diacriticsInsensitive, caseFolding: options.caseFold)
                    if let first = folded.first {
                        c1 = first
                        buffer1 = folded
                        position1 = 1
                    }
                }
                if buffer1.isEmpty && !buffer2.isEmpty {
                    break
                }
                if buffer2.isEmpty && (buffer1.isEmpty || c1 != c2) {
                    let folded = c2.transformed(toHalfWidth: options.toHalfWidth, stripDiacritics: options.diacriticsInsensitive, caseFolding: options.caseFold)
                    if let first = folded.first {
                        c2 = first
                        buffer2 = folded
                        position2 = 1
                    }
                    if c1 != folded.first {
                        break
                    }
                }
            }
            if !buffer1.isEmpty && !buffer2.isEmpty {
                while position1 < buffer1.count && position2 < buffer2.count && buffer1[position1] == buffer2[position2] {
                    position1 += 1
                    position2 += 1
                }
                if position1 < buffer1.count && position2 < buffer2.count {
                    break
                }
            }
            if !buffer1.isEmpty && position1 == buffer1.count {
                buffer1 = []
            }
            if !buffer2.isEmpty && position2 == buffer2.count {
                buffer2 = []
            }
            if buffer1.isEmpty {
                index1 += 1
            }
            if buffer2.isEmpty {
                index2 += 1
            }
        }
        if index2 == wanted.count {
            var match = true
            if !buffer1.isEmpty {
                match = false
                if options.diacriticsInsensitive {
                    while position1 < buffer1.count && buffer1[position1].isExtend { position1 += 1 }
                }
                if position1 == buffer1.count {
                    index1 += 1
                    match = true
                }
            }
            if match && options.diacriticsInsensitive {
                while index1 < text.count && text[index1].isExtend { index1 += 1 }
            }
            if match {
                return !(anchored && backwards) || index1 == text.count ? from..<index1 : nil
            }
        }
        if from == to {
            return nil
        }
        from += delta
    }
}

/// Substring._range(of:options:) of swift-foundation without a regular expression, in UTF-16
/// offsets from the start of `text`.
func unlocalizedRange(of wanted: Substring, in text: Substring, _ mask: String.CompareOptions) -> Range<Int>? {
    guard !text.isEmpty, !wanted.isEmpty else {
        return nil
    }
    var options = Options()
    options.toHalfWidth = mask.contains(.widthInsensitive)
    options.diacriticsInsensitive = mask.contains(.diacriticInsensitive)
    options.caseFold = mask.contains(.caseInsensitive)
    let anchored = mask.contains(.anchored), backwards = mask.contains(.backwards)
    func offsets<E: ComparedElement>(_ elements: [E], _ found: Range<Int>?) -> Range<Int>? {
        guard let found else {
            return nil
        }
        let start = elements[..<found.lowerBound].reduce(0) { $0 + $1.utf16Length }
        return start..<(start + elements[found].reduce(0) { $0 + $1.utf16Length })
    }
    if mask.contains(.literal) {
        let scalars = Array(text.unicodeScalars)
        return offsets(scalars, rangeOfElements(Array(wanted.unicodeScalars), in: scalars, options, anchored: anchored, backwards: backwards))
    }
    let characters = Array(text)
    return offsets(characters, rangeOfElements(Array(wanted), in: characters, options, anchored: anchored, backwards: backwards))
}
