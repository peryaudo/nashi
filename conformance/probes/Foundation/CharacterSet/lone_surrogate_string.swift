// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_lone_surrogate_string(_ r: Recorder) {
    let units: [UInt16] = [0xD83D]
    let string = units.withUnsafeBufferPointer {
        NSString(characters: $0.baseAddress!, length: $0.count)
    }
    let set = CharacterSet(charactersIn: string as String) as NSCharacterSet
    r.record("inputUTF16", (0..<string.length).map { Int(string.character(at: $0)) })
    r.record("highSurrogate", set.characterIsMember(0xD83D))
    r.record("replacement", set.characterIsMember(0xFFFD))
}
