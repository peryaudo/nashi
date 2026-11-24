// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_Component_dictionary_key(_ r: Recorder) {
    let names: [Calendar.Component: String] = [.hour: "h", .minute: "m", .second: "s"]
    r.record("minute", names[.minute])
    r.record("missing", names[.nanosecond])
}
