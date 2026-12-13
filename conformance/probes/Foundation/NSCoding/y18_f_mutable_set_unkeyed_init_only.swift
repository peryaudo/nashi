// SPDX-License-Identifier: Apache-2.0
// Y18(d): init(coder:) of NSMutableSet alone, given an unkeyed coder that supplies a count of one and one member "a".
import Foundation
import ProbeKit

final class NSCy18_y18_f_mutable_set_unkeyed_init_only_Coder: NSCoder {
    var log: [String] = []
    override var allowsKeyedCoding: Bool { false }
    override var requiresSecureCoding: Bool { false }
    override func decodeObject() -> Any? { log.append("decodeObject()"); return "a" as NSString }
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer) {
        var size = 0
        var align = 0
        NSGetSizeAndAlignment(type, &size, &align)
        log.append("decodeValue " + String(cString: type) + " \(size)")
        for i in 0..<size { data.storeBytes(of: i == 0 ? 1 : 0, toByteOffset: i, as: UInt8.self) }
    }
}

func probe_Foundation_NSCoding_y18_f_mutable_set_unkeyed_init_only(_ r: Recorder) {
    let coder = NSCy18_y18_f_mutable_set_unkeyed_init_only_Coder()
    let made = NSMutableSet.init(coder: coder)
    r.record("log", coder.log)
    r.record("made", made != nil)
    r.record("count", made?.count)
    r.record("members", made?.allObjects.map { "\($0)" }.sorted())
}
