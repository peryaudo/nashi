// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsnull,
// https://developer.apple.com/documentation/foundation/nsurl and
// https://developer.apple.com/documentation/foundation/nsdata: the three classes by name only, so
// that a program can test what an object is (`copied is NSNull`), as the probes of the copy of a
// subclass of `NSURLComponents` do (docs/spec/Foundation/URLComponents.md, N9). No object of
// them is made until their own areas (Foundation/NSSet, Foundation/URL, Foundation/Data) declare
// their members.

import ObjectiveC
internal import NashiRuntime

@objc(NSNull)
open class NSNull: NSObject {
    public override init() {
        nashiUnimplemented("NSNull.init()")
    }

    /// The selector `+null` that `-[NSArray valueForKey:]` sends for a missing value.
    @objc(null)
    internal class func sharedNull() -> NSNull {
        nashiUnimplemented("NSNull.init()")
    }
}

@objc(NSURL)
open class NSURL: NSObject {
    public override init() {
        nashiUnimplemented("NSURL.init()")
    }
}

@objc(NSData)
open class NSData: NSObject {
    public override init() {
        nashiUnimplemented("NSData.init()")
    }
}
