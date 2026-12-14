// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class EmptyUnkeyedDecoder: NSCoder {
    override var allowsKeyedCoding: Bool { false }
}

func probe_Foundation_DateFormatter_coding_unkeyed_decode(_ r: Recorder) {
    let decoded = DateFormatter(coder: EmptyUnkeyedDecoder())
    r.record("outcome", decoded == nil ? "nil" : "decoded")
}
