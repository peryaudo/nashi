// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class EmptyUnkeyedDecoder: NSCoder {
    override var allowsKeyedCoding: Bool { false }
}

func probe_Foundation_DateFormatter_coding_before_unkeyed_decode(_ r: Recorder) {
    let coder = EmptyUnkeyedDecoder()
    r.record("keyed", coder.allowsKeyedCoding)
}
