// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2022 - 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// The canonical decomposition of a string
// (https://developer.apple.com/documentation/swift/stringprotocol/decomposedstringwithcanonicalmapping).
// Adapted from swiftlang/swift-foundation, tag swift-6.4.3-RELEASE: how
// `_decomposed(_:as:into:nullTerminated:)` of
// `Sources/FoundationEssentials/String/String+Internals.swift` walks a text and puts each run of
// combining marks in the order of their canonical combining classes, and how `contains(_:)` of
// `Sources/FoundationEssentials/String/BuiltInUnicodeScalarSet.swift` reads a character bitmap.
// Changed by Nashi: it is compiled into the module Foundation, makes a String and not bytes in a
// buffer, and reads the set `.canonicalDecomposable` alone, a scalar of which is decomposed by the
// standard library's normalization form D.
//
// The set is the oracle's: the memo docs/spec/Foundation/URL.md records which scalars from U+0080 to
// U+2FFFF the oracle's decomposition changes (N-E (a)), and the standard library's form D changes
// two more.

@_spi(_Unicode) import Swift
internal import _FoundationCShims

extension StringProtocol {
    public var decomposedStringWithCanonicalMapping: String {
        var result = String.UnicodeScalarView()
        var marks: [Unicode.Scalar] = []
        func flushMarks() {
            // Stable, so marks of one class keep the order they were written in.
            let ordered = marks.enumerated().sorted {
                ($0.element.properties.canonicalCombiningClass.rawValue, $0.offset)
                    < ($1.element.properties.canonicalCombiningClass.rawValue, $1.offset)
            }
            result.append(contentsOf: ordered.map { $0.element })
            marks.removeAll(keepingCapacity: true)
        }
        for scalar in unicodeScalars {
            if scalar.isASCII || scalar.properties.canonicalCombiningClass == .notReordered {
                flushMarks()
            }
            if scalar.isASCII {
                result.append(scalar)
            } else if isCanonicalDecomposable(scalar) {
                marks.append(contentsOf: String(scalar)._nfd)
            } else {
                marks.append(scalar)
            }
        }
        flushMarks()
        return String(result)
    }
}

/// Whether the canonical-decomposable bitmap of `_FoundationCShims` holds the scalar.
private func isCanonicalDecomposable(_ scalar: Unicode.Scalar) -> Bool {
    // The index `BuiltInUnicodeScalarSet._bitmapTableIndex` gives `.canonicalDecomposable`.
    let canonicalDecomposableTable = 5
    let table = getCFUniCharBitmapDataArray().advanced(by: canonicalDecomposableTable).pointee
    let plane = Int(scalar.value >> 16)
    guard plane < table._numPlanes, let bitmap = table._planes[plane] else {
        return false
    }
    let offset = Int(scalar.value & 0xFFFF)
    return bitmap[offset >> 3] & (UInt8(1) << UInt8(offset & 7)) != 0
}
