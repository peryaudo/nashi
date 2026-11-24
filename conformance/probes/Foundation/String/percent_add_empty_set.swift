// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_empty_set(_ r: Recorder) {
    r.record("value", "aZ0-~ ".addingPercentEncoding(withAllowedCharacters: CharacterSet()))
}
