// SPDX-License-Identifier: Apache-2.0
// R2: the raw values of Options.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r2_Options_raw_values(_ r: Recorder) {
    r.record("caseInsensitive", NSRegularExpression.Options.caseInsensitive.rawValue)
    r.record("allowCommentsAndWhitespace", NSRegularExpression.Options.allowCommentsAndWhitespace.rawValue)
    r.record("ignoreMetacharacters", NSRegularExpression.Options.ignoreMetacharacters.rawValue)
    r.record("dotMatchesLineSeparators", NSRegularExpression.Options.dotMatchesLineSeparators.rawValue)
    r.record("anchorsMatchLines", NSRegularExpression.Options.anchorsMatchLines.rawValue)
    r.record("useUnixLineSeparators", NSRegularExpression.Options.useUnixLineSeparators.rawValue)
    r.record("useUnicodeWordBoundaries", NSRegularExpression.Options.useUnicodeWordBoundaries.rawValue)
}
