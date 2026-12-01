// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_r2_keys_per_property_Log: @unchecked Sendable {
    var keys: [String] = []
    var errors: [NSError] = []
}

func probe_Foundation_NSError_r2_keys_per_property(_ r: Recorder) {
    let d = "probe.NSError.r2_keys_per_property"
    let log = PE_r2_keys_per_property_Log()
    NSError.setUserInfoValueProvider(forDomain: d) { error, key in
        log.keys.append(key)
        log.errors.append(error as NSError)
        return nil
    }
    let e = NSError(domain: d, code: 2)
    func read(_ name: String, _ body: () -> Void) {
        log.keys = []
        log.errors = []
        body()
        r.record(name + "_keys", log.keys)
        r.record(name + "_error_is_receiver", log.errors.map { $0 === e })
    }
    read("localizedDescription") { _ = e.localizedDescription }
    read("localizedFailureReason") { _ = e.localizedFailureReason }
    read("localizedRecoverySuggestion") { _ = e.localizedRecoverySuggestion }
    read("localizedRecoveryOptions") { _ = e.localizedRecoveryOptions }
    read("recoveryAttempter") { _ = e.recoveryAttempter }
    read("helpAnchor") { _ = e.helpAnchor }
    NSError.setUserInfoValueProvider(forDomain: d, provider: nil)
}
