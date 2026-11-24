// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_remove_mixed(_ r: Recorder) {
    r.record("value", "x%2Fy%3Fz%3D1".removingPercentEncoding)
}
