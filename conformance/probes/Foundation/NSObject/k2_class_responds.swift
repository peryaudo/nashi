// SPDX-License-Identifier: Apache-2.0
// K2: responds(to:) called on a class.
import Foundation
import ProbeKit

private final class Sub: NSObject {}

func probe_Foundation_NSObject_k2_class_responds(_ r: Recorder) {
    r.record("accepted", Sub.responds(to: Selector("new")))
}
