// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_padding_non_bmp_receiver_and_pad(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("extendPad", sc("a".padding(toLength: 5, withPad: "\u{1F600}", startingAt: 0)))
    r.record("extendReceiver", sc("\u{1F600}b".padding(toLength: 7, withPad: ".", startingAt: 0)))
    r.record("truncateMid", sc("\u{1F600}\u{1F601}".padding(toLength: 3, withPad: "-", startingAt: 0)))
    r.record("truncateFirst", sc("\u{1F600}\u{1F601}".padding(toLength: 1, withPad: "-", startingAt: 0)))
}
