// SPDX-License-Identifier: Apache-2.0
// Acceptance test 1 (PROMPT.md §9.1 M2): an `@objc` method of a Swift class that inherits from
// the root class is called through `#selector` and `perform`.
import Foundation

final class Tally: NSObject {
    var count = 0

    @objc func increment() {
        count += 1
    }

    @objc func absorb(_ other: Tally) -> Tally {
        count += other.count
        return self
    }
}

let tally = Tally()
let increment = #selector(Tally.increment)
_ = tally.perform(increment)
_ = tally.perform(increment)
print("count after two perform(_:):", tally.count)

let other = Tally()
other.count = 40
let returned = tally.perform(#selector(Tally.absorb(_:)), with: other)
print("count after perform(_:with:):", tally.count)
print("perform(_:with:) returned the receiver:", returned?.takeUnretainedValue() === tally)
print("the argument was left alone:", other.count)
