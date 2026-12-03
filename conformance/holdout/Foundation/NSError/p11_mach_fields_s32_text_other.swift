// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_mach_fields_s32_text_other(_ r: Recorder) {
    let unknown = NSError(domain: NSMachErrorDomain, code: 987654321).localizedDescription
    var read = 0
    for s in 32 ... 63 {
        for b in [17, 18, 19, 20, 4094] {
            for n in 0 ... 1 {
                let code = (s << 26) | (b << 14) | n
                let d = NSError(domain: NSMachErrorDomain, code: code).localizedDescription
                read += 1
                if d != unknown.replacingOccurrences(of: "987654321", with: String(code)) {
                    r.record("\(code)_description", d)
                }
            }
        }
    }
    r.record("codes_read", read)
}
