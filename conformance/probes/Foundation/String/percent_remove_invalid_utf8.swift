// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_remove_invalid_utf8(_ r: Recorder) {
    r.record("loneHighByte", "%FF".removingPercentEncoding)
    r.record("truncatedSequence", "%E2%82".removingPercentEncoding)
}
