// SPDX-License-Identifier: Apache-2.0
// X8: a subclass of NSCoder that overrides versionForClassName answers it; one step short of the base default.
import Foundation
import ProbeKit

final class NSCr3_x8_version_coder_short_Coder: NSCoder {
    override func encode(_ object: Any?) {}
    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) {}
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer) {}
    override func version(forClassName className: String) -> Int {
        return className == "NSString" ? 3 : NSNotFound
    }
}

func probe_Foundation_NSCoding_x8_version_coder_short(_ r: Recorder) {
    let c = NSCr3_x8_version_coder_short_Coder()
    r.record("known", c.version(forClassName: "NSString"))
    r.record("unknown_is_notfound", c.version(forClassName: "probe.NoSuchClass") == NSNotFound)
    r.record("system_version", Int(c.systemVersion))
}
