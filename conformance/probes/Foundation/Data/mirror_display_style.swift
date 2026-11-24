// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the display style of the custom mirror.
import Foundation
import ProbeKit

func probe_Foundation_Data_mirror_display_style(_ r: Recorder) {
    let m = Mirror(reflecting: Data([1, 2, 3]))
    r.record("displayStyle", m.displayStyle.map { String(describing: $0) })
}
