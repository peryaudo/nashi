// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the display style of the custom mirror.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_mirror_display_style(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("style", Mirror(reflecting: s).displayStyle.map { String(describing: $0) })
}
