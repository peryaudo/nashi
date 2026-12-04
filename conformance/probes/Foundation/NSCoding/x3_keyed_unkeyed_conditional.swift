// SPDX-License-Identifier: Apache-2.0
// X3: encodeConditionalObject(_:) without a key on a subclass that overrides allowsKeyedCoding to
// true: the log. The nearest call to encodeConditionalObject(_:forKey:), which ended the process
// on the same subclass.
import Foundation
import ProbeKit

final class NSC_x3_keyed_unkeyed_conditional_Coder: NSCoder {
    var log: [String] = []
    override var allowsKeyedCoding: Bool { true }
    override func encode(_ object: Any?) {
        log.append("encode(_:)")
    }
    override func encode(_ object: Any?, forKey key: String) {
        log.append("encode(_:forKey:) " + key)
    }
    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) {
        log.append("encodeValue(ofObjCType:at:) " + String(cString: type))
    }
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer) {
        log.append("decodeValue(ofObjCType:at:) " + String(cString: type))
    }
}

func probe_Foundation_NSCoding_x3_keyed_unkeyed_conditional(_ r: Recorder) {
    let coder = NSC_x3_keyed_unkeyed_conditional_Coder()
    coder.encodeConditionalObject(NSString(string: "x"))
    r.record("log", coder.log)
}
