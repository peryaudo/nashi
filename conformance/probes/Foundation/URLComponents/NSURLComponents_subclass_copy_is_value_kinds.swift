// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_subclass_copy_is_value_kinds(_ r: Recorder) {
    final class Sub: NSURLComponents {}
    let s = Sub()
    let copied = s.copy(with: nil) as AnyObject
    r.record("copyIsNSString", copied is NSString)
    r.record("copyIsNSNumber", copied is NSNumber)
    r.record("copyIsNSURL", copied is NSURL)
    r.record("copyIsNSArray", copied is NSArray)
    r.record("copyIsNSDictionary", copied is NSDictionary)
    r.record("copyIsNSData", copied is NSData)
    withExtendedLifetime((s, copied)) {}
}
