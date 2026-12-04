// SPDX-License-Identifier: Apache-2.0
// X1: as the public probe x1_subclass, with a subclass of NSCoder that overrides only the two
// object methods: allowsKeyedCoding, which it does not override.
import Foundation
import ProbeKit

final class NSC_x1_subclass_other_Coder: NSCoder {
    var log: [String] = []
    override func encode(_ object: Any?) {
        log.append("encode(_:)")
    }
    override func encode(_ object: Any?, forKey key: String) {
        log.append("encode(_:forKey:) " + key)
    }
}

func probe_Foundation_NSCoding_x1_subclass_other(_ r: Recorder) {
    let coder = NSC_x1_subclass_other_Coder()
    r.record("allows_keyed_coding", coder.allowsKeyedCoding)
}
