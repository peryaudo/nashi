// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_remove_malformed_variant(_ r: Recorder) {
    r.record("shortTail", "abc%".removingPercentEncoding)
    r.record("oneDigitTail", "abc%A".removingPercentEncoding)
    r.record("badFirst", "%G1".removingPercentEncoding)
    r.record("badSecond", "%1G".removingPercentEncoding)
    r.record("lowerCase", "%e3%81%82".removingPercentEncoding)
    r.record("lonelyContinuation", "%80".removingPercentEncoding)
    r.record("truncatedSequence", "ok%E3%81".removingPercentEncoding)
    r.record("fourByte", "%F0%9F%9A%80!".removingPercentEncoding)
}
