// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_beyond_distant(_ r: Recorder) {
    r.record("afterDistantFuture", Date.distantFuture.addingTimeInterval(86400).description)
    r.record("beforeDistantPast", Date.distantPast.addingTimeInterval(-86400).description)
}
