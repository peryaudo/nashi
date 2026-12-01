// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_r13_provider_reads_error_Log: @unchecked Sendable {
    var keys: [String] = []
    var domains: [String] = []
    var codes: [Int] = []
}

func probe_Foundation_NSError_r13_provider_reads_error(_ r: Recorder) {
    let d = "probe.NSError.r13_provider_reads_error"
    let log = PE_r13_provider_reads_error_Log()
    NSError.setUserInfoValueProvider(forDomain: d) { error, key in
        log.keys.append(key)
        let n = error as NSError
        log.domains.append(n.domain)
        log.codes.append(n.code)
        if key == NSLocalizedDescriptionKey {
            _ = n.localizedFailureReason
            return "R13-PROVIDER"
        }
        return nil
    }
    let e = NSError(domain: d, code: 13)
    let text = e.localizedDescription
    r.record("description", text)
    r.record("keys", log.keys)
    r.record("domains_match", log.domains.map { $0 == d })
    r.record("codes", log.codes)
    NSError.setUserInfoValueProvider(forDomain: d, provider: nil)
}
