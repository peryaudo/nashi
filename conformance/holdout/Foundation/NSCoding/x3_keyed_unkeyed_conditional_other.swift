// SPDX-License-Identifier: Apache-2.0
// X3: as the public probe x3_keyed_unkeyed_conditional, with an NSNumber and a nil object.
import Foundation
import ProbeKit

final class NSC_x3_other_Coder: NSCoder {
    var log: [String] = []
    override var allowsKeyedCoding: Bool { true }
    override func encode(_ object: Any?) {
        log.append("encode(_:)")
    }
    override func encode(_ object: Any?, forKey key: String) {
        log.append("encode(_:forKey:) " + key)
    }
}

func probe_Foundation_NSCoding_x3_keyed_unkeyed_conditional_other(_ r: Recorder) {
    let coder = NSC_x3_other_Coder()
    coder.encodeConditionalObject(NSNumber(value: 3))
    coder.encodeConditionalObject(nil)
    r.record("log", coder.log)
}
