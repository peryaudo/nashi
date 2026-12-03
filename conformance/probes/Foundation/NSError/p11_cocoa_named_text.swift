// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_cocoa_named_text(_ r: Recorder) {
    let codes: [Int] = [
        4, 255, 256, 257, 258, 259, 260, 261, 262, 263, 264, 512, 513, 514, 516, 517, 518, 640, 642,
        768, 769, 1024, 2048, 3072, 3328, 3584, 3585, 3586, 3587, 3588, 3840, 3841, 3842, 3851,
        3852, 4097, 4099, 4101, 4353, 4354, 4355, 4608, 4609, 4610, 4611, 4864, 4865, 4866
    ]
    for code in codes {
        let e = NSError(domain: NSCocoaErrorDomain, code: code)
        r.record("\(code)_description", e.localizedDescription)
        r.record("\(code)_failureReason", e.localizedFailureReason.map { [$0] } ?? [])
        r.record("\(code)_suggestion", e.localizedRecoverySuggestion.map { [$0] } ?? [])
    }
}
