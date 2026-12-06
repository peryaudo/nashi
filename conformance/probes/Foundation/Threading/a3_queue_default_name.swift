// SPDX-License-Identifier: Apache-2.0
// A3: the default name of a new OperationQueue() with addresses masked, and whether it holds the
// queue's own address in hexadecimal.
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

func probe_Foundation_Threading_a3_queue_default_name(_ r: Recorder) {
    let queue = OperationQueue()
    r.record("name", queue.name.map(mask) ?? "<nil>")
    let address = String(UInt(bitPattern: Unmanaged.passUnretained(queue).toOpaque()), radix: 16)
    r.record("holds_own_address", queue.name?.contains(address) ?? false)
}
