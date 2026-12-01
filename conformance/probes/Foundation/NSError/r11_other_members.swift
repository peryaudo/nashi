// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_r11_other_members_Log: @unchecked Sendable {
    var keys: [String] = []
    var errors: [NSError] = []
}

func probe_Foundation_NSError_r11_other_members(_ r: Recorder) {
    let d = "probe.NSError.r11_other_members"
    let log = PE_r11_other_members_Log()
    NSError.setUserInfoValueProvider(forDomain: d) { _, key in
        log.keys.append(key)
        return nil
    }
    let e = NSError(domain: d, code: 11)
    let f = NSError(domain: d, code: 11)
    func read(_ name: String, _ body: () -> Void) {
        log.keys = []
        body()
        r.record(name, log.keys)
    }
    read("description") { _ = e.description }
    read("debugDescription") { _ = e.debugDescription }
    read("underlyingErrors") { _ = e.underlyingErrors }
    read("userInfo") { _ = e.userInfo }
    read("domain") { _ = e.domain }
    read("code") { _ = e.code }
    read("hash") { _ = e.hash }
    read("equality") { _ = e == f }
    NSError.setUserInfoValueProvider(forDomain: d, provider: nil)
}
