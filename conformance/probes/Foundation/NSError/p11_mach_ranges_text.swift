// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_mach_ranges_text(_ r: Recorder) {
    let unknown = NSError(domain: NSMachErrorDomain, code: 987654321).localizedDescription
    let codes: [Int] = Array(-400 ... -99) + Array(999 ... 1100) + Array(1599 ... 1700) + Array(27599 ... 27700)
    for code in codes {
        let d = NSError(domain: NSMachErrorDomain, code: code).localizedDescription
        if d != unknown.replacingOccurrences(of: "987654321", with: String(code)) {
            r.record("\(code)_description", d)
        }
    }
    r.record("codes_read", codes.count)
}
