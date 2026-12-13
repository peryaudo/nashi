// SPDX-License-Identifier: Apache-2.0
// P7: environment["PATH"] equals getenv.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_p7_env_path_equals_getenv(_ r: Recorder) {
    let c = getenv("PATH").map { String(cString: $0) }
    r.record("equal", ProcessInfo.processInfo.environment["PATH"] == c)
}
