// SPDX-License-Identifier: Apache-2.0
// R2: the raw values of MatchingOptions.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r2_MatchingOptions_raw_values(_ r: Recorder) {
    r.record("reportProgress", NSRegularExpression.MatchingOptions.reportProgress.rawValue)
    r.record("reportCompletion", NSRegularExpression.MatchingOptions.reportCompletion.rawValue)
    r.record("anchored", NSRegularExpression.MatchingOptions.anchored.rawValue)
    r.record("withTransparentBounds", NSRegularExpression.MatchingOptions.withTransparentBounds.rawValue)
    r.record("withoutAnchoringBounds", NSRegularExpression.MatchingOptions.withoutAnchoringBounds.rawValue)
}
