// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsurl: the class by name only, so that a
// program can test what an object is (`copied is NSURL`), as the probes of the copy of a subclass
// of `NSURLComponents` do (docs/spec/Foundation/URLComponents.md, N9). No object of it is made
// until its own area (Foundation/URL) declares its members.

import ObjectiveC
internal import NashiRuntime

@objc(NSURL)
open class NSURL: NSObject {
    public override init() {
        nashiUnimplemented("NSURL.init()")
    }
}
