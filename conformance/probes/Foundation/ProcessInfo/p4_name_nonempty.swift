// SPDX-License-Identifier: Apache-2.0
// P4: processName is non-empty.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_p4_name_nonempty(_ r: Recorder) {
    r.record("nonempty", !ProcessInfo.processInfo.processName.isEmpty)
}
