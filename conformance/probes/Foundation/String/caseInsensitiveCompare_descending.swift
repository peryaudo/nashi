// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_caseInsensitiveCompare_descending(_ r: Recorder) {
    r.record("value", "Cherry".caseInsensitiveCompare("banana").rawValue)
}
