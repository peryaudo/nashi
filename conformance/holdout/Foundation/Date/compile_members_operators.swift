// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_members_operators(_ r: Recorder) {
    let add: (Date, TimeInterval) -> Date = (+)
    let subtract: (Date, TimeInterval) -> Date = (-)
    let addAssign: (inout Date, TimeInterval) -> Void = (+=)
    let subtractAssign: (inout Date, TimeInterval) -> Void = (-=)
    let equal: (Date, Date) -> Bool = (==)
    let less: (Date, Date) -> Bool = (<)
    let greater: (Date, Date) -> Bool = (>)
    let lessOrEqual: (Date, Date) -> Bool = (<=)
    let greaterOrEqual: (Date, Date) -> Bool = (>=)
    _ = (add, subtract, addAssign, subtractAssign)
    _ = (equal, less, greater, lessOrEqual, greaterOrEqual)
    r.record("compiled", true)
}
