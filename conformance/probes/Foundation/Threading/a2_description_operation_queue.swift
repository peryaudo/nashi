// SPDX-License-Identifier: Apache-2.0
// A2: description of a new Operation(), a BlockOperation(), a new OperationQueue() and one with
// name "probe.queue", addresses masked.
// Every 0x and the hexadecimal digits after it are replaced by 0x<addr>.
import Foundation
import ProbeKit

private func mask(_ s: String) -> String {
    let chars = Array(s)
    var out = ""
    var i = 0
    while i < chars.count {
        if chars[i] == "0", i + 1 < chars.count, chars[i + 1] == "x" {
            out += "0x<addr>"
            i += 2
            while i < chars.count, chars[i].isHexDigit { i += 1 }
        } else {
            out.append(chars[i])
            i += 1
        }
    }
    return out
}

func probe_Foundation_Threading_a2_description_operation_queue(_ r: Recorder) {
    let operation = Operation()
    let blockOperation = BlockOperation()
    let queue = OperationQueue()
    let named = OperationQueue()
    named.name = "probe.queue"
    r.record("Operation", mask(operation.description))
    r.record("BlockOperation", mask(blockOperation.description))
    r.record("OperationQueue", mask(queue.description))
    r.record("OperationQueue_named", mask(named.description))
}
