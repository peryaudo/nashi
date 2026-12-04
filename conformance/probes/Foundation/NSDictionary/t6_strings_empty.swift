// SPDX-License-Identifier: Apache-2.0
// T6: descriptionInStringsFileFormat of a dictionary of strings: the exact string.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_t6_strings_empty(_ r: Recorder) {
    let d = NSDictionary()
    r.record("text", d.descriptionInStringsFileFormat)
}
