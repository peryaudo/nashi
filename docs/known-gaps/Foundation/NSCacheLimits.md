<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSCacheLimits: known gaps

`NSCache.evictsObjectsWithDiscardedContent` traps with its name. `NSDiscardableContent` is not
declared, so a cache tells no object to discard its content. The cache does not respond to
memory pressure.

`limit_and_cost_extremes` is left failing on the target. It records the keys held as a filtered
array literal that Swift types as `[NSString]`, and ProbeKit as built for the target takes no
Foundation object (`conformance/ProbeKit/README.md`, "Source sets"), so the probe stops at
`minus_two_held`. Its scenarios, run apart from ProbeKit on 2026-12-23, gave the golden's
values. The probe has to record `[String]`.

The rules no probe records are listed under "Not probed" in
`docs/spec/Foundation/NSCacheLimits.md`.
