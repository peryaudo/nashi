// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_b6_class_checks_E: Error {
    case a
}

func probe_Foundation_NSError_b6_class_checks(_ r: Recorder) {
    let bridged = PE_b6_class_checks_E.a as NSError
    let plain = NSError(domain: "probe.NSError.b6_class_checks", code: 6)
    r.record("bridged", [bridged.isKind(of: NSError.self), bridged.isMember(of: NSError.self), type(of: bridged) == NSError.self])
    r.record("plain", [plain.isKind(of: NSError.self), plain.isMember(of: NSError.self), type(of: plain) == NSError.self])
}
