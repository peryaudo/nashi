// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_b13_nserror_as_error_description(_ r: Recorder) {
    let with = NSError(domain: "probe.NSError.b13_nserror_as_error_description", code: 13, userInfo: [NSLocalizedDescriptionKey: "B13-DESC"])
    let without = NSError(domain: "probe.NSError.b13_nserror_as_error_description", code: 13)
    let a: any Error = with
    let b: any Error = without
    r.record("with_equal", a.localizedDescription == with.localizedDescription)
    r.record("with_text", a.localizedDescription)
    r.record("without_equal", b.localizedDescription == without.localizedDescription)
}
