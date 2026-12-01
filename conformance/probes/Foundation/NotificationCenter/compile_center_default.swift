// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_center_default(_ r: Recorder) {
    let center: NotificationCenter = NotificationCenter.default
    _ = center
    r.record("compiled", true)
}
