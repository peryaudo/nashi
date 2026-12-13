// SPDX-License-Identifier: Apache-2.0
// P2: as p2_perform_with, with a number and an array.
import Foundation
import ProbeKit

private final class Sub: NSObject {
    @objc func echo(_ x: Any) -> Any { x }
}

func probe_Foundation_NSObject_p2_perform_with_other(_ r: Recorder) {
    let o = Sub()
    let number = NSNumber(value: 42)
    let back = o.perform(#selector(Sub.echo(_:)), with: number)?.takeUnretainedValue()
    r.record("same_number", back === number)
    let list = o.perform(#selector(Sub.echo(_:)), with: ["a", "b"])?.takeUnretainedValue()
    r.record("array_count", (list as? [String])?.count)
}
