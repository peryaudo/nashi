// SPDX-License-Identifier: Apache-2.0
// Raw values of combined options.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_raw_values(_ r: Recorder) {
    r.record("options", ([.ignoreMetacharacters, .useUnixLineSeparators] as NSRegularExpression.Options).rawValue)
    r.record("matching", ([.reportProgress, .withoutAnchoringBounds] as NSRegularExpression.MatchingOptions).rawValue)
    r.record("flags", ([.progress, .internalError] as NSRegularExpression.MatchingFlags).rawValue)
    r.record("types", ([.address, .regularExpression] as NSTextCheckingResult.CheckingType).rawValue)
}
