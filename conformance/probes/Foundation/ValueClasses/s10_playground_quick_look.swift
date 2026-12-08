// SPDX-License-Identifier: Apache-2.0
// S10: the deprecated customPlaygroundQuickLook of an NSDate: whether the case is text.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

func probe_Foundation_ValueClasses_s10_playground_quick_look(_ r: Recorder) {
    let q = nd(0).customPlaygroundQuickLook
    var isText = false
    if case .text = q { isText = true }
    r.record("is_text", isText)
}
