// SPDX-License-Identifier: Apache-2.0
// U-C3: the title of an activity made with init(), before and after it is set.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_c3_init_no_argument_title(_ r: Recorder) {
    let a = NSUserActivity()
    r.record("before", a.title)
    a.title = "after init"
    r.record("after", a.title)
}
