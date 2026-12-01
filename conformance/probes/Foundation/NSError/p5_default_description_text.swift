// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p5_default_description_text(_ r: Recorder) {
    let codes: [Int] = [42, 0, -7, Int.max]
    r.record("texts", codes.map { NSError(domain: "probe.NSError.p5_default_description_text", code: $0).localizedDescription })
}
