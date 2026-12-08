// SPDX-License-Identifier: Apache-2.0
// The canonical decomposition of a string
// (https://developer.apple.com/documentation/swift/stringprotocol/decomposedstringwithcanonicalmapping),
// Unicode's normalization form D, taken from the standard library's normalization. The oracle's
// decomposition of every scalar from U+0080 to U+2FFFF is recorded by the
// init_filePath_decomposition_* probes of Foundation/URL (docs/spec/Foundation/URL.md, N-E (a)).

@_spi(_Unicode) import Swift

extension StringProtocol {
    public var decomposedStringWithCanonicalMapping: String {
        var result = String.UnicodeScalarView()
        result.append(contentsOf: String(self)._nfd)
        return String(result)
    }
}
