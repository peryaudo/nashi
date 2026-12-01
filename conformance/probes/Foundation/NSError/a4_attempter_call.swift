// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_a4_attempter_call_Log: @unchecked Sendable {
    var entries: [String] = []
}

struct PE_a4_attempter_call_E: RecoverableError {
    let log: PE_a4_attempter_call_Log
    var recoveryOptions: [String] { ["Retry", "Cancel"] }
    func attemptRecovery(optionIndex recoveryOptionIndex: Int) -> Bool {
        log.entries.append(String(recoveryOptionIndex))
        return recoveryOptionIndex == 0
    }
}

func probe_Foundation_NSError_a4_attempter_call(_ r: Recorder) {
    let log = PE_a4_attempter_call_Log()
    let n = PE_a4_attempter_call_E(log: log) as NSError
    guard let attempter = n.recoveryAttempter else {
        r.record("attempter_is_nil", true)
        return
    }
    let o = attempter as AnyObject
    let first = o.attemptRecovery?(fromError: n, optionIndex: 0)
    let second = o.attemptRecovery?(fromError: n, optionIndex: 1)
    r.record("found", [first != nil, second != nil])
    r.record("results", [first ?? false, second ?? false])
    r.record("log", log.entries)
}
