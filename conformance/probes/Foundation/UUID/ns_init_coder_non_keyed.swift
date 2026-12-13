// SPDX-License-Identifier: Apache-2.0
// A coder subclass that does not allow keyed coding reports it.
import Foundation
import ProbeKit

private final class PlainCoder: NSCoder {
    override var allowsKeyedCoding: Bool { false }
}

func probe_Foundation_UUID_ns_init_coder_non_keyed(_ r: Recorder) {
    let c = PlainCoder()
    r.record("keyed", c.allowsKeyedCoding)
}
