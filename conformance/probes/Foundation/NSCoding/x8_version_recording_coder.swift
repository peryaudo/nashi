// SPDX-License-Identifier: Apache-2.0
// X8: version(forClassName:) on recording_coder. May end the process.
import Foundation
import ProbeKit

final class NSCr2_x8_version_recording_coder_Coder: NSCoder {
    override func encode(_ object: Any?) {}
    override func encode(_ object: Any?, forKey key: String) {}
    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) {}
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer) {}
}

func probe_Foundation_NSCoding_x8_version_recording_coder(_ r: Recorder) {
    let c = NSCr2_x8_version_recording_coder_Coder()
    let known = c.version(forClassName: "NSString")
    r.record("known", known)
    r.record("known_is_notfound", known == NSNotFound)
    let unknown = c.version(forClassName: "probe.NoSuchClass")
    r.record("unknown", unknown)
    r.record("unknown_is_notfound", unknown == NSNotFound)
}
