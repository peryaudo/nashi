// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_hash_set_islamic(_ r: Recorder) {
    let ids: [Calendar.Identifier] = [.islamic, .islamicCivil, .islamicTabular, .islamicUmmAlQura, .islamic]
    r.record("count", Set(ids).count)
}
