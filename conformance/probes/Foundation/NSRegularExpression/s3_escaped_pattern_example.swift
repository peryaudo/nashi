// SPDX-License-Identifier: Apache-2.0
// S3: the documented example.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_s3_escaped_pattern_example(_ r: Recorder) {
    r.record("escaped", NSRegularExpression.escapedPattern(for: "(N/A)"))
}
