// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_lossy_latin1_ascii_variant(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    r.record("latin1Mixed", bytes("\u{20AC}9 \u{141}\u{E9}".data(using: .isoLatin1, allowLossyConversion: true)))
    r.record("latin1Strict", bytes("\u{20AC}9".data(using: .isoLatin1, allowLossyConversion: false)))
    r.record("asciiMarks", bytes("s\u{30C}o\u{308}x".data(using: .ascii, allowLossyConversion: true)))
    r.record("asciiEmojiPair", bytes("a\u{1F600}\u{1F601}b".data(using: .ascii, allowLossyConversion: true)))
}
