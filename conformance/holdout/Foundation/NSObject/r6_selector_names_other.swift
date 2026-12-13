// SPDX-License-Identifier: Apache-2.0
// R6: as r6_selector_names, with other names.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_r6_selector_names_other(_ r: Recorder) {
    r.record("is_equal", NSStringFromSelector(#selector(NSObject.isEqual(_:))))
    r.record("copy", NSStringFromSelector(#selector(NSObject.copy)))
    r.record("perform_with", NSStringFromSelector(#selector(NSObject.perform(_:with:))))
    r.record("colons", NSStringFromSelector(Selector("::")))
    r.record("plain", NSStringFromSelector(Selector("plain")))
    r.record("trailing_colon", NSStringFromSelector(Selector("x:")))
}
