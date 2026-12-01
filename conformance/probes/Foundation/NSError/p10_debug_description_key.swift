// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p10_debug_description_key(_ r: Recorder) {
    let debug = NSError(domain: "probe.NSError.p10_debug_description_key", code: 10, userInfo: [NSDebugDescriptionErrorKey: "DEBUGTEXT"])
    let plain = NSError(domain: "probe.NSError.p10_debug_description_key", code: 10)
    r.record("descriptions_equal", debug.localizedDescription == plain.localizedDescription)
    r.record("description_contains", debug.description.contains("DEBUGTEXT"))
    r.record("debugDescription_contains", debug.debugDescription.contains("DEBUGTEXT"))
    r.record("failureReason", debug.localizedFailureReason.map { [$0] } ?? [])
}
