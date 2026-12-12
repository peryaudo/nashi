// SPDX-License-Identifier: Apache-2.0
// The members that make a path of its components and say whether one is absolute
// (https://developer.apple.com/documentation/foundation/nsstring/path(withcomponents:) and
// https://developer.apple.com/documentation/foundation/nsstring/isabsolutepath). The rules are
// those the pages and the oracle give (docs/spec/Foundation/NSString.md, D52, D53 and O-P). The
// other members that read text as a path are in
// ThirdParty/swift-foundation/Sources/Foundation/PathStrings.swift.

func path(withComponents components: [String]) -> String {
    components.reduce("") { appendingPathComponent($1, to: $0) }
}

func isAbsolutePath(_ path: String) -> Bool {
    path.utf8.first == 0x2F || path.utf8.first == 0x7E
}
