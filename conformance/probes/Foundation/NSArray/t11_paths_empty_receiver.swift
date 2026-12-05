// SPDX-License-Identifier: Apache-2.0
// T11: pathsMatchingExtensions(["txt"]) on an empty receiver.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_t11_paths_empty_receiver(_ r: Recorder) {
    r.record("result", NSArray().pathsMatchingExtensions(["txt"]))
}
