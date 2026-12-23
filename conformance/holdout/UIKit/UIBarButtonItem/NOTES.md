<!-- SPDX-License-Identifier: Apache-2.0 -->
# Holdout notes: UIKit/UIBarButtonItem

## Ended the process

`willow_summit_ferry`, first oracle request: reading `title` on a plain `UIBarItem()` (the base class itself, freshly made)
raised an unrecognized-selector exception. Precondition: the receiver's class is `UIBarItem` and no concrete subclass of the
system. The probe now asks `responds(to:)` of the base instance and reads the properties on a `UIBarButtonItem`. The public
record is in the memo, "Ended the process".
