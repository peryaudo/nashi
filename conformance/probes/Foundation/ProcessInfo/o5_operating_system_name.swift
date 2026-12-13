// SPDX-License-Identifier: Apache-2.0
// O5: the string the deprecated operatingSystemName() answers.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_o5_operating_system_name(_ r: Recorder) {
    r.record("value", ProcessInfo.processInfo.operatingSystemName())
}
