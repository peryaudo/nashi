// SPDX-License-Identifier: Apache-2.0
// O5: the integer the deprecated operatingSystem() answers.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_o5_operating_system(_ r: Recorder) {
    r.record("value", ProcessInfo.processInfo.operatingSystem())
}
