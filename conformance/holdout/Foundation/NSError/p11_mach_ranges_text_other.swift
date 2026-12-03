// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_mach_ranges_text_other(_ r: Recorder) {
    let unknown = NSError(domain: NSMachErrorDomain, code: 987654321).localizedDescription
    let codes: [Int] = Array(-500 ... -401) + Array(1101 ... 1200) + Array(1701 ... 1800) + Array(27701 ... 27800)
    for code in codes {
        let d = NSError(domain: NSMachErrorDomain, code: code).localizedDescription
        if d != unknown.replacingOccurrences(of: "987654321", with: String(code)) {
            r.record("\(code)_description", d)
        }
    }
    r.record("codes_read", codes.count)
}
