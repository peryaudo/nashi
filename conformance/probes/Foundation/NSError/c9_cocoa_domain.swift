// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_c9_cocoa_domain_E: CustomNSError, LocalizedError {
    case a
    static var errorDomain: String { NSCocoaErrorDomain }
    var errorCode: Int { 987654321 }
    var errorDescription: String? { "C9-DESC" }
    var failureReason: String? { "C9-REASON" }
    var recoverySuggestion: String? { "C9-SUGGEST" }
    var helpAnchor: String? { "C9-HELP" }
}

func probe_Foundation_NSError_c9_cocoa_domain(_ r: Recorder) {
    let n = PE_c9_cocoa_domain_E.a as NSError
    r.record("keys", n.userInfo.keys.sorted())
    r.record("localizedDescription", n.localizedDescription)
    r.record("localizedFailureReason", n.localizedFailureReason.map { [$0] } ?? [])
    r.record("localizedRecoverySuggestion", n.localizedRecoverySuggestion.map { [$0] } ?? [])
    r.record("helpAnchor", n.helpAnchor.map { [$0] } ?? [])
}
