// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_debug_description_islamic(_ r: Recorder) {
    let ids: [Calendar.Identifier] = [.islamic, .islamicCivil, .islamicTabular, .islamicUmmAlQura]
    r.record("texts", ids.map { $0.debugDescription })
}
