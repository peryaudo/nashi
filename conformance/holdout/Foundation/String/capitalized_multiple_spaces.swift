// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_capitalized_multiple_spaces(_ r: Recorder) {
    r.record("value", "  two  spaces  hERE ".capitalized)
}
