// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_capitalized_lowercases_rest(_ r: Recorder) {
    r.record("value", "hELLO wORLD".capitalized)
}
