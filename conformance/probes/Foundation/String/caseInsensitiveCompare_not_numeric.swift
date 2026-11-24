// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_caseInsensitiveCompare_not_numeric(_ r: Recorder) {
    r.record("value", "a10".caseInsensitiveCompare("A9").rawValue)
}
