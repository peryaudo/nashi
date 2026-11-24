// SPDX-License-Identifier: Apache-2.0
// append(contentsOf:) with a repeated element.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_contents_of_repeated_element(_ r: Recorder) {
    var d = Data([1])
    d.append(contentsOf: repeatElement(UInt8(7), count: 3))
    r.record("bytes", Array(d))
}
