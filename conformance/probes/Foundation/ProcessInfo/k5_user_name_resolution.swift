// SPDX-License-Identifier: Apache-2.0
// K5: whether ProcessInfo's userName is usable on iOS. Overload resolution passes over an unavailable
// or absent member for the file's own fallback of another type, so the source builds either way.
// processName is the control: a usable member wins over its fallback.
import Foundation
import ProbeKit

private struct ProcessInfoK5Fallback {}

private protocol ProcessInfoK5Members {}

private extension ProcessInfoK5Members {
    var userName: ProcessInfoK5Fallback { ProcessInfoK5Fallback() }
    var processName: ProcessInfoK5Fallback { ProcessInfoK5Fallback() }
}

extension ProcessInfo: ProcessInfoK5Members {}

func probe_Foundation_ProcessInfo_k5_user_name_resolution(_ r: Recorder) {
    let user = ProcessInfo.processInfo.userName
    let name = ProcessInfo.processInfo.processName
    r.record("user_name_is_string", type(of: user) == String.self)
    r.record("process_name_is_string", type(of: name) == String.self)
}
