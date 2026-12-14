// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u14_find_alternate(_ r: Recorder) {
    var value = AttributedString("AbcdAb café")
    let boundary = value.index(value.startIndex, offsetByCharacters: 2)
    value[boundary...].replacementIndex = 1
    let range = value.range(
        of: "ab", options: [.caseInsensitive, .backwards], locale: Locale(identifier: "en_US_POSIX"))
    r.record(
        "offsets",
        range.map {
            [
                value.characters.distance(from: value.startIndex, to: $0.lowerBound),
                value.characters.distance(from: value.startIndex, to: $0.upperBound),
            ]
        })
}
