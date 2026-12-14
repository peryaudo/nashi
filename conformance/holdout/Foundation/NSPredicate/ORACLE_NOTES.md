<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSPredicate oracle observations

## Ended the process

### `Foundation/NSPredicate/alternate_evaluate_average`

*** Terminating app due to uncaught exception 'NSUnknownKeyException', reason: '[<Swift.__SwiftDeferredNSArray 0x600000233100> valueForUndefinedKey:]: this class is not key value coding-compliant for the key avg.'

Use the documented input domain for the failing call.

Original call and inputs:

```swift
// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_alternate_evaluate_average(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF.@avg.self == 2")
    let objects: [Any?] = [[0, 4], [1, 2, 3], [1, 5]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
```

The probe now exercises a nearby input.

### `Foundation/NSPredicate/alternate_evaluate_sum`

*** Terminating app due to uncaught exception 'NSUnknownKeyException', reason: '[<Swift.__SwiftDeferredNSArray 0x600000234020> valueForUndefinedKey:]: this class is not key value coding-compliant for the key sum.'

Use the documented input domain for the failing call.

Original call and inputs:

```swift
// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_alternate_evaluate_sum(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF.@sum.self == 3")
    let objects: [Any?] = [[7, -4], [7, 4]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
```

The probe now exercises a nearby input.

