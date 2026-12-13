// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_defaults_properties(_ r: Recorder) {
    let f = DateComponentsFormatter()
    r.record("allowedUnits", f.allowedUnits.rawValue)
    r.record("unitsStyle", f.unitsStyle.rawValue)
    r.record("isPositional", f.unitsStyle == .positional)
    r.record("zeroBehavior", f.zeroFormattingBehavior.rawValue)
    r.record("maximumUnitCount", f.maximumUnitCount)
    r.record("collapses", f.collapsesLargestUnit)
    r.record("approximation", f.includesApproximationPhrase)
    r.record("remaining", f.includesTimeRemainingPhrase)
    r.record("fractional", f.allowsFractionalUnits)
    r.record("context", f.formattingContext.rawValue)
    r.record("referenceDateIsNil", f.referenceDate == nil)
    r.record("referenceDate", f.referenceDate?.timeIntervalSinceReferenceDate)
}
