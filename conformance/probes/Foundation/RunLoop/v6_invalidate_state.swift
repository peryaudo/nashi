// SPDX-License-Identifier: Apache-2.0
// V6: isValid is false right after invalidate(), and a second invalidate() leaves it so.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_v6_invalidate_state(_ r: Recorder) {
    let timer = Timer(timeInterval: 5, repeats: true) { _ in }
    r.record("before", timer.isValid)
    timer.invalidate()
    r.record("after_first", timer.isValid)
    timer.invalidate()
    r.record("after_second", timer.isValid)
}
