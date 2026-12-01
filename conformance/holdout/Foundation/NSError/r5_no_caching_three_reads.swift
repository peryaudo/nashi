// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_r5_no_caching_three_reads_Log: @unchecked Sendable {
    var keys: [String] = []
    var errors: [NSError] = []
}

func probe_Foundation_NSError_r5_no_caching_three_reads(_ r: Recorder) {
    let d = "probe.NSError.r5_no_caching_three_reads"
    let log = PE_r5_no_caching_three_reads_Log()
    let answers: [String] = ["X", "Y", "Z"]
    NSError.setUserInfoValueProvider(forDomain: d) { _, key in
        guard key == NSLocalizedDescriptionKey else { return nil }
        log.keys.append(key)
        return answers[min(log.keys.count, answers.count) - 1]
    }
    let e = NSError(domain: d, code: 5)
    r.record("reads", (0..<3).map { _ in e.localizedDescription })
    r.record("calls", log.keys.count)
    NSError.setUserInfoValueProvider(forDomain: d, provider: nil)
}
