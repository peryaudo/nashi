// SPDX-License-Identifier: Apache-2.0
// Unspecified (U44): the state one step before encode(with:) on a coder without keyed coding.
import Foundation
import ProbeKit

final class IndexPathCoderWithoutKeys: NSCoder {
    override var allowsKeyedCoding: Bool { false }
}

func probe_Foundation_IndexPath_ns_coder_unkeyed_before_encode(_ r: Recorder) {
    let coder = IndexPathCoderWithoutKeys()
    let path = NSIndexPath(indexes: [], length: 0)
    r.record("allowsKeyedCoding", coder.allowsKeyedCoding)
    r.record("length", path.length)
}
