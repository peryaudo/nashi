// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_mach_numbers_s00_text_other(_ r: Recorder) {
    let unknown = NSError(domain: NSMachErrorDomain, code: 987654321).localizedDescription
    let subsystems = Array(0 ... 16) + [4095]
    var read = 0
    for s in 0 ... 15 {
        for b in subsystems {
            var pairHasText = false
            for n in 0 ... 3 {
                let code = (s << 26) | (b << 14) | n
                let d = NSError(domain: NSMachErrorDomain, code: code).localizedDescription
                if d != unknown.replacingOccurrences(of: "987654321", with: String(code)) {
                    pairHasText = true
                }
            }
            if !pairHasText {
                continue
            }
            for n in [256, 257, 300, 1000, 4096, 8191, 16382] {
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
