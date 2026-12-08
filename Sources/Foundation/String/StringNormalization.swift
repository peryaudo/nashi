// SPDX-License-Identifier: Apache-2.0
// The canonical decomposition of a string
// (https://developer.apple.com/documentation/swift/stringprotocol/decomposedstringwithcanonicalmapping).
// A scalar is decomposed when it is in the canonical-decomposable set of the character bitmaps of
// swift-foundation (ThirdParty/swift-foundation, `_FoundationCShims`, the set
// `BuiltInUnicodeScalarSet` reads for `.canonicalDecomposable`), into its decomposition by the
// standard library's normalization form D, and each run of combining marks is put in the order of
// their canonical combining classes, as `_decomposed` of `String+Internals.swift` does for file
// system text. The set is the oracle's: the init_filePath_decomposition_* probes of Foundation/URL
// record which scalars from U+0080 to U+2FFFF the oracle's decomposition changes
// (docs/spec/Foundation/URL.md, N-E (a)), and the standard library's form D changes two more.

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

/// Whether the canonical-decomposable bitmap of swift-foundation holds the scalar.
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
