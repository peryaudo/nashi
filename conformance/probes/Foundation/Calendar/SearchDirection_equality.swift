// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_SearchDirection_equality(_ r: Recorder) {
    let forward = Calendar.SearchDirection.forward
    r.record("same", forward == .forward)
    r.record("other", forward == .backward)
}
