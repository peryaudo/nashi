// SPDX-License-Identifier: Apache-2.0
// N1 variant: name of a non-capturing block with a parameter and a result.
import Foundation
import ProbeKit

func probe_Foundation_BlockClasses_n7_arg_block_name(_ r: Recorder) {
    let b: @convention(block) (Int) -> Int = { $0 + 1 }
    let o = unsafeBitCast(b, to: AnyObject.self)
    r.record("name", NSStringFromClass(type(of: o)))
    r.record("call", b(2))
}
