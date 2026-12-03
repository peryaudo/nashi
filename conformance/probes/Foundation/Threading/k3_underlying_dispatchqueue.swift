// SPDX-License-Identifier: Apache-2.0
// K3: a DispatchQueue assigned to underlyingQueue of an empty queue reads back as DispatchQueue?
// and is the same object.
import Foundation
import ProbeKit

func probe_Foundation_Threading_k3_underlying_dispatchqueue(_ r: Recorder) {
    let queue = OperationQueue()
    let dispatch = DispatchQueue(label: "probe.Threading.k3_underlying_dispatchqueue")
    queue.underlyingQueue = dispatch
    let back: DispatchQueue? = queue.underlyingQueue
    r.record("same", back === dispatch)
    r.record("is_nil", back == nil)
}
