// SPDX-License-Identifier: Apache-2.0
// P1: processInfo is the same object on two uses.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_p1_shared_identity(_ r: Recorder) {
    r.record("same", ProcessInfo.processInfo === ProcessInfo.processInfo)
}
